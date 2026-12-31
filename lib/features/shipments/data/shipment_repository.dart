import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/utils/firestore_write.dart';
import '../../../models/shipment.dart';

/// Thrown when a shipment asks for more boxes than are in stock.
class InsufficientStockException implements Exception {
  final String productName;
  final int available;

  const InsufficientStockException(this.productName, this.available);

  @override
  String toString() => 'Only $available of "$productName" in stock';
}

/// Repository for managing shipments in Firestore
/// Handles CRUD operations and real-time streaming of shipment data
/// Data is scoped to the current authenticated user
class ShipmentRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  static const String _collection = 'shipments';

  ShipmentRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  /// Stream all shipments in real-time for the current user, ordered by date descending
  Stream<List<Shipment>> watchShipments() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .orderBy('shipmentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Shipment.fromFirestore(doc)).toList(),
        );
  }

  /// Get a single shipment by ID for the current user
  Future<Shipment?> getShipment(String id) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return Shipment.fromFirestore(doc);
  }

  /// Saves a shipment and takes its boxes out of stock in one step.
  ///
  /// Both changes share one batch, so there is never a shipment without its
  /// stock change or the other way round. A batch (unlike a transaction) also
  /// works offline. Throws [InsufficientStockException] and changes nothing
  /// when stock is too low. A product that reaches 0 leaves the inventory,
  /// matching ProductRepository.updateQuantity.
  Future<Shipment> createShipment(Shipment shipment) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    final userDoc = _firestore.collection('users').doc(user.uid);
    final products = userDoc.collection('products');
    final batch = _firestore.batch();

    for (final item in shipment.items) {
      final productRef = products.doc(item.product.id);
      final data = (await productRef.get()).data();
      final available = (data?['quantity'] as num?)?.toInt() ?? 0;
      if (item.quantity > available) {
        throw InsufficientStockException(item.product.name, available);
      }
      if (item.quantity == available) {
        batch.delete(productRef);
      } else {
        batch.update(productRef, {
          'quantity': FieldValue.increment(-item.quantity),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    }

    final now = DateTime.now();
    final shipmentRef = userDoc.collection(_collection).doc();
    final saved = shipment.copyWith(
      id: shipmentRef.id,
      createdAt: now,
      updatedAt: now,
    );
    batch.set(shipmentRef, saved.toFirestore());
    await settleWrite(batch.commit());
    return saved;
  }

  /// Update an existing shipment for the current user
  Future<void> updateShipment(Shipment shipment) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    final shipmentWithTimestamp = shipment.copyWith(updatedAt: DateTime.now());
    await settleWrite(
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection(_collection)
          .doc(shipment.id)
          .update(shipmentWithTimestamp.toFirestore()),
    );
  }

  /// Delete a shipment for the current user
  Future<void> deleteShipment(String id) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    await settleWrite(
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection(_collection)
          .doc(id)
          .delete(),
    );
  }

  /// Stream shipments by customer name for the current user
  Stream<List<Shipment>> watchShipmentsByCustomer(String customerName) {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .where('customerName', isEqualTo: customerName)
        .orderBy('shipmentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Shipment.fromFirestore(doc)).toList(),
        );
  }

  /// Stream shipments within a date range for the current user
  Stream<List<Shipment>> watchShipmentsByDateRange(
    DateTime start,
    DateTime end,
  ) {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .where(
          'shipmentDate',
          isGreaterThanOrEqualTo: Timestamp.fromDate(start),
        )
        .where('shipmentDate', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('shipmentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Shipment.fromFirestore(doc)).toList(),
        );
  }
}
