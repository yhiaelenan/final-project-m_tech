import 'package:equatable/equatable.dart';
import '../data/product_model.dart';

abstract class InventoryState extends Equatable {
  const InventoryState();

  @override
  List<Object?> get props => [];
}

class InventoryInitial extends InventoryState {}

class InventoryLoading extends InventoryState {}

class InventoryLoaded extends InventoryState {
  final List<ProductModel> allProducts;
  final List<ProductModel> filteredProducts;
  final String searchQuery;
  final String selectedCategory;

  const InventoryLoaded({
    required this.allProducts,
    required this.filteredProducts,
    this.searchQuery = '',
    this.selectedCategory = 'All',
  });

  double get totalStockValue => allProducts.fold(
        0,
        (sum, item) => sum + (item.price * item.quantity),
      );

  int get lowStockCount =>
      allProducts.where((item) => item.isLowStock).length;

  @override
  List<Object?> get props =>
      [allProducts, filteredProducts, searchQuery, selectedCategory];
}

class InventoryError extends InventoryState {
  final String message;
  const InventoryError(this.message);

  @override
  List<Object?> get props => [message];
}