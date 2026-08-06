/// Represents the currently authenticated user.
/// Kept as a plain model (not a Hive object) since auth state
/// comes from Firebase, not local storage.
class UserModel {
  final String uid;
  final String email;
  final bool isEmailVerified;
  final bool dropboxConnected;

  const UserModel({
    required this.uid,
    required this.email,
    this.isEmailVerified = false,
    this.dropboxConnected = false,
  });

  UserModel copyWith({
    bool? isEmailVerified,
    bool? dropboxConnected,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      dropboxConnected: dropboxConnected ?? this.dropboxConnected,
    );
  }

  /// Maps a Firebase User object into this app's UserModel.
  /// Keeps Firebase-specific types out of ViewModels and Views.
  factory UserModel.fromFirebaseUser({
    required String uid,
    required String? email,
    required bool emailVerified,
  }) {
    return UserModel(
      uid: uid,
      email: email ?? '',
      isEmailVerified: emailVerified,
    );
  }
}