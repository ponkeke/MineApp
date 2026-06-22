import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../utils/color_utils.dart';

class ColorSelectorWidget extends StatelessWidget {
  final List<String> selectedColors;
  final ValueChanged<List<String>> onColorsChanged;

  const ColorSelectorWidget({
    super.key,
    required this.selectedColors,
    required this.onColorsChanged,
  });

  static const List<String> availableColors = [
    'Amarillo', 'Azul', 'Rojo', 'Verde',
    'Blanco', 'Naranja', 'Negro', 'Gris',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: availableColors.map((colorName) {
        final color = ColorUtils.getColor(colorName);
        final isSelected = selectedColors.contains(colorName);
        return GestureDetector(
          onTap: () {
            if (isSelected) {
              onColorsChanged(selectedColors.where((c) => c != colorName).toList());
            } else {
              onColorsChanged([...selectedColors, colorName]);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.15) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? color : AppColors.grisClaro,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  colorName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: AppColors.azulOscuro,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class ColorDisplayWidget extends StatelessWidget {
  final List<String> colors;

  const ColorDisplayWidget({super.key, required this.colors});

  @override
  Widget build(BuildContext context) {
    if (colors.isEmpty) {
      return const Text(
        'Sin colores disponibles',
        style: TextStyle(color: AppColors.grisTexto, fontSize: 13),
      );
    }
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: colors.map((colorName) {
        final color = ColorUtils.getColor(colorName);
        return Tooltip(
          message: colorName,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
