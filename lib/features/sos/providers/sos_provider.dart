import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/sos_repository.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/ai_service.dart';
import '../models/sos_alert.dart';

enum SosStatus {
  idle,
  countingDown,
  sending,
  active,
}

class SosState {
  final SosStatus status;
  final int countdown;
  final SosAlert? currentAlert;
  final String errorMessage;
  final String aiGuidance;

  SosState({
    this.status = SosStatus.idle,
    this.countdown = 10,
    this.currentAlert,
    this.errorMessage = '',
    this.aiGuidance = '',
  });

  SosState copyWith({
    SosStatus? status,
    int? countdown,
    SosAlert? currentAlert,
    String? errorMessage,
    String? aiGuidance,
  }) {
    return SosState(
      status: status ?? this.status,
      countdown: countdown ?? this.countdown,
      currentAlert: currentAlert ?? this.currentAlert,
      errorMessage: errorMessage ?? this.errorMessage,
      aiGuidance: aiGuidance ?? this.aiGuidance,
    );
  }
}

class SosNotifier extends StateNotifier<SosState> {
  SosNotifier() : super(SosState());

  final _sosRepository = SosRepository();
  final _locationService = LocationService.instance;
  Timer? _countdownTimer;

  void startSosCountdown() {
    state = SosState(
      status: SosStatus.countingDown,
      countdown: 10,
    );

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.countdown > 1) {
        state = state.copyWith(countdown: state.countdown - 1);
      } else {
        timer.cancel();
        _triggerSosAlert();
      }
    });
  }

  void cancelSosCountdown() {
    _countdownTimer?.cancel();
    state = SosState(status: SosStatus.idle);
  }

  Future<void> _triggerSosAlert() async {
    state = state.copyWith(status: SosStatus.sending);
    try {
      final pos = await _locationService.getCurrentLocation();
      final double lat = pos?.latitude ?? 0.0;
      final double lng = pos?.longitude ?? 0.0;
      
      final String address = pos != null
          ? await _locationService.getAddressFromLatLng(lat, lng)
          : 'Unknown Location';

      final alert = await _sosRepository.triggerSos(
        latitude: lat,
        longitude: lng,
        address: address,
      );

      state = state.copyWith(
        status: SosStatus.active,
        currentAlert: alert,
        aiGuidance: 'Fetching emergency guidance...',
      );
      
      // Init AI and get guidance
      await AiService.instance.init();
      final guidance = await AiService.instance.getEmergencyGuidance('car crash severe injury bleeding');
      
      if (mounted) {
        state = state.copyWith(aiGuidance: guidance);
      }
    } catch (e) {
      state = state.copyWith(
        status: SosStatus.idle,
        errorMessage: 'Failed to trigger SOS. Please try again.',
      );
    }
  }

  void endSosAlert() {
    state = SosState(status: SosStatus.idle);
  }
}

final sosProvider = StateNotifierProvider<SosNotifier, SosState>((ref) {
  return SosNotifier();
});
