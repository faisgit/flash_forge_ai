import 'package:firebase_auth/firebase_auth.dart';
import 'package:flash_forge_ai/models/user/user_model.dart';
import 'package:flash_forge_ai/core/errors/app_expections.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  //  ----- Sign in -----
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _toUserModel(credential.user!);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw const UserNotFoundException();
      } else if (e.code == 'wrong-password' ||
          e.code == 'invalid-credential' ||
          e.code == 'user-disabled') {
        throw const InvalidCredentialsException();
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  //  ----- Sign Up -----
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _toUserModel(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } catch (e) {
      rethrow;
    }
  }

  // ---- Sign out -----
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  // ----- Current Session -----

  UserModel? get currentUser {
    final user = _firebaseAuth.currentUser;
    return user == null ? null : _toUserModel(user);
  }

  //  --- auth state changes -----
  Stream<UserModel?> get authStateChanges => _firebaseAuth
      .authStateChanges()
      .map((User? user) => user == null ? null : _toUserModel(user));

  // ---- Helper -----
  UserModel _toUserModel(User user) {
    return UserModel(uid: user.uid, email: user.email!);
  }


  AuthException _mapAuthException(FirebaseAuthException e){
    switch (e.code) {
      case 'user-not-found':
          return const UserNotFoundException();
      case 'wrong-password':
      case 'invalid-credential':
      case 'user-disabled':
        return const InvalidCredentialsException();
      case 'email-already-in-use':
        return const AuthException("An account with this email already exists");
      case 'invalid-email':
        return const AuthException("That email address looks invalid");
      case 'weak-password':
        return const AuthException("Password is too weak. Please choose a stronger one.");
      case 'too-many-requests':
        return const AuthException("Too many attempts. Please try again later.");
      default:
        return AuthException(e.message ?? "Authentication failed. Please try again.");
    }
  }
}
