import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/supabase_auth_service.dart'; // Pastikan path ini benar
import 'pages/home_page.dart'; // Pastikan path ini benar
import 'pages/products_page.dart'; // Pastikan path ini benar
import 'pages/login_page.dart'; // Pastikan path ini benar
import 'pages/cart_page.dart'; // Pastikan path ini benar
import 'pages/wishlist_page.dart'; // Pastikan path ini benar
import 'pages/profile_page.dart'; // Pastikan path ini benar

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Supabase
  await Supabase.initialize(
    url: 'https://tbvvziqltehmemrhqvom.supabase.co', // URL Supabase Anda
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRidnZ6aXFsdGVobWVtcmhxdm9tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDYwMzY4MjMsImV4cCI6MjA2MTYxMjgyM30.zCvqAfvsL6mfYPgO3nXOYqtj5sNs64Mpk6VFXrf4Kls', // Anon Key Supabase Anda
  );

  final supabaseClient = Supabase.instance.client;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SupabaseAuthService(supabase: supabaseClient),
        ),
      ],
      child: const MyApp(),
    ),
  );

  // --- BAGIAN INI DIHAPUS ---
  // Listener ini redundan karena sudah ada di SupabaseAuthService
  // supabaseClient.auth.onAuthStateChange.listen((data) {
  //   final event = data.event;
  //   final session = data.session;
  //   if (event == AuthChangeEvent.signedIn) {
  //     debugPrint('User signed in: ${session?.user.email}');
  //   } else if (event == AuthChangeEvent.signedOut) {
  //     debugPrint('User signed out');
  //   }
  // });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FMS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8BA989),
          primary: const Color(0xFF8BA989),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      // --- PERUBAHAN UTAMA DI SINI: Menggunakan Consumer untuk menentukan halaman awal ---
      home: Consumer<SupabaseAuthService>(
        builder: (context, authService, _) {
          if (authService.isLoading) {
            // Tampilkan layar loading saat inisialisasi Supabase Auth
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Colors.green),
              ),
            );
          } else {
            // Jika sudah selesai loading (baik sudah login atau belum),
            // selalu tampilkan MainNavigationPage.
            // MainNavigationPage akan menangani tampilan LoginPage/ProfilePage di tab terakhir.
            return const MainNavigationPage();
          }
        },
      ),
      // Rute sekunder masih dapat didefinisikan di sini jika diperlukan
      // untuk navigasi langsung ke halaman tertentu (misalnya dari notifikasi atau deep link).
      // Namun, rute '/' tidak lagi digunakan sebagai initialRoute karena `home` sudah menentukannya.
      routes: {
        // '/cart' dan '/wishlist' bisa tetap dipertahankan
        '/cart': (context) => const CartPage(),
        '/wishlist': (context) => const WishlistPage(),
        // Rute '/account' mungkin redundan jika ProfilePage diakses via BottomNavigationBar
        // atau jika MainNavigationPage sudah menangani navigasi ke ProfilePage.
        // Jika Anda ingin bisa langsung navigasi ke ProfilePage dari luar MainNavigationPage,
        // pastikan Anda menangani status autentikasi di ProfilePage itu sendiri.
        // '/account': (context) => const ProfilePage(),
      },
    );
  }
}

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<SupabaseAuthService>();

    // Daftar halaman untuk BottomNavigationBar.
    // Tab "Profil" akan menampilkan ProfilePage jika login, atau LoginPage jika belum.
    final List<Widget> pages = [
      const HomePage(),
      const ProductsPage(),
      authService.isAuthenticated ? const ProfilePage() : const LoginPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('FMS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              Navigator.of(context).pushNamed('/wishlist');
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.of(context).pushNamed('/cart');
            },
          ),
          // Tombol logout bisa ditambahkan di sini jika diinginkan
          // atau tetap di dalam ProfilePage.
          // if (authService.isAuthenticated)
          //   IconButton(
          //     icon: const Icon(Icons.logout),
          //     onPressed: () async {
          //       await authService.logout();
          //       // Tidak perlu navigasi di sini, MyApp's Consumer akan menangani
          //       // pengalihan ke LoginPage secara otomatis.
          //     },
          //   ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Produk',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: authService.isAuthenticated ? 'Profil' : 'Masuk', // Label dinamis
          ),
        ],
      ),
    );
  }
}