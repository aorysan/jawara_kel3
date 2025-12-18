import 'package:flutter/material.dart';
import '../../utils/auth_helper.dart';

/// Widget untuk debugging - menampilkan role user saat ini
/// Gunakan di development, hapus di production
class RoleDebugWidget extends StatelessWidget {
  const RoleDebugWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final role = AuthHelper.getCachedRole();
    final userId = AuthHelper.getCurrentUserId();
    final email = AuthHelper.getCurrentUserEmail();

    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'ðŸ› DEBUG INFO',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text('Role: ${role ?? "Not loaded"}'),
          Text('User ID: ${userId ?? "Not logged in"}'),
          Text('Email: ${email ?? "Not logged in"}'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _buildPermissionChip('Admin', AuthHelper.isAdminSync()),
              _buildPermissionChip(
                'Can Add Warga',
                AuthHelper.canAddWargaSync(),
              ),
              _buildPermissionChip(
                'Can Input Payment',
                AuthHelper.canInputPembayaranSync(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionChip(String label, bool hasPermission) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      backgroundColor: hasPermission
          ? Colors.green.shade100
          : Colors.red.shade100,
      avatar: Icon(
        hasPermission ? Icons.check_circle : Icons.cancel,
        size: 16,
        color: hasPermission ? Colors.green : Colors.red,
      ),
    );
  }
}

