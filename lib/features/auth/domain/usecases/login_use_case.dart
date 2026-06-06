import '../../data/datasources/auth_remote_data_source.dart';

class LoginUseCase {
  LoginUseCase({required AuthRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final AuthRemoteDataSource _remoteDataSource;

  Future<dynamic> signInWithGoogle() {
    return _remoteDataSource.signInWithGoogle();
  }
}
