import 'package:flutter/material.dart';
import '../core/constants.dart';

class StockIndicator extends StatelessWidget {
  final int stock;

  const StockIndicator({super.key, required this.stock});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    IconData icon;

    if (stock > 20) {
      color = AppColors.verdeStock;
      label = 'Disponible';
      icon = Icons.check_circle;
    } else if (stock >= 10) {
      color = AppColors.amarilloStock;
      label = 'Stock Bajo';
      icon = Icons.warning_amber_rounded;
    } else {
      color = AppColors.rojoStock;
      label = 'Agotado';
      icon = Icons.error;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
