import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/utils/firestore_write.dart';
import '../../../models/product.dart';

/// One line of a supply receipt, already checked by the user.
class ReceivedItem {
  final String name;
  final int quantity;

  /// 0 when the receipt did not show a price.
  final double price;

  const ReceivedItem({
    required this.name,
    required this.quantity,
    this.price = 0,
  });
}

/// What [ProductRepository.receiveStock] did, for the success message.
class ReceiveStockResult {
  final int added;
  final int restocked;

  const ReceiveStockResult({required this.added, required this.restocked});
}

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

    final docRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .doc();
    await settleWrite(docRef.set(productWithTimestamps.toFirestore()));

    return productWithTimestamps.copyWith(id: docRef.id);
  }

  /// Update an existing product for the current user
  Future<void> updateProduct(Product product) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    final productWithTimestamp = product.copyWith(updatedAt: DateTime.now());
    await settleWrite(
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection(_collection)
          .doc(product.id)
          .update(productWithTimestamp.toFirestore()),
    );
  }

  /// Delete a product for the current user
  Future<void> deleteProduct(String id) async {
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

  /// Update product quantity (useful for shipments and receipts)
  /// If newQuantity is <= 0, the product is deleted instead
  Future<void> updateQuantity(String id, int newQuantity) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }

    if (newQuantity <= 0) {
      // Delete the product when quantity is set to 0 or below
      await settleWrite(
        _firestore
            .collection('users')
            .doc(user.uid)
            .collection(_collection)
            .doc(id)
            .delete(),
      );
    } else {
      await settleWrite(
        _firestore
            .collection('users')
            .doc(user.uid)
            .collection(_collection)
            .doc(id)
            .update({
              'quantity': newQuantity,
              'updatedAt': FieldValue.serverTimestamp(),
            }),
      );
    }
  }

  /// Increment product quantity (for adding stock from receipts)
  Future<void> incrementQuantity(String id, int amount) async {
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
            'quantity': FieldValue.increment(amount),
            'updatedAt': FieldValue.serverTimestamp(),
          }),
    );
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
      await settleWrite(
        _firestore
            .collection('users')
            .doc(user.uid)
            .collection(_collection)
            .doc(id)
            .delete(),
      );
    } else {
      // Update quantity normally
      await settleWrite(
        _firestore
            .collection('users')
            .doc(user.uid)
            .collection(_collection)
            .doc(id)
            .update({
              'quantity': FieldValue.increment(-amount),
              'updatedAt': FieldValue.serverTimestamp(),
            }),
      );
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

    await settleWrite(batch.commit());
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

  /// Find a product by name for the current user, ignoring case and spacing.
  /// Returns the first matching product or null if not found
  Future<Product?> findProductByName(String name) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final snapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection)
        .get();
    final key = _nameKey(name);
    for (final doc in snapshot.docs) {
      final product = Product.fromFirestore(doc);
      if (_nameKey(product.name) == key) return product;
    }
    return null;
  }

  /// Adds every line of a supply receipt to inventory in one step.
  ///
  /// Lines whose name matches an existing product (ignoring case and spacing)
  /// top up its stock; the rest become new products. Everything goes into one
  /// batch, so a failure cannot leave half a receipt saved and a retry cannot
  /// count stock twice. An existing price is kept unless it was 0.
  Future<ReceiveStockResult> receiveStock(List<ReceivedItem> items) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user. Please sign in first.');
    }
    final collectionRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection(_collection);

    // The same product can appear on two receipt lines.
    final merged = <String, ReceivedItem>{};
    for (final item in items) {
      final key = _nameKey(item.name);
      final earlier = merged[key];
      merged[key] = ReceivedItem(
        name: earlier?.name ?? item.name.trim(),
        quantity: item.quantity + (earlier?.quantity ?? 0),
        price: (earlier?.price ?? 0) > 0 ? earlier!.price : item.price,
      );
    }

    final snapshot = await collectionRef.get();
    final existing = <String, Product>{};
    for (final doc in snapshot.docs) {
      final product = Product.fromFirestore(doc);
      existing.putIfAbsent(_nameKey(product.name), () => product);
    }

    final batch = _firestore.batch();
    final now = DateTime.now();
    var added = 0;
    var restocked = 0;
    merged.forEach((key, item) {
      final match = existing[key];
      if (match != null) {
        batch.update(collectionRef.doc(match.id), {
          'quantity': FieldValue.increment(item.quantity),
          if (match.price == 0 && item.price > 0) 'price': item.price,
          'updatedAt': Timestamp.fromDate(now),
        });
        restocked++;
      } else {
        batch.set(
          collectionRef.doc(),
          Product(
            id: '',
            name: item.name,
            quantity: item.quantity,
            price: item.price,
            createdAt: now,
            updatedAt: now,
          ).toFirestore(),
        );
        added++;
      }
    });
    await settleWrite(batch.commit());
    return ReceiveStockResult(added: added, restocked: restocked);
  }

  static String _nameKey(String name) =>
      name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
