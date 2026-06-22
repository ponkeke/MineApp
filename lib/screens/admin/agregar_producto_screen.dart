import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../models/producto_model.dart';
import '../../services/producto_service.dart';
import '../../widgets/color_selector_widget.dart';

class AgregarProductoScreen extends StatefulWidget {
  final ProductoModel? producto;

  const AgregarProductoScreen({super.key, this.producto});

  @override
  State<AgregarProductoScreen> createState() => _AgregarProductoScreenState();
}

class _AgregarProductoScreenState extends State<AgregarProductoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _codigoCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  final _proveedorCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  String _categoria = 'Cascos';
  List<String> _colores = [];
  bool _isSaving = false;

  final _productoService = ProductoService();

  static const List<String> _categorias = [
    'Cascos', 'Linternas', 'Respiradores', 'Botas',
    'Chalecos Reflectivos', 'Guantes', 'Lentes de Seguridad',
    'Protección Auditiva', 'Arnés de Seguridad', 'Ropa Industrial',
    'Equipos de Rescate',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.producto != null) {
      final p = widget.producto!;
      _nombreCtrl.text = p.nombre;
      _codigoCtrl.text = p.codigo;
      _descripcionCtrl.text = p.descripcion;
      _proveedorCtrl.text = p.proveedor;
      _precioCtrl.text = p.precio.toString();
      _stockCtrl.text = p.stock.toString();
      _categoria = p.categoria;
      _colores = List.from(p.coloresDisponibles);
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _codigoCtrl.dispose();
    _descripcionCtrl.dispose();
    _proveedorCtrl.dispose();
    _precioCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final producto = ProductoModel(
      nombre: _nombreCtrl.text.trim(),
      codigo: _codigoCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim(),
      categoria: _categoria,
      proveedor: _proveedorCtrl.text.trim(),
      precio: double.parse(_precioCtrl.text.trim()),
      stock: int.parse(_stockCtrl.text.trim()),
      coloresDisponibles: _colores,
      imagenPrincipal: widget.producto?.imagenPrincipal ?? '',
      imagenes: widget.producto?.imagenes ?? [],
      fechaCreacion: widget.producto?.fechaCreacion,
    );

    try {
      if (widget.producto != null) {
        await _productoService.updateProducto(widget.producto!.id!, producto);
      } else {
        await _productoService.addProducto(producto);
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.producto != null ? 'Producto actualizado exitosamente' : 'Producto creado exitosamente'),
          backgroundColor: AppColors.verdeStock,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.rojoStock,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.producto != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Editar Producto' : 'Crear Producto')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _section('Información del Producto', [
                TextFormField(controller: _nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre *', prefixIcon: Icon(Icons.shopping_bag_outlined)), validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null),
                const SizedBox(height: 14),
                TextFormField(controller: _codigoCtrl, decoration: const InputDecoration(labelText: 'Código *', prefixIcon: Icon(Icons.tag_outlined)), validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null),
                const SizedBox(height: 14),
                TextFormField(controller: _descripcionCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Descripción', prefixIcon: Icon(Icons.description_outlined), alignLabelWithHint: true)),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _categoria,
                  decoration: const InputDecoration(labelText: 'Categoría *', prefixIcon: Icon(Icons.category_outlined)),
                  items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _categoria = v!),
                ),
                const SizedBox(height: 14),
                TextFormField(controller: _proveedorCtrl, decoration: const InputDecoration(labelText: 'Proveedor', prefixIcon: Icon(Icons.business_outlined))),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: TextFormField(controller: _precioCtrl, decoration: const InputDecoration(labelText: 'Precio *', prefixIcon: Icon(Icons.attach_money)), keyboardType: TextInputType.number, validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null)),
                    const SizedBox(width: 14),
                    Expanded(child: TextFormField(controller: _stockCtrl, decoration: const InputDecoration(labelText: 'Stock *', prefixIcon: Icon(Icons.inventory_outlined)), keyboardType: TextInputType.number, validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null)),
                  ],
                ),
              ]),
              const SizedBox(height: 14),
              _section('Colores Disponibles', [
                ColorSelectorWidget(selectedColors: _colores, onColorsChanged: (c) => setState(() => _colores = c)),
              ]),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(isEditing ? 'Actualizar Producto' : 'Crear Producto', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}
