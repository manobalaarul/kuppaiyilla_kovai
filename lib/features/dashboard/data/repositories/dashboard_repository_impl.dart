import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../domain/entities/area_progress_entity.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';
import '../models/dashboard_summary_model.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource dataSource;

  DashboardRepositoryImpl({required this.dataSource});

  @override
  Future<Result<DashboardSummaryModel>> getDashboardSummary() async {
    try {
      final summary = await dataSource.getDashboardSummary();
      return Success(summary);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<AreaProgressEntity>>> getAreasProgress() async {
    try {
      final list = await dataSource.getAreasProgress();
      return Success(List<AreaProgressEntity>.from(list));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<AreaProgressEntity>> recordCollection({
    required String areaName,
    required double additionalKg,
    String? proofPhotoPath,
  }) async {
    try {
      final updated = await dataSource.recordCollection(
        areaName: areaName,
        additionalKg: additionalKg,
        proofPhotoPath: proofPhotoPath,
      );
      return Success(updated);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
