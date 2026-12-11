import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  final String id;
  final String name;
  final String category;
  final double price;
  final int quantity;
  final int minStockAlert;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.quantity,
    this.minStockAlert = 5,
  });

  bool get isLowStock => quantity <= minStockAlert;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'quantity': quantity,
      'minStockAlert': minStockAlert,
    };
  }

  factory ProductModel.fromMap(Map<dynamic, dynamic> map, {String? docId}) {
    return ProductModel(
      id: docId ?? map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? 'General',
      price: (map['price'] ?? 0).toDouble(),
      quantity: (map['quantity'] ?? 0).toInt(),
      minStockAlert: (map['minStockAlert'] ?? 5).toInt(),
    );
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    int? quantity,
    int? minStockAlert,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      minStockAlert: minStockAlert ?? this.minStockAlert,
    );
  }

  @override
  List<Object?> get props => [id, name, category, price, quantity, minStockAlert];
}