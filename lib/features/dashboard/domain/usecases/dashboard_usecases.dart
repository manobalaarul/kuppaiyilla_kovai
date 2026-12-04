import '../../../../core/network/result.dart';
import '../entities/area_progress_entity.dart';
import '../repositories/dashboard_repository.dart';

class GetAreasProgressUseCase {
  final DashboardRepository repository;
  GetAreasProgressUseCase(this.repository);

  Future<Result<List<AreaProgressEntity>>> call() {
    return repository.getAreasProgress();
  }
}

class RecordCollectionUseCase {
  final DashboardRepository repository;
  RecordCollectionUseCase(this.repository);

  Future<Result<AreaProgressEntity>> call({
    required String areaName,
    required double additionalKg,
    String? proofPhotoPath,
  }) {
    return repository.recordCollection(
      areaName: areaName,
      additionalKg: additionalKg,
      proofPhotoPath: proofPhotoPath,
    );
  }
}
