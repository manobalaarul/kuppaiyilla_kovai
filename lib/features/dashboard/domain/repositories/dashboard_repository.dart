import '../../../../core/network/result.dart';
import '../../data/models/dashboard_summary_model.dart';
import '../entities/area_progress_entity.dart';

abstract class DashboardRepository {
  Future<Result<DashboardSummaryModel>> getDashboardSummary();
  Future<Result<List<AreaProgressEntity>>> getAreasProgress();
  Future<Result<AreaProgressEntity>> recordCollection({
    required String areaName,
    required double additionalKg,
    String? proofPhotoPath,
  });
}
