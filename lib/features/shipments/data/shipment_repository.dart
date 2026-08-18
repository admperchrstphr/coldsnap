import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../models/shipment.dart';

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

  /// Add a new shipment to Firestore for the current user
  Future<Shipment> addShipment(Shipment shipment) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    final now = DateTime.now();
    final shipmentWithTimestamps = shipment.copyWith(
      createdAt: now,
      updatedAt: now,
    );

    final docRef = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .add(shipmentWithTimestamps.toFirestore());

    return shipmentWithTimestamps.copyWith(id: docRef.id);
  }

  /// Update an existing shipment for the current user
  Future<void> updateShipment(Shipment shipment) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    final shipmentWithTimestamp = shipment.copyWith(updatedAt: DateTime.now());
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .doc(shipment.id)
        .update(shipmentWithTimestamp.toFirestore());
  }

  /// Delete a shipment for the current user
  Future<void> deleteShipment(String id) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .doc(id)
        .delete();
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
