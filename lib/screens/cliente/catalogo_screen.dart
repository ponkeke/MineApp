import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../models/producto_model.dart';
import '../../models/carrito_item.dart';
import '../../providers/carrito_provider.dart';
import '../../widgets/producto_card.dart';
import '../../widgets/category_chip.dart';
import '../productos/producto_detalle_screen.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final _searchController = TextEditingController();
  String? _selectedCategory;

  static const List<String> _categorias = [
    'Cascos', 'Linternas', 'Respiradores', 'Botas',
    'Chalecos Reflectivos', 'Guantes', 'Lentes de Seguridad',
    'Protección Auditiva', 'Arnés de Seguridad', 'Ropa Industrial',
    'Equipos de Rescate',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar productos...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() {}); })
                  : null,
              filled: true,
              fillColor: AppColors.blanco,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              CategoryChip(label: 'Todas', isSelected: _selectedCategory == null, onTap: () => setState(() => _selectedCategory = null)),
              const SizedBox(width: 8),
              ..._categorias.map((cat) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CategoryChip(label: cat, isSelected: _selectedCategory == cat, onTap: () => setState(() => _selectedCategory = cat)),
              )),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: _buildList(query),
        ),
      ],
    );
  }

  Widget _buildList(String query) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('productos')
          .where('estado', isEqualTo: true)
          .orderBy('nombre')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        var productos = (snapshot.data?.docs ?? [])
            .map((doc) => ProductoModel.fromMap(doc.data(), doc.id))
            .toList();

        if (_selectedCategory != null) {
          productos = productos.where((p) => p.categoria == _selectedCategory).toList();
        }

        if (query.isNotEmpty) {
          productos = productos.where((p) =>
            p.nombre.toLowerCase().contains(query) ||
            p.codigo.toLowerCase().contains(query) ||
            p.categoria.toLowerCase().contains(query)
          ).toList();
        }

        if (productos.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: AppColors.grisMedio),
                const SizedBox(height: 16),
                const Text('No se encontraron productos', style: TextStyle(color: AppColors.grisTexto, fontSize: 16)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 4, bottom: 16),
          itemCount: productos.length,
          itemBuilder: (context, index) {
            final prod = productos[index];
            return ProductoCard(
              producto: prod,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductoDetalleScreen(producto: prod))),
              onAddToCart: () {
                context.read<CarritoProvider>().addItem(
                  CarritoItem(
                    productoId: prod.id ?? '',
                    nombre: prod.nombre,
                    codigo: prod.codigo,
                    precio: prod.precio,
                    imagenUrl: prod.imagenPrincipal.isNotEmpty ? prod.imagenPrincipal : null,
                  ),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Producto agregado al carrito'),
                    backgroundColor: AppColors.verdeStock,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
