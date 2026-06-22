import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto_model.dart';

class ProductoService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> getProductosStream() {
    return _db
        .collection('productos')
        .where('estado', isEqualTo: true)
        .orderBy('nombre')
        .snapshots();
  }

  Future<void> addProducto(ProductoModel producto) async {
    await _db.collection('productos').add(producto.toMap());
  }

  Future<void> updateProducto(String id, ProductoModel producto) async {
    await _db.collection('productos').doc(id).update(producto.toMap());
  }

  Future<void> deleteProducto(String id) async {
    await _db.collection('productos').doc(id).update({'estado': false});
  }
}
