import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/focus_mode_repository.dart';
import '../../data/models/focus_session_model.dart';
import '../../../auth/domain/providers/auth_provider.dart';

class FocusModeState {
  final FocusSession? activeSession;
  final bool isLoading;
  final String? error;

  const FocusModeState({this.activeSession, this.isLoading = false, this.error});

  FocusModeState copyWith({FocusSession? activeSession, bool? isLoading, String? error}) {
    return FocusModeState(
      activeSession: activeSession ?? this.activeSession,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class FocusModeNotifier extends Notifier<FocusModeState> {
  @override
  FocusModeState build() => const FocusModeState();

  Future<void> activateFocusMode(String deviceId, int durationMinutes, List<String> allowedApps) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final parentId = ref.read(authProvider).user?.id ?? '';
      final session = await ref
          .read(focusModeRepositoryProvider)
          .activateFocusMode(deviceId, parentId, durationMinutes, allowedApps);
      state = FocusModeState(activeSession: session);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deactivateFocusMode() async {
    if (state.activeSession?.id == null) return;
    await ref.read(focusModeRepositoryProvider).deactivateFocusMode(state.activeSession!.id!);
    state = const FocusModeState();
  }
}

final focusModeProvider = NotifierProvider<FocusModeNotifier, FocusModeState>(FocusModeNotifier.new);
