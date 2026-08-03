import '../entity/user_entity.dart';

abstract class HomeRepository {
  Future<List<UserEntity>> getHomeUsers({int count = 20});
}
