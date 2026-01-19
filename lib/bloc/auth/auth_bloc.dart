// ignore_for_file: avoid_print

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/models/user.dart';
import 'package:my_app/services/api_client.dart';
import 'package:my_app/services/auth_service.dart';
import 'package:my_app/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Events
abstract class AuthEvent {}

class AppStarted extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  LoginRequested({required this.email, required this.password});
}

class RegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  RegisterRequested({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
  });
}

class LogoutRequested extends AuthEvent {}

// States
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User user;
  final String token;
  AuthAuthenticated({required this.user, required this.token});
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError({required this.message});
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;
  final UserService _userService;
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  AuthBloc({
    required AuthService authService,
    required UserService userService,
    required ApiClient apiClient,
    required SharedPreferences prefs,
  }) : _authService = authService,
       _userService = userService,
       _apiClient = apiClient,
       _prefs = prefs,
       super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    print('🚀 App started');
    emit(AuthLoading());

    final token = _prefs.getString('auth_token');

    if (token == null) {
      print('❌ No token found');
      emit(AuthUnauthenticated());
      return;
    }

    try {
      print('🔑 Validating token...');
      _apiClient.setToken(token);
      final user = await _userService.getProfile();

      print('✅ User logged in: ${user.email}');
      emit(AuthAuthenticated(user: user, token: token));
    } catch (e) {
      print('❌ Token invalid');
      await _prefs.remove('auth_token');
      _apiClient.clearToken();
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('🔐 Login requested');
    emit(AuthLoading());

    try {
      final response = await _authService.login(
        email: event.email,
        password: event.password,
      );

      final token = response['token'] as String;
      final userData = response['user'] as Map<String, dynamic>;
      final user = User.fromJson(userData);

      await _prefs.setString('auth_token', token);
      _apiClient.setToken(token);

      print('✅ Login successful');
      emit(AuthAuthenticated(user: user, token: token));
    } catch (e) {
      print('❌ Login failed: $e');
      emit(AuthError(message: e.toString()));
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('📝 Register requested');
    emit(AuthLoading());

    try {
      final response = await _authService.register(
        email: event.email,
        password: event.password,
        firstName: event.firstName,
        lastName: event.lastName,
      );

      final token = response['token'] as String;
      final userData = response['user'] as Map<String, dynamic>;
      final user = User.fromJson(userData);

      await _prefs.setString('auth_token', token);
      _apiClient.setToken(token);

      print('✅ Registration successful');
      emit(AuthAuthenticated(user: user, token: token));
    } catch (e) {
      print('❌ Registration failed: $e');
      emit(AuthError(message: e.toString()));
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('🚪 Logout requested');
    emit(AuthLoading());

    await _prefs.remove('auth_token');
    _apiClient.clearToken();

    print('✅ Logged out');
    emit(AuthUnauthenticated());
  }
}
