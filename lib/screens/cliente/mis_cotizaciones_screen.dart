import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../services/cotizacion_service.dart';

class MisCotizacionesScreen extends StatelessWidget {
  const MisCotizacionesScreen({super.key});

  String _formatDate(Timestamp? ts) {
    if (ts == null) return '—';
    final d = ts.toDate();
    return '${d.day}/${d.month}/${d.year}';
  }

  Color _estadoColor(String estado) {
    switch (estado) {
      case 'Pendiente': return AppColors.amarilloStock;
      case 'Revisada': return AppColors.azulOscuro;
      case 'Aprobada': return AppColors.verdeStock;
      case 'Rechazada': return AppColors.rojoStock;
      default: return AppColors.grisMedio;
    }
  }

  void _showDetalle(BuildContext context, QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final productos = (data['productos'] as List<dynamic>?) ?? [];
    final estado = data['estado'] as String? ?? 'Pendiente';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(color: AppColors.grisMedio, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Text('Detalle de Cotización', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(color: _estadoColor(estado).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(estado, style: TextStyle(fontWeight: FontWeight.w600, color: _estadoColor(estado))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('ID: ${doc.id.substring(0, 8)}...', style: const TextStyle(fontSize: 12, color: AppColors.grisTexto)),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text('Productos solicitados:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
                  const SizedBox(height: 12),
                  ...productos.asMap().entries.map((entry) {
                    final p = entry.value as Map<String, dynamic>;
                    final idx = entry.key + 1;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 32, height: 32,
                              decoration: BoxDecoration(color: AppColors.naranjaIndustrial.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('$idx', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.naranjaIndustrial))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p['nombre'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.azulOscuro)),
                                  const SizedBox(height: 2),
                                  Text('Código: ${p['codigo'] ?? ''}', style: const TextStyle(fontSize: 12, color: AppColors.grisTexto)),
                                  if (p['colorSeleccionado'] != null)
                                    Text('Color: ${p['colorSeleccionado']}', style: const TextStyle(fontSize: 12, color: AppColors.grisTexto)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('x${p['cantidad'] ?? 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
                                Text('\$${(p['precio'] as num?)?.toStringAsFixed(2) ?? '0.00'}', style: const TextStyle(color: AppColors.naranjaIndustrial, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthProvider>().userId ?? '';
    if (userId.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.grisMedio),
            const SizedBox(height: 16),
            const Text('Error de autenticación', style: TextStyle(color: AppColors.grisTexto, fontSize: 16)),
          ],
        ),
      );
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: CotizacionService().getCotizaciones(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.description_outlined, size: 80, color: AppColors.grisMedio),
                const SizedBox(height: 16),
                const Text('No tienes cotizaciones', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
                const SizedBox(height: 8),
                const Text('Solicita tu primera cotización desde el carrito', style: TextStyle(color: AppColors.grisTexto)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data();
            final estado = data['estado'] as String? ?? 'Pendiente';
            final productos = (data['productos'] as List<dynamic>?) ?? [];
            final fecha = data['fechaCreacion'] as Timestamp?;
            final totalItems = data['totalProductos'] as int? ?? productos.length;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _showDetalle(context, doc),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: _estadoColor(estado).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.description_outlined, color: _estadoColor(estado)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Cotización #${doc.id.substring(0, 8)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.azulOscuro)),
                            const SizedBox(height: 4),
                            Text('$totalItems productos • ${_formatDate(fecha)}', style: const TextStyle(fontSize: 13, color: AppColors.grisTexto)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _estadoColor(estado).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(estado, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _estadoColor(estado))),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
