import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'product_model.dart';

class InventoryRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Box _hiveBox = Hive.box('products_box');

  String get _userId => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

CollectionReference<Map<String, dynamic>> get _productsRef =>
    _firestore.collection('users').doc(_userId).collection('products');

  Future<List<ProductModel>> fetchProducts() async {
    try {
      final snapshot = await _productsRef.get();
      final products = snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), docId: doc.id))
          .toList();

      await _hiveBox.clear();
      for (var product in products) {
        await _hiveBox.put(product.id, product.toMap());
      }
      return products;
    } catch (_) {
      return _hiveBox.values
          .map((item) => ProductModel.fromMap(Map<dynamic, dynamic>.from(item)))
          .toList();
    }
  }
// c 
  Future<ProductModel> addProduct(ProductModel product) async {
    final docRef = _productsRef.doc();
    final newProduct = product.copyWith(id: docRef.id);
    await docRef.set(newProduct.toMap());
    await _hiveBox.put(newProduct.id, newProduct.toMap());
    return newProduct;
  }
// u
  Future<void> updateProduct(ProductModel product) async {
    await _productsRef.doc(product.id).update(product.toMap());
    await _hiveBox.put(product.id, product.toMap());
  }

  // D
  Future<void> deleteProduct(String productId) async {
    await _productsRef.doc(productId).delete();
    await _hiveBox.delete(productId);
  }
}