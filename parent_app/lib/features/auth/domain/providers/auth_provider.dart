import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/models/user_model.dart';
import '../entities/user_entity.dart';

enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthState {
  final AuthStatus status;
  final UserEntity? user;
  final String? error;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  bool _isLoggingIn = false;

  @override
  AuthState build() {
    _init();
    return const AuthState(status: AuthStatus.initial);
  }

  void _init() {
    ref.read(authRepositoryProvider).authState.listen((authState) {
      if (_isLoggingIn) return;
      if (authState.event == AuthChangeEvent.signedIn) {
        _loadUser();
      } else if (authState.event == AuthChangeEvent.signedOut) {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    });
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final user = await ref.read(authRepositoryProvider).getCurrentUser();
      if (user != null) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: _toEntity(user),
        );
      } else {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    _isLoggingIn = true;
    try {
      final userModel = await ref
          .read(authRepositoryProvider)
          .login(email, password)
          .timeout(const Duration(seconds: 15));
      state = AuthState(
        status: AuthStatus.authenticated,
        user: _toEntity(userModel),
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: _mapAuthError(e),
      );
    } finally {
      _isLoggingIn = false;
    }
  }

  Future<void> register(String email, String password, String displayName) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    _isLoggingIn = true;
    try {
      final userModel = await ref
          .read(authRepositoryProvider)
          .register(email, password, displayName)
          .timeout(const Duration(seconds: 15));
      state = AuthState(
        status: AuthStatus.authenticated,
        user: _toEntity(userModel),
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: _mapAuthError(e),
      );
    } finally {
      _isLoggingIn = false;
    }
  }

  UserEntity _toEntity(UserModel m) => UserEntity(
    id: m.id,
    email: m.email,
    displayName: m.displayName,
    role: m.role,
    createdAt: m.createdAt,
  );

  Future<void> resetPassword(String email) async {
    try {
      await ref.read(authRepositoryProvider).resetPassword(email);
    } catch (e) {
      state = state.copyWith(error: _mapAuthError(e));
    }
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  String _mapAuthError(Object error) {
    if (error is TimeoutException) {
      return 'Connection timed out. Please check your internet and try again.';
    }
    if (error is AuthException) {
      switch (error.code) {
        case 'invalid_credentials':
          return 'Invalid email or password';
        case 'email_taken':
          return 'An account with this email already exists';
        case 'weak_password':
          return 'Password is too weak';
        case 'user_not_found':
          return 'No account found with this email';
        case 'email_not_confirmed':
          return 'Please confirm your email first';
        default:
          return error.message;
      }
    }
    return 'An unexpected error occurred. Please try again.';
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
