import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../entities/rashi_entity.dart';
import '../usecases/rashifal_usecases.dart';
import 'mock_data_repository.dart';

class MockRashifalRepositoryImpl implements RashifalRepository {
  static const _rashiKey = 'user_rashi_id';

  @override
  Future<Either<Failure, Map<String, RashifalEntity>>> getTodayRashifal() async {
    try {
      await Future.delayed(const Duration(milliseconds: 400));
      return Right(MockDataRepository.getTodayRashifal());
    } catch (e) { return Left(ServerFailure('$e')); }
  }

  @override
  Future<Either<Failure, RashifalEntity>> getRashifalById(String rashiId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));
      final entity = MockDataRepository.getTodayRashifal()[rashiId];
      if (entity == null) return const Left(ServerFailure('Rashi not found'));
      return Right(entity);
    } catch (e) { return Left(ServerFailure('$e')); }
  }

  @override
  Future<Either<Failure, PanchangEntity>> getTodayPanchang() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      return Right(MockDataRepository.getTodayPanchang());
    } catch (e) { return Left(ServerFailure('$e')); }
  }

  @override
  Future<Either<Failure, List<HinduHolidayEntity>>> getHolidays() async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));
      return Right(MockDataRepository.getUpcomingHolidays());
    } catch (e) { return Left(ServerFailure('$e')); }
  }

  @override
  Future<Either<Failure, String>> getUserRashiId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return Right(prefs.getString(_rashiKey) ?? 'singh');
    } catch (e) { return Left(CacheFailure('$e')); }
  }

  @override
  Future<Either<Failure, void>> saveUserRashiId(String rashiId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_rashiKey, rashiId);
      return const Right(null);
    } catch (e) { return Left(CacheFailure('$e')); }
  }
}
