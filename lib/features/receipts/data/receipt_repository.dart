import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/utils/firestore_write.dart';
import '../../../models/shipment.dart';

/// Repository for accessing receipts from Firestore.
/// Receipts are generated from completed shipments, so this streams the same
/// shipments collection but can add receipt-specific queries if needed.
/// Data is scoped to the current authenticated user.
class ReceiptRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  static const String _collection = 'shipments';

  ReceiptRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  /// Stream all receipts (completed shipments), newest first.
  ///
  /// Status is checked here instead of in the query, because filtering by
  /// status and sorting by date together needs an extra Firestore index.
  Stream<List<Shipment>> watchReceipts() {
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
          (snapshot) => snapshot.docs
              .map((doc) => Shipment.fromFirestore(doc))
              .where((shipment) => shipment.status == ShipmentStatus.completed)
              .toList(),
        );
  }

  /// Get a single receipt by shipment ID for the current user
  Future<Shipment?> getReceipt(String shipmentId) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .doc(shipmentId)
        .get();
    if (!doc.exists) return null;
    return Shipment.fromFirestore(doc);
  }

  /// Stream receipts by customer name for the current user
  Stream<List<Shipment>> watchReceiptsByCustomer(String customerName) {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .where('status', isEqualTo: 'completed')
        .where('customerName', isEqualTo: customerName)
        .orderBy('shipmentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Shipment.fromFirestore(doc)).toList(),
        );
  }

  /// Stream receipts within a date range for the current user
  Stream<List<Shipment>> watchReceiptsByDateRange(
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
        .where('status', isEqualTo: 'completed')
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

  /// Delete a receipt (marks shipment as cancelled in Firestore) for the current user
  Future<void> deleteReceipt(String id) async {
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
          .update({
            'status': 'cancelled',
            'updatedAt': FieldValue.serverTimestamp(),
          }),
    );
  }
}
