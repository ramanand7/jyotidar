import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/entities/rashi_entity.dart';
import '../../../../core/usecases/rashifal_usecases.dart';
import '../../../../core/data/mock_data_repository.dart';

abstract class RashifalEvent extends Equatable {
  const RashifalEvent();
  @override List<Object?> get props => [];
}
class RashifalLoadAllEvent    extends RashifalEvent { const RashifalLoadAllEvent(); }
class RashifalLoadDetailEvent extends RashifalEvent {
  final String rashiId;
  const RashifalLoadDetailEvent(this.rashiId);
  @override List<Object?> get props => [rashiId];
}

abstract class RashifalState extends Equatable {
  const RashifalState();
  @override List<Object?> get props => [];
}
class RashifalInitial extends RashifalState { const RashifalInitial(); }
class RashifalLoading extends RashifalState { const RashifalLoading(); }
class RashifalAllLoaded extends RashifalState {
  final Map<String, RashifalEntity> rashifals;
  final List<RashiEntity> rashiList;
  const RashifalAllLoaded({required this.rashifals, required this.rashiList});
  @override List<Object?> get props => [rashifals];
}
class RashifalDetailLoaded extends RashifalState {
  final RashifalEntity rashifal;
  final RashiEntity rashi;
  const RashifalDetailLoaded({required this.rashifal, required this.rashi});
  @override List<Object?> get props => [rashifal];
}
class RashifalError extends RashifalState {
  final String message;
  const RashifalError(this.message);
  @override List<Object?> get props => [message];
}

class RashifalBloc extends Bloc<RashifalEvent, RashifalState> {
  final GetTodayRashifalUseCase getTodayRashifalUseCase;
  final GetRashifalDetailUseCase getRashifalDetailUseCase;

  RashifalBloc({
    required this.getTodayRashifalUseCase,
    required this.getRashifalDetailUseCase,
  }) : super(const RashifalInitial()) {
    on<RashifalLoadAllEvent>(_onAll);
    on<RashifalLoadDetailEvent>(_onDetail);
  }

  Future<void> _onAll(RashifalLoadAllEvent e, Emitter<RashifalState> emit) async {
    emit(const RashifalLoading());
    try {
      final result = await getTodayRashifalUseCase();
      result.fold(
        (failure) => emit(RashifalError(failure.toString())),
        (rashifals) => emit(
          RashifalAllLoaded(rashifals: rashifals, rashiList: MockDataRepository.allRashis),
        ),
      );
    } catch (e) {
      emit(RashifalError('$e'));
    }
  }

  Future<void> _onDetail(RashifalLoadDetailEvent e, Emitter<RashifalState> emit) async {
    emit(const RashifalLoading());
    try {
      final result = await getRashifalDetailUseCase(e.rashiId);
      result.fold(
        (failure) => emit(RashifalError(failure.toString())),
        (rashifal) {
          final rashi = MockDataRepository.allRashis.firstWhere((r) => r.id == e.rashiId);
          emit(RashifalDetailLoaded(rashifal: rashifal, rashi: rashi));
        },
      );
    } catch (e) {
      emit(RashifalError('$e'));
    }
  }
}
