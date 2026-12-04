import '../../../../core/network/result.dart';
import '../entities/pit_entity.dart';
import '../repositories/pit_master_repository.dart';

class GetPitsUseCase {
  final PitMasterRepository repository;

  GetPitsUseCase(this.repository);

  Future<Result<List<PitEntity>>> call({
    int? mccUnitId,
    int? vermicompostUnitId,
    bool isVermicompost = false,
    int page = 1,
  }) {
    return repository.getPits(
      mccUnitId: mccUnitId,
      vermicompostUnitId: vermicompostUnitId,
      isVermicompost: isVermicompost,
      page: page,
    );
  }
}

class GetPitDetailUseCase {
  final PitMasterRepository repository;

  GetPitDetailUseCase(this.repository);

  Future<Result<PitEntity>> call(
    int pitId, {
    bool isVermicompost = false,
  }) {
    return repository.getPitDetail(
      pitId,
      isVermicompost: isVermicompost,
    );
  }
}
