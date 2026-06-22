import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../services/cotizacion_service.dart';

class AdminCotizacionesScreen extends StatelessWidget {
  final _cotizacionService = CotizacionService();

  AdminCotizacionesScreen({super.key});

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

  Future<void> _cambiarEstado(BuildContext context, String docId, String nuevoEstado) async {
    try {
      await _cotizacionService.updateEstado(docId, nuevoEstado);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cotización marcada como "$nuevoEstado"'),
          backgroundColor: AppColors.verdeStock,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.rojoStock,
          behavior: SnackBarBehavior.floating,
        ),
      );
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
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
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
                      const Text('Cotización', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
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
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Datos del Cliente', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.azulOscuro)),
                          const SizedBox(height: 10),
                          _clientRow(Icons.person_outlined, 'Nombre', data['clienteNombre'] ?? '—'),
                          const SizedBox(height: 6),
                          _clientRow(Icons.email_outlined, 'Correo', data['clienteCorreo'] ?? '—'),
                          const SizedBox(height: 6),
                          _clientRow(Icons.calendar_today, 'Fecha', _formatDate(data['fechaCreacion'] as Timestamp?)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Productos:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
                  const SizedBox(height: 10),
                  ...productos.asMap().entries.map((entry) {
                    final p = entry.value as Map<String, dynamic>;
                    final idx = entry.key + 1;
                    final precio = (p['precio'] as num?)?.toDouble() ?? 0.0;
                    final cantidad = (p['cantidad'] as num?)?.toInt() ?? 1;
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
                                Text('x$cantidad', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
                                Text('\$${precio.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.naranjaIndustrial, fontWeight: FontWeight.w600)),
                                Text('Total: \$${(precio * cantidad).toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, color: AppColors.grisTexto)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                  if (estado == 'Pendiente') ...[
                    const Text('Acciones:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _cambiarEstado(context, doc.id, 'Revisada');
                        },
                        icon: const Icon(Icons.visibility_outlined),
                        label: const Text('Marcar como Revisada'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.azulOscuro,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _cambiarEstado(context, doc.id, 'Aprobada');
                            },
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('Aprobar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.verdeStock,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _cambiarEstado(context, doc.id, 'Rechazada');
                            },
                            icon: const Icon(Icons.cancel_outlined),
                            label: const Text('Rechazar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.rojoStock,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (estado != 'Pendiente') ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _cambiarEstado(context, doc.id, 'Pendiente');
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Revertir a Pendiente'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.amarilloStock,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _clientRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.naranjaIndustrial),
        const SizedBox(width: 10),
        Text('$label: ', style: const TextStyle(fontSize: 13, color: AppColors.grisTexto)),
        Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.azulOscuro))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cotizaciones')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _cotizacionService.getAllCotizaciones(),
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
                  Icon(Icons.description_outlined, size: 72, color: AppColors.grisMedio),
                  SizedBox(height: 16),
                  Text('No hay cotizaciones', style: TextStyle(color: AppColors.grisTexto, fontSize: 16)),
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
                              Row(
                                children: [
                                  Flexible(child: Text(data['clienteNombre'] ?? '—', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.azulOscuro), overflow: TextOverflow.ellipsis)),
                                ],
                              ),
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
      ),
    );
  }
}
