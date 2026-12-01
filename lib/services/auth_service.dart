import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abstraction for identity / liveness verification.
///
/// In Demo Mode, [DemoLivenessAuthService] simulates camera readiness and
/// step-by-step liveness prompts. Replace this implementation with
/// `facial_liveness_verification` or your KYC/biometric backend when going live.
abstract class AuthService {
  List<String> get challengePrompts;
  Duration get stepDuration;
  Future<bool> verifyCurrentPassword(String currentPassword);
  Future<void> updatePassword(String newPassword);
}

class DemoLivenessAuthService implements AuthService {
  const DemoLivenessAuthService();

  @override
  List<String> get challengePrompts => const [
        "Blink Twice if you're safe",
        'Please Nod to open',
        'Smile to confirm',
      ];

  @override
  Duration get stepDuration => const Duration(seconds: 2);

  @override
  Future<bool> verifyCurrentPassword(String currentPassword) async {
    return currentPassword.isNotEmpty;
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
}

final authServiceProvider = Provider<AuthService>(
  (ref) => const DemoLivenessAuthService(),
);
