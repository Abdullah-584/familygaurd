import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/restriction_repository.dart';
import '../../data/models/restriction_model.dart';

final restrictionsProvider = FutureProvider<List<RestrictionModel>>((ref) async {
  return ref.read(restrictionRepositoryProvider).getRestrictions();
});
