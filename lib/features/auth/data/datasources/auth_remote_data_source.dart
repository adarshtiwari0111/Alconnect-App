import '../services/auth_services.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource({required AuthServices authServices})
      : _authServices = authServices;

  final AuthServices _authServices;

  Future<dynamic> signInWithGoogle() {
    return _authServices.signInWithGoogle();
  }

  Future<dynamic> firebaseLoginSignUp() {
    return _authServices.firebaseLoginSignUp();
  }

  Future<dynamic> getCurrentUser() {
    return _authServices.getUserDetails();
  }

  Future<dynamic> logout() {
    return _authServices.logout();
  }
}
