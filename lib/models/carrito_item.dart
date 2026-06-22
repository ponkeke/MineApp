class CarritoItem {
  final String productoId;
  final String nombre;
  final String codigo;
  final double precio;
  int cantidad;
  final String? colorSeleccionado;
  final String? imagenUrl;

  CarritoItem({
    required this.productoId,
    required this.nombre,
    required this.codigo,
    required this.precio,
    this.cantidad = 1,
    this.colorSeleccionado,
    this.imagenUrl,
  });

  double get subtotal => precio * cantidad;

  Map<String, dynamic> toMap() {
    return {
      'productoId': productoId,
      'nombre': nombre,
      'codigo': codigo,
      'precio': precio,
      'cantidad': cantidad,
      'colorSeleccionado': colorSeleccionado,
      'imagenUrl': imagenUrl,
    };
  }
}
