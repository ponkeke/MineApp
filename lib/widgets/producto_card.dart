import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/producto_model.dart';
import 'stock_indicator.dart';

class ProductoCard extends StatelessWidget {
  final ProductoModel producto;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;

  const ProductoCard({
    super.key,
    required this.producto,
    this.onTap,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _imageHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.azulOscuro),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                _badge(producto.categoria, AppColors.naranjaIndustrial),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '\$${producto.precio.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.azulOscuro),
                    ),
                    const Spacer(),
                    StockIndicator(stock: producto.stock),
                  ],
                ),
                const SizedBox(height: 10),
                _actionButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageHeader() {
    return Container(
      height: 140,
      width: double.infinity,
      color: AppColors.grisClaro,
      child: producto.imagenPrincipal.isNotEmpty
          ? Image.network(
              producto.imagenPrincipal,
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (_, __, ___) => _placeholder(),
            )
          : _placeholder(),
    );
  }

  Widget _actionButtons() {
    if (onAddToCart == null) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.naranjaIndustrial),
            foregroundColor: AppColors.naranjaIndustrial,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(vertical: 8),
          ),
          child: const Text('Ver Detalle', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.naranjaIndustrial),
              foregroundColor: AppColors.naranjaIndustrial,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
            child: const Text('Ver Detalle', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            onPressed: onAddToCart,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.naranjaIndustrial,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
            child: const Text('Agregar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }

  Widget _placeholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.naranjaIndustrial.withOpacity(0.4)),
        const SizedBox(height: 4),
        const Text('Sin imagen', style: TextStyle(fontSize: 12, color: AppColors.grisTexto)),
      ],
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(5)),
      child: Text(text, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
    );
  }
}
