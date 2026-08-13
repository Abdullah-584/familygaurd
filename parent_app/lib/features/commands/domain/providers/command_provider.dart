import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/command_repository.dart';

final commandProvider = Provider<CommandRepository>((ref) {
  return ref.read(commandRepositoryProvider);
});
