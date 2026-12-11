import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/respons/responsive_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/logic/auth_cubit.dart';
import '../data/product_model.dart';
import '../logic/inventory_cubit.dart';
import '../logic/inventory_state.dart';
import 'product_form_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final List<String> _filters = [
    'All',
    'Low Stock',
    'Electronics',
    'Groceries',
    'Clothing',
    'Accessories',
    'General',
  ];

  @override
  void initState() {
    super.initState();
    context.read<InventoryCubit>().loadProducts();
  }

  void _openForm({ProductModel? product}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<InventoryCubit>(),
          child: ProductFormScreen(product: product),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Store Inventory',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<InventoryCubit>().loadProducts(),
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: AppTheme.errorColor),
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
      body: BlocBuilder<InventoryCubit, InventoryState>(
        builder: (context, state) {
          if (state is InventoryLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is InventoryError) {
            return Center(child: Text(state.message));
          }
          if (state is InventoryLoaded) {
            return ResponsiveLayout(
              mobileBody: _buildMobileLayout(state),
              tabletBody: _buildTabletLayout(state),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildMobileLayout(InventoryLoaded state) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildKpiRow(state),
              const SizedBox(height: 12),
              _buildSearchBar(),
              const SizedBox(height: 10),
              _buildFilterChips(state.selectedCategory),
            ],
          ),
        ),
        Expanded(
          child: state.filteredProducts.isEmpty
              ? const Center(child: Text('No products found. Tap + to add!'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: state.filteredProducts.length,
                  itemBuilder: (context, index) =>
                      _buildProductCard(state.filteredProducts[index]),
                ),
        ),
      ],
    );
  }

  // --- تصميم التابلت (Sidebar + Grid) ---
  Widget _buildTabletLayout(InventoryLoaded state) {
    return Row(
      children: [
        Container(
          width: 280,
          color: Colors.white,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Overview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _kpiCard('Total Items', '${state.allProducts.length}',
                  Icons.inventory_2, AppTheme.primaryColor),
              const SizedBox(height: 12),
              _kpiCard('Stock Value', '\$${state.totalStockValue.toStringAsFixed(1)}',
                  Icons.attach_money, AppTheme.successColor),
              const SizedBox(height: 12),
              _kpiCard('Low Stock', '${state.lowStockCount}',
                  Icons.warning_amber_rounded, AppTheme.errorColor),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildSearchBar(),
                const SizedBox(height: 12),
                _buildFilterChips(state.selectedCategory),
                const SizedBox(height: 16),
                Expanded(
                  child: state.filteredProducts.isEmpty
                      ? const Center(child: Text('No products found.'))
                      : GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.3,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          itemCount: state.filteredProducts.length,
                          itemBuilder: (context, index) =>
                              _buildProductCard(state.filteredProducts[index]),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKpiRow(InventoryLoaded state) {
    return Row(
      children: [
        Expanded(
          child: _kpiCard('Items', '${state.allProducts.length}',
              Icons.inventory_2, AppTheme.primaryColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _kpiCard('Value', '\$${state.totalStockValue.toStringAsFixed(0)}',
              Icons.attach_money, AppTheme.successColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _kpiCard('Low Stock', '${state.lowStockCount}',
              Icons.warning_amber_rounded, AppTheme.errorColor),
        ),
      ],
    );
  }

  Widget _kpiCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(title,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      onChanged: (val) => context.read<InventoryCubit>().search(val),
      decoration: const InputDecoration(
        hintText: 'Search products...',
        prefixIcon: Icon(Icons.search),
        contentPadding: EdgeInsets.symmetric(vertical: 0),
      ),
    );
  }

  Widget _buildFilterChips(String selected) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = filter == selected;
          return ChoiceChip(
            label: Text(filter),
            selected: isSelected,
            onSelected: (_) =>
                context.read<InventoryCubit>().filterByCategory(filter),
          );
        },
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: product.isLowStock
              ? AppTheme.errorColor.withOpacity(0.5)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          product.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (product.isLowStock) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.errorColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Low',
                            style: TextStyle(
                                color: AppTheme.errorColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.category} • \$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () =>
                      context.read<InventoryCubit>().adjustQuantity(product, -1),
                ),
                Text(
                  '${product.quantity}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline,
                      color: AppTheme.primaryColor),
                  onPressed: () =>
                      context.read<InventoryCubit>().adjustQuantity(product, 1),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _openForm(product: product);
                    } else if (value == 'delete') {
                      context.read<InventoryCubit>().deleteProduct(product.id);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete',
                          style: TextStyle(color: AppTheme.errorColor)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}