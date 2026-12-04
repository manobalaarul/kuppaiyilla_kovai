import '../../../../core/network/result.dart';
import '../entities/pit_entity.dart';

abstract class PitMasterRepository {
  Future<Result<List<PitEntity>>> getPits({
    int? mccUnitId,
    int? vermicompostUnitId,
    bool isVermicompost = false,
    int page = 1,
  });

  Future<Result<PitEntity>> getPitDetail(
    int pitId, {
    bool isVermicompost = false,
  });
}
