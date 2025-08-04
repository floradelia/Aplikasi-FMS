import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthService extends ChangeNotifier {
  final SupabaseClient supabase;

  User? _currentUser;
  String? _lastError;
  bool _isLoading = true; 

  bool get isAuthenticated => _currentUser != null;
  String? get lastError => _lastError;
  bool get isLoading => _isLoading; 

  String? get userId => _currentUser?.id;
  User? get user => _currentUser;

  SupabaseAuthService({required this.supabase}) {
    supabase.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;

      debugPrint('Auth event: $event'); 

      if (event == AuthChangeEvent.signedIn || event == AuthChangeEvent.initialSession) {
        _currentUser = session?.user;
        _lastError = null; 
      } else if (event == AuthChangeEvent.signedOut) {
        _currentUser = null;
        _lastError = null; 
      } else if (event == AuthChangeEvent.userUpdated) {
        _currentUser = session?.user;
      } else if (event == AuthChangeEvent.tokenRefreshed) {
        _currentUser = session?.user;
      } else if (event == AuthChangeEvent.passwordRecovery) {
      }

      _isLoading = false; 
      notifyListeners(); 
    });
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true; 
    _lastError = null; 
    notifyListeners(); 

    try {
      final AuthResponse response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await supabase.from('user_login_history').insert({
          'user_id': response.user!.id,
          'user_email': response.user!.email,
          'login_time': DateTime.now().toIso8601String(),
        });
      }
      return null; 
    } on AuthException catch (e) {
      _lastError = e.message; 
      debugPrint('Login failed: ${e.message}');
      return e.message; 
    } catch (e) {
      _lastError = 'Terjadi kesalahan tak terduga: ${e.toString()}';
      debugPrint('Login failed: ${e.toString()}');
      return _lastError; 
    } finally {
      _isLoading = false; 
    }
  }


  Future<String?> register(String email, String password) async {
    try {
      final AuthResponse response = await supabase.auth.signUp(
        email: email,
        password: password,
      );
      if (response.user != null) {
        return null; // Registrasi berhasil
      } else {
        return 'Registrasi gagal: Pengguna tidak dibuat.';
      }
    } on AuthException catch (e) {
      debugPrint('Register error: ${e.message}');
      return e.message;
    } catch (e) {
      debugPrint('Register error: $e');
      return 'Terjadi kesalahan tak terduga saat registrasi: $e';
    }
  }


  Future<void> logout() async {
    _isLoading = true; 
    notifyListeners(); 
    try {
      await supabase.auth.signOut();
    } on AuthException catch (e) {
      _lastError = e.message;
      debugPrint('Logout error: ${e.message}');
    } catch (e) {
      _lastError = 'Terjadi kesalahan tak terduga saat logout: ${e.toString()}';
      debugPrint('Logout error: ${e.toString()}');
    } finally {
      _isLoading = false; 
      notifyListeners(); 
    }
  }

  
  Future<bool> signInWithGoogle({
    String redirectUrl = 'io.supabase.flutter://login-callback/',
  }) async {
    try {
      await supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectUrl,
      );
      return true;
    } catch (e) {
      debugPrint('Google login error: $e');
      _lastError = 'Google login failed: ${e.toString()}';
      notifyListeners(); 
      return false;
    }
  }

 
  Future<bool> changePassword(String newPassword) async {
    try {
      await supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return true;
    } catch (e) {
      debugPrint('Change password error: $e');
      _lastError = 'Change password failed: ${e.toString()}';
      notifyListeners(); 
      return false;
    }
  }
}