import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../models/producto_model.dart';
import '../../services/producto_service.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/producto_card.dart';

import '../productos/producto_detalle_screen.dart';
import 'agregar_producto_screen.dart';
import 'editar_producto_screen.dart';
import 'eliminar_producto_screen.dart';
import 'inventario_screen.dart';
import 'admin_cotizaciones_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_getTitle())),
      drawer: _buildDrawer(),
      body: _getBody(),
    );
  }

  String _getTitle() => 'Dashboard';

  Widget _getBody() => const _DashboardHome();

  void _selectItem(int index) {
    Navigator.pop(context);
    switch (index) {
      case 1:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminProductosList()));
        break;
      case 2:
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AgregarProductoScreen()));
        break;
      case 3:
        Navigator.push(context, MaterialPageRoute(builder: (_) => EditarProductoScreen()));
        break;
      case 4:
        Navigator.push(context, MaterialPageRoute(builder: (_) => EliminarProductoScreen()));
        break;
      case 5:
        Navigator.push(context, MaterialPageRoute(builder: (_) => InventarioScreen()));
        break;
      case 6:
        Navigator.push(context, MaterialPageRoute(builder: (_) => AdminCotizacionesScreen()));
        break;
      default:
        setState(() => _selectedIndex = index);
    }
  }

  void _logout() async {
    Navigator.pop(context);
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        color: AppColors.azulOscuro,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.naranjaIndustrial,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.shield_outlined, color: Colors.white, size: 38),
                    ),
                    const SizedBox(height: 14),
                    const Text('Admin Panel', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text('Gestión de EPP', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.6))),
                  ],
                ),
              ),
              const Divider(color: Colors.white12, height: 1),
              Expanded(
                child: Column(
                  children: [
                    _drawerItem(Icons.home_outlined, 'Inicio', 0),
                    _drawerItem(Icons.inventory_2_outlined, 'Productos', 1),
                    _drawerItem(Icons.add_circle_outline, 'Crear Producto', 2),
                    _drawerItem(Icons.edit_outlined, 'Editar Producto', 3),
                    _drawerItem(Icons.delete_outline, 'Eliminar Producto', 4),
                    _drawerItem(Icons.bar_chart_outlined, 'Inventario', 5),
                    _drawerItem(Icons.description_outlined, 'Cotizaciones', 6),
                  ],
                ),
              ),
              const Divider(color: Colors.white12, height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.white70),
                title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.white, fontSize: 15)),
                onTap: _logout,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, int index) {
    final selected = _selectedIndex == index && index < 2;
    return ListTile(
      leading: Icon(icon, color: selected ? AppColors.naranjaIndustrial : Colors.white70),
      title: Text(
        label,
        style: TextStyle(
          color: selected ? AppColors.naranjaIndustrial : Colors.white,
          fontSize: 15,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      onTap: () => _selectItem(index),
    );
  }
}

class _DashboardHome extends StatelessWidget {
  const _DashboardHome();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('productos')
          .where('estado', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final productos = docs.map((d) => ProductoModel.fromMap(d.data(), d.id)).toList();
        final total = productos.length;
        final stockBajo = productos.where((p) => p.stock >= 10 && p.stock <= 20).length;
        final categorias = productos.map((p) => p.categoria).toSet().length;

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bienvenido Administrador', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
              const SizedBox(height: 4),
              const Text('Panel de control MineSafety', style: TextStyle(fontSize: 14, color: AppColors.grisTexto)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: _metricCard('Total Productos', total.toString(), Icons.inventory_2_outlined, AppColors.azulOscuro)),
                  const SizedBox(width: 12),
                  Expanded(child: _metricCard('Stock Bajo', stockBajo.toString(), Icons.warning_amber_rounded, AppColors.amarilloStock)),
                  const SizedBox(width: 12),
                  Expanded(child: _metricCard('Categorías', categorias.toString(), Icons.category_outlined, AppColors.naranjaIndustrial)),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Acciones Rápidas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  children: [
                    _actionCard(Icons.inventory_2_outlined, 'Productos', 'Ver listado', AppColors.naranjaIndustrial, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminProductosList()))),
                    _actionCard(Icons.add_circle_outline, 'Crear Producto', 'Nuevo registro', AppColors.verdeStock, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgregarProductoScreen()))),
                    _actionCard(Icons.bar_chart_outlined, 'Inventario', 'Ver stocks', AppColors.grafito, () => Navigator.push(context, MaterialPageRoute(builder: (_) => InventarioScreen()))),
                    _actionCard(Icons.logout, 'Cerrar Sesión', 'Salir', AppColors.rojoStock, () {
                      context.read<AuthProvider>().logout();
                      Navigator.pushReplacementNamed(context, '/login');
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _metricCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blanco,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.grisTexto)),
        ],
      ),
    );
  }

  Widget _actionCard(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 52, height: 52, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 28)),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.azulOscuro)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.grisTexto)),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminProductosList extends StatelessWidget {
  const AdminProductosList({super.key});

  @override
  Widget build(BuildContext context) {
    final productoService = ProductoService();
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: productoService.getProductosStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 72, color: AppColors.grisMedio),
                  SizedBox(height: 16),
                  Text('No hay productos disponibles', style: TextStyle(color: AppColors.grisTexto, fontSize: 16)),
                ],
              ),
            );
          }
          final productos = docs.map((doc) => ProductoModel.fromMap(doc.data(), doc.id)).toList();
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            itemCount: productos.length,
            itemBuilder: (context, index) {
              final producto = productos[index];
              return ProductoCard(
                producto: producto,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductoDetalleScreen(producto: producto))),
              );
            },
          );
        },
      ),
    );
  }
}
