import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/supabase_auth_service.dart';
import 'change_password_page.dart';
import 'login_history_page.dart';
import 'manage_address_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<SupabaseAuthService>();
    final userEmail = auth.supabase.auth.currentUser?.email ?? 'Tidak diketahui';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 12),
          const Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFF8BA989),
              child: Icon(Icons.person, size: 50, color: Colors.white),
            ),
          ),

          const SizedBox(height: 24),
          const Divider(),
          const Text('Keamanan & Akun', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          ListTile(
            leading: const Icon(Icons.email),
            title: Text(userEmail),
          ),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text('Ubah Kata Sandi'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Riwayat Login'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoginHistoryPage()),
              );
            },
          ),
          const Divider(),
          const Text('Alamat', style: TextStyle(fontWeight: FontWeight.bold)),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text('Kelola Alamat'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ManageAddressPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
