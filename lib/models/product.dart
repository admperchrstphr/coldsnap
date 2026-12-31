import 'package:cloud_firestore/cloud_firestore.dart';

/// Product model representing an ice cream product in inventory
class Product {
  final String id;
  final String name;
  final int quantity;
  final double price;
  final String? category;
  final String? emoji;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Product({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
    this.category,
    this.emoji,
    this.createdAt,
    this.updatedAt,
  });

  /// Stock status based on quantity
  StockStatus get stockStatus {
    if (quantity == 0) return StockStatus.outOfStock;
    if (quantity <= 10) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  /// Get emoji based on category or name
  String get displayEmoji {
    if (emoji != null && emoji!.isNotEmpty) return emoji!;
    return _getEmojiFromCategory();
  }

  String _getEmojiFromCategory() {
    final nameLower = name.toLowerCase();

    // Check by name first for more specific matches
    if (nameLower.contains('chocolate') || nameLower.contains('cocoa')) {
      return '🍫';
    }
    if (nameLower.contains('vanilla')) {
      return '🍦';
    }
    if (nameLower.contains('strawberry') ||
        nameLower.contains('strawberries')) {
      return '🍓';
    }
    if (nameLower.contains('mango')) {
      return '🥭';
    }
    if (nameLower.contains('matcha') || nameLower.contains('green tea')) {
      return '🍵';
    }
    if (nameLower.contains('ube')) {
      return '💜';
    }
    if (nameLower.contains('caramel')) {
      return '🍯';
    }
    if (nameLower.contains('mint')) {
      return '🌿';
    }
    if (nameLower.contains('cookies') || nameLower.contains('cookie')) {
      return '🍪';
    }
    if (nameLower.contains('coffee') || nameLower.contains('mocha')) {
      return '☕';
    }
    if (nameLower.contains('cheese') || nameLower.contains('cheesecake')) {
      return '🧀';
    }
    if (nameLower.contains('banana')) {
      return '🍌';
    }
    if (nameLower.contains('lemon') || nameLower.contains('citrus')) {
      return '🍋';
    }
    if (nameLower.contains('coconut')) {
      return '🥥';
    }
    if (nameLower.contains('berry') ||
        nameLower.contains('blueberry') ||
        nameLower.contains('raspberry')) {
      return '🫐';
    }

    // Fallback by category
    switch (category?.toLowerCase()) {
      case 'chocolate':
        return '🍫';
      case 'vanilla':
        return '🍦';
      case 'fruit':
        return '🍓';
      case 'special':
        return '✨';
      case 'classic':
        return '🍨';
      default:
        return '🍦';
    }
  }

  /// Create Product from Firestore document
  factory Product.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Product(
      id: doc.id,
      name: data['name'] as String? ?? '',
      quantity: (data['quantity'] as num?)?.toInt() ?? 0,
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      category: data['category'] as String?,
      emoji: data['emoji'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert Product to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
      'category': category,
      'emoji': emoji,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// Create a copy with updated fields
  Product copyWith({
    String? id,
    String? name,
    int? quantity,
    double? price,
    String? category,
    String? emoji,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      category: category ?? this.category,
      emoji: emoji ?? this.emoji,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Stock status enum
enum StockStatus { inStock, lowStock, outOfStock }
