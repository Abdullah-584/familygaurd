import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/enrollment_repository.dart';

class EnrollmentState {
  final bool isEnrolled;
  final bool isLoading;
  final String? error;
  final bool pairingSuccess;

  const EnrollmentState({
    this.isEnrolled = false,
    this.isLoading = false,
    this.error,
    this.pairingSuccess = false,
  });

  EnrollmentState copyWith({
    bool? isEnrolled,
    bool? isLoading,
    String? error,
    bool? pairingSuccess,
  }) {
    return EnrollmentState(
      isEnrolled: isEnrolled ?? this.isEnrolled,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      pairingSuccess: pairingSuccess ?? this.pairingSuccess,
    );
  }
}

class EnrollmentNotifier extends Notifier<EnrollmentState> {
  @override
  EnrollmentState build() {
    _checkStatus();
    return const EnrollmentState();
  }

  Future<void> _checkStatus() async {
    final enrolled = await ref.read(enrollmentRepositoryProvider).checkEnrollmentStatus();
    state = state.copyWith(isEnrolled: enrolled);
  }

  Future<bool> pairDevice(String code, String deviceName) async {
    state = state.copyWith(isLoading: true, error: null);
    final success = await ref.read(enrollmentRepositoryProvider).pairDevice(code, deviceName);
    if (success) {
      state = state.copyWith(isLoading: false, pairingSuccess: true);
    } else {
      state = state.copyWith(isLoading: false, error: 'Invalid or expired pairing code', pairingSuccess: false);
    }
    return success;
  }

  Future<bool> completeEnrollment(String androidVersion, String appVersion) async {
    state = state.copyWith(isLoading: true);
    final success = await ref.read(enrollmentRepositoryProvider).completeEnrollment(androidVersion, appVersion);
    state = state.copyWith(isLoading: false, isEnrolled: success);
    return success;
  }
}

final enrollmentProvider = NotifierProvider<EnrollmentNotifier, EnrollmentState>(EnrollmentNotifier.new);
