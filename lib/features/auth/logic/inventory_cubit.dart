import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/inventory_repository.dart';
import '../data/product_model.dart';
import 'inventory_state.dart';

class InventoryCubit extends Cubit<InventoryState> {
  final InventoryRepository _repository;
  List<ProductModel> _products = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';

  InventoryCubit(this._repository) : super(InventoryInitial());

  Future<void> loadProducts() async {
    emit(InventoryLoading());
    try {
      _products = await _repository.fetchProducts();
      _emitFiltered();
    } catch (e) {
      emit(const InventoryError('تعذر تحميل المنتجات'));
    }
  }

  Future<void> addProduct(ProductModel product) async {
    try {
      final created = await _repository.addProduct(product);
      _products.add(created);
      _emitFiltered();
    } catch (e) {
      emit(const InventoryError('فشل إضافة المنتج'));
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) return;

    final oldProduct = _products[index];

    _products[index] = product;
    _emitFiltered();

    try {
      await _repository.updateProduct(product);
    } catch (e) {
      _products[index] = oldProduct;
      _emitFiltered();
    }
  }

  Future<void> adjustQuantity(ProductModel product, int delta) async {
    final newQty = product.quantity + delta;
    if (newQty < 0) return;
    await updateProduct(product.copyWith(quantity: newQty));
  }

  Future<void> deleteProduct(String id) async {
    final backupList = List<ProductModel>.from(_products);

    _products.removeWhere((p) => p.id == id);
    _emitFiltered();

    try {
      await _repository.deleteProduct(id);
    } catch (e) {
      _products = backupList;
      _emitFiltered();
    }
  }

  void search(String query) {
    _searchQuery = query;
    _emitFiltered();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    _emitFiltered();
  }

  void _emitFiltered() {
    final filtered = _products.where((product) {
      final matchesSearch =
          product.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'All'
          ? true
          : _selectedCategory == 'Low Stock'
              ? product.isLowStock
              : product.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    emit(InventoryLoaded(
      allProducts: List.from(_products),
      filteredProducts: filtered,
      searchQuery: _searchQuery,
      selectedCategory: _selectedCategory,
    ));
  }
}