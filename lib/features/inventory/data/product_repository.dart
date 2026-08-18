import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../models/product.dart';

/// Repository for managing products in Firestore
/// Handles CRUD operations and real-time streaming of product data
/// Data is scoped to the current authenticated user
class ProductRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  static const String _collection = 'products';

  ProductRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  /// Stream all products in real-time for the current user
  /// Automatically updates when products change in Firestore
  Stream<List<Product>> watchProducts() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList(),
        );
  }

  /// Stream products filtered by category for the current user
  Stream<List<Product>> watchProductsByCategory(String category) {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .where('category', isEqualTo: category)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList(),
        );
  }

  /// Get a single product by ID for the current user
  Future<Product?> getProduct(String id) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return Product.fromFirestore(doc);
  }

  /// Add a new product to Firestore for the current user
  Future<Product> addProduct(Product product) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    final now = DateTime.now();
    final productWithTimestamps = product.copyWith(
      createdAt: now,
      updatedAt: now,
    );

    final docRef = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .add(productWithTimestamps.toFirestore());

    return productWithTimestamps.copyWith(id: docRef.id);
  }

  /// Update an existing product for the current user
  Future<void> updateProduct(Product product) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    final productWithTimestamp = product.copyWith(updatedAt: DateTime.now());
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .doc(product.id)
        .update(productWithTimestamp.toFirestore());
  }

  /// Delete a product for the current user
  Future<void> deleteProduct(String id) async {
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

  /// Update product quantity (useful for shipments and receipts)
  /// If newQuantity is <= 0, the product is deleted instead
  Future<void> updateQuantity(String id, int newQuantity) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }

    if (newQuantity <= 0) {
      // Delete the product when quantity is set to 0 or below
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection(_collection)
          .doc(id)
          .delete();
    } else {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection(_collection)
          .doc(id)
          .update({
        'quantity': newQuantity,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Increment product quantity (for adding stock from receipts)
  Future<void> incrementQuantity(String id, int amount) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .doc(id)
        .update({
      'quantity': FieldValue.increment(amount),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Decrement product quantity (for shipments)
  /// If the new quantity would be <= 0, the product is deleted instead
  Future<void> decrementQuantity(String id, int amount) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }

    // First get current quantity to check if we should delete
    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .doc(id)
        .get();

    if (!doc.exists) return;

    final currentQuantity = (doc.data()?['quantity'] as num?)?.toInt() ?? 0;
    final newQuantity = currentQuantity - amount;

    if (newQuantity <= 0) {
      // Delete the product when quantity reaches 0 or below
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection(_collection)
          .doc(id)
          .delete();
    } else {
      // Update quantity normally
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection(_collection)
          .doc(id)
          .update({
        'quantity': FieldValue.increment(-amount),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Batch update multiple products (useful for receipt processing)
  Future<void> batchUpdateProducts(List<Product> products) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    final batch = _firestore.batch();
    final now = DateTime.now();
    final collectionRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection);

    for (final product in products) {
      final docRef = collectionRef.doc(product.id);
      final productWithTimestamp = product.copyWith(updatedAt: now);
      batch.update(docRef, productWithTimestamp.toFirestore());
    }

    await batch.commit();
  }

  /// Search products by name for the current user
  Stream<List<Product>> searchProducts(String query) {
    // Note: Firestore doesn't support full-text search natively
    // This is a basic implementation that filters client-side
    return watchProducts().map(
      (products) => products
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
          .toList(),
    );
  }

  /// Find a product by exact name (case-insensitive) for the current user
  /// Returns the first matching product or null if not found
  Future<Product?> findProductByName(String name) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final snapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .where('name', isEqualTo: name)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return Product.fromFirestore(snapshot.docs.first);
  }
}
