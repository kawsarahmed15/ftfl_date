import '../entity/user_entity.dart';
import '../repository/home_repository.dart';

class GetHomeUsers {
  final HomeRepository repository;

  GetHomeUsers({required this.repository});

  Future<List<UserEntity>> call({int count = 20}) {
    return repository.getHomeUsers(count: count);
  }
}
