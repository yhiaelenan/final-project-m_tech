import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../data/product_model.dart';
import '../logic/inventory_cubit.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product; // null للإضافة، وقيمة للتعديل

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
  late TextEditingController _minStockController;
  String _selectedCategory = 'Electronics';

  final List<String> _categories = [
    'Electronics',
    'Groceries',
    'Clothing',
    'Accessories',
    'General',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _priceController = TextEditingController(
      text: widget.product != null ? widget.product!.price.toString() : '',
    );
    _quantityController = TextEditingController(
      text: widget.product != null ? widget.product!.quantity.toString() : '',
    );
    _minStockController = TextEditingController(
      text: (widget.product?.minStockAlert ?? 5).toString(),
    );
    if (widget.product != null &&
        _categories.contains(widget.product!.category)) {
      _selectedCategory = widget.product!.category;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final product = ProductModel(
        id: widget.product?.id ?? '',
        name: _nameController.text.trim(),
        category: _selectedCategory,
        price: double.parse(_priceController.text),
        quantity: int.parse(_quantityController.text),
        minStockAlert: int.parse(_minStockController.text),
      );

      if (widget.product == null) {
        context.read<InventoryCubit>().addProduct(product);
      } else {
        context.read<InventoryCubit>().updateProduct(product);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add New Product'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    controller: _nameController,
                    label: 'Product Name',
                    prefixIcon: Icons.inventory_2_outlined,
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Enter product name' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: _categories
                        .map((cat) =>
                            DropdownMenuItem(value: cat, child: Text(cat)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _priceController,
                    label: 'Price (\$)',
                    prefixIcon: Icons.attach_money,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (val) =>
                        val == null || double.tryParse(val) == null
                            ? 'Enter valid price'
                            : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _quantityController,
                          label: 'Quantity',
                          prefixIcon: Icons.numbers,
                          keyboardType: TextInputType.number,
                          validator: (val) =>
                              val == null || int.tryParse(val) == null
                                  ? 'Invalid'
                                  : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _minStockController,
                          label: 'Min Alert',
                          prefixIcon: Icons.warning_amber_rounded,
                          keyboardType: TextInputType.number,
                          validator: (val) =>
                              val == null || int.tryParse(val) == null
                                  ? 'Invalid'
                                  : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton(
                    onPressed: _save,
                    child: Text(isEditing ? 'Update Product' : 'Save Product'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}