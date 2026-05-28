import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/entities/rashi_entity.dart';
import '../../../../core/usecases/rashifal_usecases.dart';

abstract class PanchangEvent extends Equatable {
  const PanchangEvent();
  @override List<Object?> get props => [];
}

class PanchangLoadEvent extends PanchangEvent {
  const PanchangLoadEvent();
}

abstract class PanchangState extends Equatable {
  const PanchangState();
  @override List<Object?> get props => [];
}

class PanchangInitial extends PanchangState {
  const PanchangInitial();
}

class PanchangLoading extends PanchangState {
  const PanchangLoading();
}

class PanchangLoaded extends PanchangState {
  final PanchangEntity panchang;
  const PanchangLoaded(this.panchang);
  @override List<Object?> get props => [panchang];
}

class PanchangError extends PanchangState {
  final String message;
  const PanchangError(this.message);
  @override List<Object?> get props => [message];
}

class PanchangBloc extends Bloc<PanchangEvent, PanchangState> {
  final GetTodayPanchangUseCase getTodayPanchangUseCase;

  PanchangBloc({required this.getTodayPanchangUseCase})
      : super(const PanchangInitial()) {
    on<PanchangLoadEvent>(_onLoad);
  }

  Future<void> _onLoad(
    PanchangLoadEvent event,
    Emitter<PanchangState> emit,
  ) async {
    emit(const PanchangLoading());
    try {
      final result = await getTodayPanchangUseCase();
      result.fold(
        (failure) => emit(PanchangError(failure.toString())),
        (panchang) => emit(PanchangLoaded(panchang)),
      );
    } catch (e) {
      emit(PanchangError('$e'));
    }
  }
}

