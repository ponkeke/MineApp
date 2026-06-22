import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/carrito_item.dart';

class CotizacionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> solicitarCotizacion({
    required String clienteId,
    required String clienteNombre,
    required String clienteCorreo,
    required List<CarritoItem> productos,
  }) async {
    final totalProductos = productos.fold<int>(0, (sum, p) => sum + p.cantidad);
    await _db.collection('cotizaciones').add({
      'clienteId': clienteId,
      'clienteNombre': clienteNombre,
      'clienteCorreo': clienteCorreo,
      'productos': productos.map((p) => p.toMap()).toList(),
      'fechaCreacion': FieldValue.serverTimestamp(),
      'estado': 'Pendiente',
      'totalProductos': totalProductos,
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getCotizaciones(String clienteId) {
    return _db
        .collection('cotizaciones')
        .where('clienteId', isEqualTo: clienteId)
        .orderBy('fechaCreacion', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getAllCotizaciones() {
    return _db
        .collection('cotizaciones')
        .orderBy('fechaCreacion', descending: true)
        .snapshots();
  }

  Future<void> updateEstado(String cotizacionId, String nuevoEstado) async {
    await _db.collection('cotizaciones').doc(cotizacionId).update({
      'estado': nuevoEstado,
    });
  }
}
