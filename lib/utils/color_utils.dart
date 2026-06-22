import 'package:flutter/material.dart';

class ColorUtils {
  static const Map<String, Color> colorMap = {
    'Amarillo': Color(0xFFF1C40F),
    'Rojo': Color(0xFFE74C3C),
    'Azul': Color(0xFF2980B9),
    'Verde': Color(0xFF27AE60),
    'Blanco': Color(0xFFECF0F1),
    'Naranja': Color(0xFFE67E22),
    'Negro': Color(0xFF2C3E50),
    'Gris': Color(0xFF95A5A6),
  };

  static Color getColor(String nombre) {
    return colorMap[nombre] ?? Colors.grey;
  }
}
