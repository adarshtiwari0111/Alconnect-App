import 'package:flutter/foundation.dart';

import '../../domain/usecases/login_use_case.dart';
import '../../domain/usecases/logout_use_case.dart';
import 'auth_state.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required LoginUseCase loginUseCase,
    LogoutUseCase? logoutUseCase,
  })  : _loginUseCase = loginUseCase,
        _logoutUseCase = logoutUseCase;

  final LoginUseCase _loginUseCase;
  final LogoutUseCase? _logoutUseCase;

  AuthState _state = const AuthState();
  AuthState get state => _state;

  Future<void> signInWithGoogle() async {
    _setState(_state.copyWith(isLoading: true, errorMessage: null));

    try {
      await _loginUseCase.signInWithGoogle();
      _setState(_state.copyWith(isLoading: false));
    } catch (error) {
      _setState(
        _state.copyWith(
          isLoading: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> logout() async {
    if (_logoutUseCase == null) {
      return;
    }

    _setState(_state.copyWith(isLoading: true, errorMessage: null));

    try {
      await _logoutUseCase.call();
      _setState(_state.copyWith(isLoading: false));
    } catch (error) {
      _setState(
        _state.copyWith(
          isLoading: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void _setState(AuthState state) {
    _state = state;
    notifyListeners();
  }
}
