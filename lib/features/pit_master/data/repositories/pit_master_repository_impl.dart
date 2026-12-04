import '../../../../core/network/result.dart';
import '../../domain/entities/pit_entity.dart';
import '../../domain/repositories/pit_master_repository.dart';
import '../datasources/pit_master_datasource.dart';

class PitMasterRepositoryImpl implements PitMasterRepository {
  final PitMasterDataSource dataSource;

  PitMasterRepositoryImpl({required this.dataSource});

  @override
  Future<Result<List<PitEntity>>> getPits({
    int? mccUnitId,
    int? vermicompostUnitId,
    bool isVermicompost = false,
    int page = 1,
  }) {
    return dataSource.getPits(
      mccUnitId: mccUnitId,
      vermicompostUnitId: vermicompostUnitId,
      isVermicompost: isVermicompost,
      page: page,
    );
  }

  @override
  Future<Result<PitEntity>> getPitDetail(
    int pitId, {
    bool isVermicompost = false,
  }) {
    return dataSource.getPitDetail(
      pitId,
      isVermicompost: isVermicompost,
    );
  }
}
