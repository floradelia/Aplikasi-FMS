import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginHistoryPage extends StatefulWidget {
  const LoginHistoryPage({super.key});

  @override
  State<LoginHistoryPage> createState() => _LoginHistoryPageState();
}

class _LoginHistoryPageState extends State<LoginHistoryPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchLoginHistory();
  }

Future<void> _fetchLoginHistory() async {
  final currentUser = supabase.auth.currentUser;
  final userId = currentUser?.id;
  if (userId == null) {
    setState(() {
      _history = [];
      _loading = false;
    });
    return;
  }

  try {
    final response = await supabase
        .from('user_login_history')
        .select('user_email, login_time')
        .eq('user_id', userId)
        .order('login_time', ascending: false);

        setState(() {
          _history = List<Map<String, dynamic>>.from(response);
          _loading = false;
        });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat riwayat login: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Login')),
      body: _loading
      ? const Center(child: CircularProgressIndicator())
      : _history.isEmpty
      ? const Center(child: Text('Tidak ada riwayat login'))
      : ListView.builder(
        itemCount: _history.length,
        itemBuilder: (context, index) {
          final item = _history[index];
          final email = item['user_email'] ?? '-';
          final loginTime = DateTime.tryParse(item['login_time'] ?? '');
          final localDate = loginTime != null
          ? DateFormat('dd MMMM yyyy').format(loginTime.toLocal())
          : '-';
          return ListTile(
            leading: const Icon(Icons.login),
            title: Text(email),
            subtitle: Text(localDate),
          );
        },
      ),
    );
  }
}