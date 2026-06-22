import 'package:flutter/material.dart';
import '../models/carrito_item.dart';

class CarritoProvider extends ChangeNotifier {
  final List<CarritoItem> _items = [];

  List<CarritoItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.length;
  int get totalProductos => _items.fold(0, (sum, item) => sum + item.cantidad);
  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.subtotal);

  void addItem(CarritoItem item) {
    final index = _items.indexWhere(
      (i) => i.productoId == item.productoId && i.colorSeleccionado == item.colorSeleccionado,
    );
    if (index >= 0) {
      _items[index].cantidad += item.cantidad;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void removeItem(String productoId) {
    _items.removeWhere((i) => i.productoId == productoId);
    notifyListeners();
  }

  void updateCantidad(String productoId, int cantidad) {
    final index = _items.indexWhere((i) => i.productoId == productoId);
    if (index >= 0) {
      if (cantidad <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].cantidad = cantidad;
      }
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
