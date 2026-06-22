import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              color: AppColors.naranjaIndustrial,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: AppColors.naranjaIndustrial.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 48),
          ),
          const SizedBox(height: 20),
          Text(auth.userName ?? 'Usuario', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.azulOscuro)),
          const SizedBox(height: 4),
          Text('Cliente', style: TextStyle(fontSize: 14, color: AppColors.grisTexto.withOpacity(0.8))),
          const SizedBox(height: 32),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _perfilItem(Icons.person_outlined, 'Nombre', auth.userName ?? '—'),
                  const Divider(height: 24),
                  _perfilItem(Icons.email_outlined, 'Correo', '—'),
                  const Divider(height: 24),
                  _perfilItem(Icons.badge_outlined, 'Rol', 'Cliente'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () async {
                await auth.logout();
                if (!context.mounted) return;
                Navigator.pushReplacementNamed(context, '/login');
              },
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar Sesión', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.rojoStock,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _perfilItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.naranjaIndustrial, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.grisTexto, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 16, color: AppColors.azulOscuro, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}
