import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';

import '../services/supabase_auth_service.dart';
import 'login_page.dart';

class ManageAddressPage extends StatefulWidget {
  const ManageAddressPage({super.key});

  @override
  State<ManageAddressPage> createState() => _ManageAddressPageState();
}

class _ManageAddressPageState extends State<ManageAddressPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _addresses = [];
  List<Map<String, dynamic>> _cityOptions = [];
  bool _isLoading = true;
  bool _citiesLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
    _fetchCities();
  }

  Future<void> _fetchCities() async {
    try {
      final jsonString = await rootBundle.loadString('assets/cities.json');
      final List<dynamic> data = jsonDecode(jsonString);
      setState(() {
        _cityOptions = data.map<Map<String, dynamic>>((city) => {
          'city_id': city['city_id'].toString(),
          'city_name': city['city_name'] ?? '',
          'province': city['province'] ?? '',
        }).toList();
        _citiesLoaded = true;
      });
    } catch (e) {
      debugPrint('Gagal memuat kota lokal: $e');
    }
  }

  Future<void> _loadAddresses() async {
    final auth = context.read<SupabaseAuthService>();
    final userId = auth.userId;
    if (userId == null) return;
    try {
      final response = await supabase
          .from('addresses')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      setState(() {
        _addresses = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat alamat: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<bool?> _showAddressForm({Map<String, dynamic>? address}) async {
    final auth = context.read<SupabaseAuthService>();
    final userId = auth.userId;
    if (userId == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
      return false;
    }

    final formKey = GlobalKey<FormState>();
    final recipientController = TextEditingController(text: address?['recipient_name'] ?? '');
    final phoneController = TextEditingController(text: address?['phone'] ?? '');
    final streetController = TextEditingController(text: address?['street'] ?? '');
    final postalCodeController = TextEditingController(text: address?['postal_code'] ?? '');
    String? selectedCityId = address?['city_id']?.toString();
    String? selectedCityName = address?['city'];

    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(address != null ? 'Edit Alamat' : 'Tambah Alamat'),
          content: Form(
            key: formKey,
            child: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: recipientController,
                      decoration: const InputDecoration(labelText: 'Nama Penerima'),
                      validator: (value) => value == null || value.isEmpty ? 'Wajib diisi' : null,
                    ),
                    TextFormField(
                      controller: phoneController,
                      decoration: const InputDecoration(labelText: 'Nomor Telepon'),
                      validator: (value) => value == null || value.isEmpty ? 'Wajib diisi' : null,
                    ),
                    TextFormField(
                      controller: streetController,
                      decoration: const InputDecoration(labelText: 'Jalan'),
                      validator: (value) => value == null || value.isEmpty ? 'Wajib diisi' : null,
                    ),
                    TextFormField(
                      controller: postalCodeController,
                      decoration: const InputDecoration(labelText: 'Kode Pos'),
                      validator: (value) => value == null || value.isEmpty ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 10),
                    _citiesLoaded
                        ? DropdownButtonFormField<String>(
                            value: _cityOptions.any((c) => c['city_id'].toString() == selectedCityId)
                                ? selectedCityId
                                : null,
                            isExpanded: true,
                            items: _cityOptions.map<DropdownMenuItem<String>>((city) {
                              final name = '${city['city_name']}, ${city['province']}';
                              return DropdownMenuItem<String>(
                                value: city['city_id'].toString(),
                                child: Text(name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedCityId = value;
                                final selected = _cityOptions.firstWhere(
                                  (c) => c['city_id'].toString() == value,
                                  orElse: () => {},
                                );
                                selectedCityName = selected['city_name'] ?? '';
                              });
                            },
                            decoration: const InputDecoration(
                              labelText: 'Kota',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.isEmpty ? 'Pilih kota' : null,
                          )
                        : const CircularProgressIndicator(),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final data = {
                  'user_id': userId,
                  'recipient_name': recipientController.text,
                  'phone': phoneController.text,
                  'street': streetController.text,
                  'postal_code': postalCodeController.text,
                  'city': selectedCityName,
                  'city_id': selectedCityId,
                };

                try {
                  if (address == null) {
                    await supabase.from('addresses').insert(data);
                  } else {
                    await supabase.from('addresses').update(data).eq('id', address['id']);
                  }

                  if (!mounted) return;
                  Navigator.pop(context, true);
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menyimpan alamat: $e')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAddress(String id) async {
    try {
      await supabase.from('addresses').delete().eq('id', id);
      _loadAddresses();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus alamat: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Alamat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await _showAddressForm();
              if (result == true) _loadAddresses();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _addresses.isEmpty
              ? const Center(child: Text('Belum ada alamat.'))
              : ListView.builder(
                  itemCount: _addresses.length,
                  itemBuilder: (context, index) {
                    final address = _addresses[index];
                    return ListTile(
                      title: Text(address['recipient_name'] ?? ''),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${address['street']}, ${address['city']}, ${address['postal_code']}'),
                          Text('Telp: ${address['phone'] ?? '-'}'),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            final result = await _showAddressForm(address: address);
                            if (result == true) _loadAddresses();
                          } else if (value == 'delete') {
                            _deleteAddress(address['id']);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Hapus')),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
