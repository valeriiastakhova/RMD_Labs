import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab1/data/services/network_service.dart';
import 'package:lab1/domain/repositories/i_auth_repository.dart';
import 'package:lab1/logic/auth/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final IAuthRepository _authRepository;
  final NetworkService _networkService;

  AuthCubit(this._authRepository, this._networkService)
    : super(const AuthInitial());

  Future<void> loadProfile() async {
    emit(const AuthLoading());
    final name = await _authRepository.getCurrentUser();
    final email = await _authRepository.getCurrentEmail();
    emit(
      AuthAuthenticated(
        userName: name ?? 'Користувач',
        email: email ?? 'Не вказано',
      ),
    );
  }

  Future<void> signIn(String email, String password) async {
    emit(const AuthLoading());
    if (!await _networkService.hasConnection()) {
      emit(const AuthError('Немає підключення до Інтернету'));
      return;
    }
    try {
      final cleanEmail = email.trim();
      final success = await _authRepository.signIn(cleanEmail, password);
      if (success) {
        final name = await _authRepository.getCurrentUser();
        emit(
          AuthAuthenticated(userName: name ?? 'Користувач', email: cleanEmail),
        );
      } else {
        emit(const AuthError('Невірний email або пароль'));
      }
    } catch (_) {
      emit(const AuthError('Помилка з\'єднання із сервером'));
    }
  }

  Future<void> signUp(String name, String email, String password) async {
    emit(const AuthLoading());
    if (!await _networkService.hasConnection()) {
      emit(const AuthError('Немає підключення до Інтернету'));
      return;
    }
    try {
      final cleanName = name.trim();
      final cleanEmail = email.trim();
      final success = await _authRepository.signUp(
        cleanName,
        cleanEmail,
        password,
      );
      if (success) {
        emit(AuthAuthenticated(userName: cleanName, email: cleanEmail));
      } else {
        emit(const AuthError('Користувач з таким email вже існує'));
      }
    } catch (_) {
      emit(const AuthError('Помилка реєстрації на сервері'));
    }
  }

  Future<void> logOut() async {
    emit(const AuthLoading());
    await _authRepository.logOut();
    emit(const AuthUnauthenticated());
  }
}
