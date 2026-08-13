import '../../data/repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  Future<void> execute(String email, String password, String displayName) {
    return _repository.register(email, password, displayName);
  }
}