import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/repositories/player_repository.dart';

class SleepTimerState extends Equatable {
  const SleepTimerState({
    this.active = false,
    this.remaining = Duration.zero,
    this.total = Duration.zero,
  });

  final bool active;
  final Duration remaining;
  final Duration total;

  @override
  List<Object?> get props => [active, remaining, total];
}

/// Counts down then fades the volume to zero before stopping playback (X3).
/// A plain [Timer] drives both the countdown and the fade — a Cubit has no
/// `vsync`, so an `AnimationController` is the wrong tool here.
class SleepTimerCubit extends Cubit<SleepTimerState> {
  SleepTimerCubit(this._player) : super(const SleepTimerState());

  final PlayerRepository _player;

  static const Duration _fadeWindow = Duration(seconds: 5);

  Timer? _ticker;
  Duration _remaining = Duration.zero;
  Duration _total = Duration.zero;

  void start(Duration duration) {
    if (duration <= Duration.zero) return;
    cancel(restoreVolume: false);
    _total = duration;
    _remaining = duration;
    emit(SleepTimerState(active: true, remaining: _remaining, total: _total));
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Future<void> _tick() async {
    _remaining -= const Duration(seconds: 1);

    if (_remaining <= Duration.zero) {
      _ticker?.cancel();
      _ticker = null;
      await _player.stop();
      await _player.setVolume(1); // restore for the next station
      emit(const SleepTimerState());
      return;
    }

    // Ramp the volume down over the final seconds for a gentle fade-out.
    if (_remaining <= _fadeWindow) {
      final v = (_remaining.inMilliseconds / _fadeWindow.inMilliseconds).clamp(
        0.0,
        1.0,
      );
      await _player.setVolume(v);
    }
    emit(SleepTimerState(active: true, remaining: _remaining, total: _total));
  }

  void cancel({bool restoreVolume = true}) {
    _ticker?.cancel();
    _ticker = null;
    if (restoreVolume && state.active) {
      _player.setVolume(1);
    }
    if (state.active) emit(const SleepTimerState());
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
