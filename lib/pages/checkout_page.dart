import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../services/order_service.dart';
import '../services/cart_service.dart';
import '../services/supabase_auth_service.dart';
import 'payment_receipt_page.dart';
import 'login_page.dart';

class CheckoutPage extends StatefulWidget {
  final List<CartItem> cartItems;
  final bool isBuyNow;

  const CheckoutPage({
    super.key,
    required this.cartItems,
    this.isBuyNow = false,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final supabase = Supabase.instance.client;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipController = TextEditingController();

  String _shippingMethod = 'jne';
  final String _paymentMethod = 'Bayar di Tempat (COD)';
  double? _shippingCost;

  List<Map<String, dynamic>> _addressList = [];
  Map<String, dynamic>? _selectedAddress;

  bool _isMember = false;
  Map<String, dynamic> _shippingData = {};

  @override
  void initState() {
    super.initState();
    final user = supabase.auth.currentUser;
    if (user != null && user.email != null) {
      _emailController.text = user.email!;
    }
    _loadShippingData();
    _loadAddresses();
    _checkMembership();
  }

  Future<void> _loadShippingData() async {
    final jsonStr = await rootBundle.loadString('assets/shipping_costs.json');
    final data = jsonDecode(jsonStr);
    setState(() {
      _shippingData = data;
    });
  }

  Future<void> _loadAddresses() async {
    final authService = context.read<SupabaseAuthService>();
    final currentUserId = authService.userId;
    if (currentUserId == null) return;
    try {
      final response = await supabase
          .from('addresses')
          .select()
          .eq('user_id', currentUserId)
          .order('created_at', ascending: false);
      setState(() {
        _addressList = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      debugPrint('Gagal memuat alamat: $e');
    }
  }

  void _calculateShippingCost(String destinationCity, String courier) {
    const origin = 'Tangerang Selatan';
    final key = '$origin|$destinationCity|$courier';
    final cost = _shippingData[key]?.toDouble();
    setState(() {
      _shippingCost = cost;
    });
  }

  double _calculateSubtotal() {
    return widget.cartItems.fold(
      0,
      (sum, item) => sum + (item.product.price ?? 0) * item.quantity,
    );
  }

  Future<bool> _checkIsMember(String userId) async {
    final response = await supabase
        .from('join_members')
        .select('id')
        .eq('user_id', userId)
        .maybeSingle();
    return response != null;
  }

  Future<void> _checkMembership() async {
    final authService = context.read<SupabaseAuthService>();
    final currentUserId = authService.userId;
    if (currentUserId == null) return;
    final member = await _checkIsMember(currentUserId);
    setState(() => _isMember = member);
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_shippingCost == null) return;

    final authService = context.read<SupabaseAuthService>();
    final currentUserId = authService.userId;
    if (currentUserId == null) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      return;
    }

    final subtotalValue = _calculateSubtotal();
    final discountValue = _isMember ? subtotalValue * 0.1 : 0.0;
    final totalValue = subtotalValue - discountValue + _shippingCost!;

    final newOrder = Order(
      id: '',
      userId: currentUserId,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      address:
          '${_streetController.text.trim()}, ${_cityController.text.trim()}, ${_zipController.text.trim()}',
      shippingMethod: _shippingMethod,
      paymentMethod: _paymentMethod,
      total: totalValue,
      shippingCost: _shippingCost!,
      isMember: _isMember,
      status: 'pending',
    );

    final newItems = widget.cartItems.map((item) {
      return OrderItem(
        productId: item.productId,
        quantity: item.quantity,
        price: item.product.price ?? 0,
      );
    }).toList();

    try {
      final savedOrder = await OrderService().createOrder(newOrder, newItems);

      if (widget.isBuyNow) {
        await CartService().clearBuyNow(currentUserId);
      } else {
        await CartService().clearCart(currentUserId);
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentReceiptPage(
            order: savedOrder,
            cartItems: widget.cartItems,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat pesanan: $e')),
      );
    }
  }

  Widget _buildPriceRow(String label, double? value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value != null ? 'Rp ${value.toStringAsFixed(0)}' : '-',
            style:
                TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subtotal = _calculateSubtotal();
    final diskon = _isMember ? subtotal * 0.1 : 0;
    final total = _shippingCost != null ? subtotal - diskon + _shippingCost! : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Informasi Pelanggan', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama'), validator: _required),
                  TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Nomor HP'), validator: _required),
                  TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email'), validator: _required),
                  const SizedBox(height: 16),
                  const Text('Alamat Pengiriman', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Map<String, dynamic>>(
                    isExpanded: true,
                    value: _selectedAddress,
                    decoration: const InputDecoration(
                      labelText: 'Pilih alamat',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    selectedItemBuilder: (context) {
                      return _addressList.map((address) {
                        final street = address['street'] ?? '';
                        final cityZip = '${address['city']}, ${address['postal_code']}';
                        return Text('$street, $cityZip', overflow: TextOverflow.ellipsis, maxLines: 1);
                      }).toList();
                    },
                    items: _addressList.map((address) {
                      final street = address['street'] ?? '';
                      final cityZip = '${address['city']}, ${address['postal_code']}';
                      return DropdownMenuItem<Map<String, dynamic>>(
                        value: address,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(street),
                            Text(cityZip, style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (selected) async {
                      setState(() {
                        _selectedAddress = selected;
                        _nameController.text = selected?['recipient_name'] ?? '';
                        _phoneController.text = selected?['phone'] ?? '';
                        _streetController.text = selected?['street'] ?? '';
                        _cityController.text = selected?['city'] ?? '';
                        _zipController.text = selected?['postal_code'] ?? '';
                      });
                      final cityName = selected?['city'] ?? '';
                      if (cityName.isNotEmpty) {
                        _calculateShippingCost(cityName, _shippingMethod);
                      }
                    },
                    validator: (value) => value == null ? 'Silakan pilih alamat' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _shippingMethod,
                    decoration: const InputDecoration(
                      labelText: 'Metode Pengiriman',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'jne', child: Text('JNE')),
                      DropdownMenuItem(value: 'jnt', child: Text('J&T')),
                    ],
                    onChanged: (value) async {
                      setState(() {
                        _shippingMethod = value ?? 'jne';
                      });
                      final city = _selectedAddress?['city'] ?? '';
                      if (city.isNotEmpty) {
                        _calculateShippingCost(city, _shippingMethod);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _paymentMethod,
                    decoration: const InputDecoration(
                      labelText: 'Metode Pembayaran',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Bayar di Tempat (COD)', child: Text('Bayar di Tempat (COD)')),
                    ],
                    onChanged: null,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Rincian Pesanan', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          _buildPriceRow('Subtotal', subtotal),
                          if (_isMember) _buildPriceRow('Diskon Member', -diskon.toDouble()),
                          _buildPriceRow('Ongkos Kirim', _shippingCost),
                          const Divider(),
                          _buildPriceRow('Total Bayar', total ?? 0, bold: true),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _shippingCost != null ? _placeOrder : null,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('Buat Pesanan'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) => (value == null || value.isEmpty) ? 'Wajib diisi' : null;
}
