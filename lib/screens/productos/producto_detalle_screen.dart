import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/producto_model.dart';
import '../../models/carrito_item.dart';
import '../../providers/carrito_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/cotizacion_service.dart';
import '../../utils/color_utils.dart';
import '../../widgets/stock_indicator.dart';

class ProductoDetalleScreen extends StatefulWidget {
  final ProductoModel producto;

  const ProductoDetalleScreen({super.key, required this.producto});

  @override
  State<ProductoDetalleScreen> createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends State<ProductoDetalleScreen> {
  String? _selectedColor;
  bool _isSolicitando = false;

  void _agregarAlCarrito() {
    context.read<CarritoProvider>().addItem(
      CarritoItem(
        productoId: widget.producto.id ?? '',
        nombre: widget.producto.nombre,
        codigo: widget.producto.codigo,
        precio: widget.producto.precio,
        imagenUrl: widget.producto.imagenPrincipal.isNotEmpty ? widget.producto.imagenPrincipal : null,
        colorSeleccionado: _selectedColor,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Producto agregado al carrito'),
        backgroundColor: AppColors.verdeStock,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _solicitarCotizacion() async {
    final auth = context.read<AuthProvider>();
    final carrito = context.read<CarritoProvider>();
    if (carrito.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agregue productos al carrito primero'),
          backgroundColor: AppColors.rojoStock,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _isSolicitando = true);
    try {
      await CotizacionService().solicitarCotizacion(
        clienteId: auth.userId ?? '',
        clienteNombre: auth.userName ?? '',
        clienteCorreo: auth.userEmail ?? '',
        productos: carrito.items,
      );
      carrito.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cotización solicitada exitosamente'),
          backgroundColor: AppColors.verdeStock,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.rojoStock,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSolicitando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.producto.nombre)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoCard(),
                  const SizedBox(height: 16),
                  if (widget.producto.coloresDisponibles.isNotEmpty) _colorsSelector(),
                  const SizedBox(height: 24),
                  _actionButtons(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      height: 260,
      color: AppColors.grisClaro,
      child: widget.producto.imagenPrincipal.isNotEmpty
          ? Image.network(widget.producto.imagenPrincipal, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder())
          : _placeholder(),
    );
  }

  Widget _placeholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.inventory_2_outlined, size: 80, color: AppColors.naranjaIndustrial.withOpacity(0.4)),
        const SizedBox(height: 8),
        const Text('Sin imagen disponible', style: TextStyle(color: AppColors.grisTexto, fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _infoCard() {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(widget.producto.nombre, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: AppColors.verdeStock.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: Text('\$${widget.producto.precio.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.verdeStock)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8, runSpacing: 6,
              children: [
                _tag(widget.producto.codigo, AppColors.naranjaIndustrial),
                _tag(widget.producto.categoria, AppColors.grafito),
                _tag(widget.producto.proveedor, AppColors.azulOscuro),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            _row(Icons.description_outlined, 'Descripción', widget.producto.descripcion),
            const SizedBox(height: 14),
            _row(Icons.business_outlined, 'Proveedor', widget.producto.proveedor),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.inventory_outlined, size: 20, color: AppColors.naranjaIndustrial),
                const SizedBox(width: 12),
                const Text('Stock: ', style: TextStyle(fontSize: 14, color: AppColors.grisTexto, fontWeight: FontWeight.w500)),
                const SizedBox(width: 4),
                StockIndicator(stock: widget.producto.stock),
                const Spacer(),
                Text('${widget.producto.stock} unidades', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _colorsSelector() {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.palette_outlined, color: AppColors.naranjaIndustrial, size: 22),
                const SizedBox(width: 8),
                const Text('Seleccionar Color', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
                if (_selectedColor != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: ColorUtils.getColor(_selectedColor!).withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
                    child: Text(_selectedColor!, style: TextStyle(fontSize: 11, color: ColorUtils.getColor(_selectedColor!), fontWeight: FontWeight.w600)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10, runSpacing: 10,
              children: widget.producto.coloresDisponibles.map((colorName) {
                final color = ColorUtils.getColor(colorName);
                final isSelected = _selectedColor == colorName;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = isSelected ? null : colorName),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? AppColors.naranjaIndustrial : Colors.white,
                        width: isSelected ? 3 : 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isSelected ? color.withOpacity(0.6) : color.withOpacity(0.3),
                          blurRadius: isSelected ? 10 : 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: _agregarAlCarrito,
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text('Agregar al Carrito', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.naranjaIndustrial,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: _isSolicitando ? null : _solicitarCotizacion,
            icon: _isSolicitando
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.description_outlined),
            label: const Text('Solicitar Cotización', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.azulOscuro,
              side: const BorderSide(color: AppColors.azulOscuro),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.naranjaIndustrial),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.grisTexto, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 15, color: AppColors.azulOscuro)),
            ],
          ),
        ),
      ],
    );
  }
}
