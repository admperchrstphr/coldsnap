import 'package:cloud_firestore/cloud_firestore.dart';
import 'product.dart';

/// Shipment line item (product + quantity shipped)
class ShipmentItem {
  final Product product;
  int quantity;

  ShipmentItem({required this.product, required this.quantity});

  double get lineTotal => product.price * quantity;

  Map<String, dynamic> toFirestore() {
    return {
      'productId': product.id,
      'productName': product.name,
      'productEmoji': product.emoji,
      'quantity': quantity,
      'unitPrice': product.price,
      'lineTotal': lineTotal,
    };
  }

  factory ShipmentItem.fromFirestore(Map<String, dynamic> data) {
    // We need to reconstruct the product from stored data
    // Note: this is a simplified version; in production you might want to fetch the full product
    return ShipmentItem(
      product: Product(
        id: data['productId'] as String? ?? '',
        name: data['productName'] as String? ?? '',
        quantity: 0, // Not stored in shipment item
        price: (data['unitPrice'] as num?)?.toDouble() ?? 0.0,
        emoji: data['productEmoji'] as String?,
      ),
      quantity: (data['quantity'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Shipment status enum
enum ShipmentStatus { pending, completed, cancelled }

/// Shipment model representing a customer shipment
class Shipment {
  final String id;
  final String customerName;
  final List<ShipmentItem> items;
  final double totalAmount;
  final DateTime shipmentDate;
  final ShipmentStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Shipment({
    required this.id,
    required this.customerName,
    required this.items,
    required this.totalAmount,
    required this.shipmentDate,
    this.status = ShipmentStatus.completed,
    this.createdAt,
    this.updatedAt,
  });

  /// Create Shipment from Firestore document
  factory Shipment.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final itemsData = data['items'] as List<dynamic>? ?? [];

    return Shipment(
      id: doc.id,
      customerName: data['customerName'] as String? ?? '',
      items: itemsData
          .map(
            (item) => ShipmentItem.fromFirestore(item as Map<String, dynamic>),
          )
          .toList(),
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
      shipmentDate:
          (data['shipmentDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: ShipmentStatus.values.firstWhere(
        (e) => e.name == (data['status'] as String? ?? 'completed'),
        orElse: () => ShipmentStatus.completed,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert Shipment to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'customerName': customerName,
      'items': items.map((item) => item.toFirestore()).toList(),
      'totalAmount': totalAmount,
      'shipmentDate': Timestamp.fromDate(shipmentDate),
      'status': status.name,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': updatedAt != null
          ? Timestamp.fromDate(updatedAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  /// Create a copy with updated fields
  Shipment copyWith({
    String? id,
    String? customerName,
    List<ShipmentItem>? items,
    double? totalAmount,
    DateTime? shipmentDate,
    ShipmentStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Shipment(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      shipmentDate: shipmentDate ?? this.shipmentDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
