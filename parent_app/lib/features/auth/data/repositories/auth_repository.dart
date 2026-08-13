import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(AuthRemoteDataSource());
});

class AuthRepository {
  final AuthRemoteDataSource _dataSource;

  AuthRepository(this._dataSource);

  Future<UserModel> login(String email, String password) {
    return _dataSource.signInWithEmail(email, password);
  }

  Future<UserModel> register(String email, String password, String displayName) {
    return _dataSource.signUp(email: email, password: password, displayName: displayName);
  }

  Future<void> resetPassword(String email) {
    return _dataSource.resetPassword(email);
  }

  Future<void> logout() {
    return _dataSource.signOut();
  }

  Future<UserModel?> getCurrentUser() {
    return _dataSource.getCurrentUser();
  }

  Stream<AuthState> get authState => _dataSource.authState;
}