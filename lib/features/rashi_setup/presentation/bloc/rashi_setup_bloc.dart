import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../../core/data/mock_data_repository.dart';
import '../../../../core/entities/rashi_entity.dart';

// Events
abstract class RashiSetupEvent extends Equatable {
  const RashiSetupEvent();
  @override List<Object?> get props => [];
}

class RashiSetupToggleModeEvent extends RashiSetupEvent {
  final bool knowsRashi;
  const RashiSetupToggleModeEvent(this.knowsRashi);
  @override List<Object?> get props => [knowsRashi];
}

class RashiSetupSelectManualEvent extends RashiSetupEvent {
  final String rashiId;
  const RashiSetupSelectManualEvent(this.rashiId);
  @override List<Object?> get props => [rashiId];
}

class RashiSetupCalculateFromDOBEvent extends RashiSetupEvent {
  final DateTime dateOfBirth;
  final TimeOfDay? timeOfBirth;
  final String? placeOfBirth;
  const RashiSetupCalculateFromDOBEvent({required this.dateOfBirth, this.timeOfBirth, this.placeOfBirth});
  @override List<Object?> get props => [dateOfBirth];
}

class RashiSetupSubmitEvent extends RashiSetupEvent {
  final String name;
  const RashiSetupSubmitEvent({required this.name});
  @override List<Object?> get props => [name];
}

// States
abstract class RashiSetupState extends Equatable {
  const RashiSetupState();
  @override List<Object?> get props => [];
}

class RashiSetupInitial extends RashiSetupState { const RashiSetupInitial(); }

class RashiSetupInProgress extends RashiSetupState {
  final bool? knowsRashi;
  final String? selectedRashiId;
  final DateTime? dateOfBirth;
  final TimeOfDay? timeOfBirth;
  final String? calculatedRashiId;

  const RashiSetupInProgress({
    this.knowsRashi, this.selectedRashiId,
    this.dateOfBirth, this.timeOfBirth, this.calculatedRashiId,
  });

  RashiSetupInProgress copyWith({
    bool? knowsRashi, String? selectedRashiId,
    DateTime? dateOfBirth, TimeOfDay? timeOfBirth, String? calculatedRashiId,
  }) => RashiSetupInProgress(
    knowsRashi: knowsRashi ?? this.knowsRashi,
    selectedRashiId: selectedRashiId ?? this.selectedRashiId,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    timeOfBirth: timeOfBirth ?? this.timeOfBirth,
    calculatedRashiId: calculatedRashiId ?? this.calculatedRashiId,
  );

  String? get finalRashiId => selectedRashiId ?? calculatedRashiId;
  bool get canProceed {
    if (knowsRashi == null) return false;
    if (knowsRashi! && selectedRashiId == null) return false;
    if (!knowsRashi! && dateOfBirth == null) return false;
    return true;
  }
  @override List<Object?> get props => [knowsRashi, selectedRashiId, dateOfBirth, calculatedRashiId];
}

class RashiSetupComplete extends RashiSetupState {
  final String rashiId;
  final RashiEntity rashi;
  const RashiSetupComplete({required this.rashiId, required this.rashi});
  @override List<Object?> get props => [rashiId];
}

class RashiSetupError extends RashiSetupState {
  final String message;
  const RashiSetupError(this.message);
  @override List<Object?> get props => [message];
}

// BLoC
class RashiSetupBloc extends Bloc<RashiSetupEvent, RashiSetupState> {
  RashiSetupBloc() : super(const RashiSetupInitial()) {
    on<RashiSetupToggleModeEvent>(_onToggle);
    on<RashiSetupSelectManualEvent>(_onSelectManual);
    on<RashiSetupCalculateFromDOBEvent>(_onCalculate);
    on<RashiSetupSubmitEvent>(_onSubmit);
  }

  RashiSetupInProgress _current() =>
      state is RashiSetupInProgress ? state as RashiSetupInProgress : const RashiSetupInProgress();

  void _onToggle(RashiSetupToggleModeEvent e, Emitter<RashiSetupState> emit) =>
      emit(_current().copyWith(knowsRashi: e.knowsRashi));

  void _onSelectManual(RashiSetupSelectManualEvent e, Emitter<RashiSetupState> emit) =>
      emit(_current().copyWith(selectedRashiId: e.rashiId));

  void _onCalculate(RashiSetupCalculateFromDOBEvent e, Emitter<RashiSetupState> emit) {
    final rashiId = RashiCalculator.calculateRashiFromDOB(e.dateOfBirth);
    emit(_current().copyWith(dateOfBirth: e.dateOfBirth, timeOfBirth: e.timeOfBirth, calculatedRashiId: rashiId));
  }

  void _onSubmit(RashiSetupSubmitEvent e, Emitter<RashiSetupState> emit) {
    final cur = _current();
    if (cur.finalRashiId == null) { emit(const RashiSetupError('Please select your Rashi')); return; }
    final rashi = MockDataRepository.allRashis.firstWhere((r) => r.id == cur.finalRashiId);
    emit(RashiSetupComplete(rashiId: rashi.id, rashi: rashi));
  }
}
