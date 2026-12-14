import '../../../../core/network/result.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Result<UserEntity>> login({
    required String username,
    required String password,
  });
  Future<Result<void>> logout();
  Future<Result<UserEntity?>> getCurrentUser();
  Future<Result<UserEntity>> updateProfile({
    required String fullName,
    required String phone,
  });
}
