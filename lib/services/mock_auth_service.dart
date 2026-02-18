// lib/services/mock_auth_service.dart
import 'package:flutter/material.dart';

class MockAuthService {
  static Future<bool> signInWithEmailAndPassword(
      String email, String password) async {
    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    // Simple validation - accept any non-empty email and password
    if (email.isNotEmpty && password.isNotEmpty) {
      debugPrint('✅ Mock login successful for: $email');
      return true;
    }
    return false;
  }

  static Future<bool> createUserWithEmailAndPassword(
      String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    if (email.isNotEmpty && password.isNotEmpty) {
      debugPrint('✅ Mock signup successful for: $email');
      return true;
    }
    return false;
  }

  static Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    debugPrint('✅ Mock password reset email sent to: $email');
  }
}
