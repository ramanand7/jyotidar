import 'package:dartz/dartz.dart';
import '../entities/rashi_entity.dart';
import '../error/failures.dart';

// Re-export typed failures so existing imports of `rashifal_usecases.dart`
// keep working without changes.
export '../error/failures.dart';

// Repository interface
abstract class RashifalRepository {
  Future<Either<Failure, Map<String, RashifalEntity>>> getTodayRashifal();
  Future<Either<Failure, RashifalEntity>>              getRashifalById(String rashiId);
  Future<Either<Failure, PanchangEntity>>              getTodayPanchang();
  Future<Either<Failure, List<HinduHolidayEntity>>>    getHolidays();
  Future<Either<Failure, String>>                      getUserRashiId();
  Future<Either<Failure, void>>                        saveUserRashiId(String rashiId);
}

// Use Cases
class GetTodayRashifalUseCase {
  final RashifalRepository repository;
  GetTodayRashifalUseCase(this.repository);
  Future<Either<Failure, Map<String, RashifalEntity>>> call() => repository.getTodayRashifal();
}

class GetRashifalDetailUseCase {
  final RashifalRepository repository;
  GetRashifalDetailUseCase(this.repository);
  Future<Either<Failure, RashifalEntity>> call(String rashiId) => repository.getRashifalById(rashiId);
}

class GetTodayPanchangUseCase {
  final RashifalRepository repository;
  GetTodayPanchangUseCase(this.repository);
  Future<Either<Failure, PanchangEntity>> call() => repository.getTodayPanchang();
}

class GetHolidaysUseCase {
  final RashifalRepository repository;
  GetHolidaysUseCase(this.repository);
  Future<Either<Failure, List<HinduHolidayEntity>>> call() => repository.getHolidays();
}

class SaveUserRashiUseCase {
  final RashifalRepository repository;
  SaveUserRashiUseCase(this.repository);
  Future<Either<Failure, void>> call(String rashiId) => repository.saveUserRashiId(rashiId);
}

class GetUserRashiUseCase {
  final RashifalRepository repository;
  GetUserRashiUseCase(this.repository);
  Future<Either<Failure, String>> call() => repository.getUserRashiId();
}
