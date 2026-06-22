import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/carrito_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/cotizacion_service.dart';

class CarritoScreen extends StatelessWidget {
  const CarritoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<CarritoProvider>();

    if (carrito.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 80, color: AppColors.grisMedio),
            const SizedBox(height: 16),
            const Text('Tu carrito está vacío', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
            const SizedBox(height: 8),
            const Text('Agrega productos para solicitar una cotización', style: TextStyle(color: AppColors.grisTexto)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: carrito.items.length,
            itemBuilder: (context, index) {
              final item = carrito.items[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 64, height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.grisClaro,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: item.imagenUrl != null && item.imagenUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(item.imagenUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.inventory_2_outlined, color: AppColors.grisMedio)),
                              )
                            : const Icon(Icons.inventory_2_outlined, color: AppColors.grisMedio),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.nombre, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.azulOscuro), maxLines: 2, overflow: TextOverflow.ellipsis),
                            if (item.colorSeleccionado != null) ...[
                              const SizedBox(height: 2),
                              Text('Color: ${item.colorSeleccionado}', style: const TextStyle(fontSize: 12, color: AppColors.grisTexto)),
                            ],
                            const SizedBox(height: 4),
                            Text('\$${item.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.naranjaIndustrial)),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, size: 22),
                                onPressed: () => carrito.updateCantidad(item.productoId, item.cantidad - 1),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                color: AppColors.grisTexto,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                child: Text('${item.cantidad}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, size: 22),
                                onPressed: () => carrito.updateCantidad(item.productoId, item.cantidad + 1),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                color: AppColors.naranjaIndustrial,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.rojoStock, size: 20),
                            onPressed: () => carrito.removeItem(item.productoId),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.blanco,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
          ),
          child: SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    const Text('Subtotal:', style: TextStyle(fontSize: 14, color: AppColors.grisTexto)),
                    const Spacer(),
                    Text('${carrito.totalProductos} productos', style: const TextStyle(fontSize: 13, color: AppColors.grisTexto)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Text('Total:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
                    const Spacer(),
                    Text('\$${carrito.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.naranjaIndustrial)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final auth = context.read<AuthProvider>();
                      final cotService = CotizacionService();
                      try {
                        await cotService.solicitarCotizacion(
                          clienteId: auth.userId ?? '',
                          clienteNombre: auth.userName ?? '',
                          clienteCorreo: auth.userEmail ?? '',
                          productos: carrito.items,
                        );
                        carrito.clear();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cotización solicitada exitosamente'),
                            backgroundColor: AppColors.verdeStock,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: AppColors.rojoStock,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('Solicitar Cotización', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.naranjaIndustrial,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => carrito.clear(),
                  child: const Text('Vaciar carrito', style: TextStyle(color: AppColors.rojoStock)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
