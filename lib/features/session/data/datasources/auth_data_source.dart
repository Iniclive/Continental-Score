import 'package:firebase_auth/firebase_auth.dart';

/// Acceso a Firebase Auth para la identidad anónima del dispositivo.
class AuthDataSource {
  AuthDataSource(this._auth);

  final FirebaseAuth _auth;

  /// Devuelve el uid del usuario actual o, si no hay, crea uno anónimo.
  /// Firebase Auth conserva el usuario entre ejecuciones, así que solo se
  /// crea la primera vez (DF 5.10).
  Future<String> signInAnonymously() async {
    final current = _auth.currentUser;
    if (current != null) return current.uid;

    final credential = await _auth.signInAnonymously();
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'null-user',
        message: 'signInAnonymously no ha devuelto usuario',
      );
    }
    return user.uid;
  }
}
