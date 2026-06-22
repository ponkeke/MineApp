import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../models/producto_model.dart';
import '../../services/producto_service.dart';

class InventarioScreen extends StatelessWidget {
  final _productoService = ProductoService();

  InventarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _productoService.getProductosStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.grisMedio),
                  SizedBox(height: 16),
                  Text('No hay productos', style: TextStyle(color: AppColors.grisTexto, fontSize: 16)),
                ],
              ),
            );
          }

          final productos = docs.map((doc) => ProductoModel.fromMap(doc.data(), doc.id)).toList();
          final total = productos.length;
          final totalStock = productos.fold<int>(0, (sum, p) => sum + p.stock);
          final agotados = productos.where((p) => p.stock < 10).length;
          final stockBajo = productos.where((p) => p.stock >= 10 && p.stock <= 20).length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _resumenCard(total, totalStock, stockBajo, agotados),
              const SizedBox(height: 20),
              const Text('Todos los Productos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
              const SizedBox(height: 10),
              ...productos.map((p) => _productoRow(p)),
            ],
          );
        },
      ),
    );
  }

  Widget _resumenCard(int total, int totalStock, int stockBajo, int agotados) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Resumen de Inventario', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _stat('Total', total.toString(), Icons.inventory_2_outlined, AppColors.azulOscuro)),
              const SizedBox(width: 12),
              Expanded(child: _stat('Stock Total', totalStock.toString(), Icons.inventory_outlined, AppColors.verdeStock)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _stat('Stock Bajo', stockBajo.toString(), Icons.warning_amber_rounded, AppColors.amarilloStock)),
              const SizedBox(width: 12),
              Expanded(child: _stat('Agotados', agotados.toString(), Icons.error_outline, AppColors.rojoStock)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.grisTexto)),
        ],
      ),
    );
  }

  Widget _productoRow(ProductoModel p) {
    Color c;
    IconData i;
    if (p.stock < 10) { c = AppColors.rojoStock; i = Icons.error_outline; }
    else if (p.stock <= 20) { c = AppColors.amarilloStock; i = Icons.warning_amber_rounded; }
    else { c = AppColors.verdeStock; i = Icons.check_circle_outline; }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(i, color: c),
        ),
        title: Text(p.nombre, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text('Código: ${p.codigo}', style: const TextStyle(fontSize: 12, color: AppColors.grisTexto)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Text('${p.stock}', style: TextStyle(fontWeight: FontWeight.bold, color: c, fontSize: 15)),
        ),
      ),
    );
  }
}
