import 'package:dio/dio.dart';
import '../../domain/entity/user_entity.dart';
import '../../domain/repository/home_repository.dart';
import '../model/user_model.dart';

class HomeRepositoryImpl implements HomeRepository {
  final Dio dio;

  HomeRepositoryImpl({required this.dio});

  @override
  Future<List<UserEntity>> getHomeUsers({int count = 20}) async {
    try {
      final response = await dio.get('https://randomuser.me/api/?results=$count&nat=IN,US,GB');
      if (response.statusCode == 200) {
        final results = response.data['results'] as List;
        return results.asMap().entries.map((entry) {
          return UserModel.fromJson(entry.value as Map<String, dynamic>, entry.key);
        }).toList();
      } else {
        throw Exception('Server returned statusCode ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
