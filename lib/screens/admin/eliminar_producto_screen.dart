import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../models/producto_model.dart';
import '../../services/producto_service.dart';
import '../../widgets/producto_card.dart';

class EliminarProductoScreen extends StatelessWidget {
  final _productoService = ProductoService();

  EliminarProductoScreen({super.key});

  void _confirmDelete(BuildContext context, ProductoModel producto) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar Producto'),
        content: Text('¿Está seguro de eliminar "${producto.nombre}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              await _productoService.deleteProducto(producto.id!);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Producto eliminado'),
                  backgroundColor: AppColors.rojoStock,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.rojoStock),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Eliminar Producto')),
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
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            itemCount: productos.length,
            itemBuilder: (context, index) {
              final producto = productos[index];
              return ProductoCard(producto: producto, onTap: () => _confirmDelete(context, producto));
            },
          );
        },
      ),
    );
  }
}
