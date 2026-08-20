import 'package:flash_forge_ai/models/user/user_model.dart';

import '../services/auth/auth_service.dart';

class AuthRepository {
  final AuthService _authService;

  AuthRepository(this._authService);

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _authService.signInWithEmail(email: email, password: password);
  }

  Future<UserModel> registerWithEmail({
    required String email,
    required String password,
  }) async {
    return await _authService.signUpWithEmail(email: email, password: password);
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  UserModel? get currentUser => _authService.currentUser;

  Stream<UserModel?> get authStateChanges => _authService.authStateChanges;
}