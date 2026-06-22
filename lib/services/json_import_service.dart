import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto_model.dart';

class JsonImportService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<bool> isCollectionEmpty() async {
    final snapshot = await _db.collection('productos').limit(1).get();
    return snapshot.docs.isEmpty;
  }

  Future<void> importFromJson() async {
    final isEmpty = await isCollectionEmpty();
    if (!isEmpty) return;

    final jsonString = await rootBundle.loadString('assets/data/productos.json');
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    final batch = _db.batch();

    for (final item in jsonList) {
      final producto = ProductoModel.fromJson(item as Map<String, dynamic>);
      final docRef = _db.collection('productos').doc();
      batch.set(docRef, producto.toMap());
    }

    await batch.commit();
  }
}
