import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/auth_screen.dart';

class AuthSupa {
  final supaAuth = Supabase.instance.client.auth;

  Future<bool> signUp(String email, String pass) async {
    try {
      final res = await supaAuth.signUp(email: email, password: pass);
      if (res.user != null) {
        return true; // ✅ Signup successful
      }
      return false;
    } on AuthException catch (e) {
      // Supabase specific error
      throw Exception(e.message);
    } catch (e) {
      // Other errors
      throw Exception('Signup failed: $e');
    }
  }

  Future<bool> login(String email, String pass) async {
    try {
      final res = await supaAuth.signInWithPassword(email: email, password: pass);
      if (res.user != null) {
        return true; // ✅ Login successful
      }
      return false;
    } on AuthException catch (e) {
      // Supabase throws this automatically on invalid credentials
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<void> logout(BuildContext context) async {
    await supaAuth.signOut();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => AuthScreen(),), (route) => false,);
  }
}
