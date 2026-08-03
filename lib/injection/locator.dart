import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import '../core/services/local_storage_service.dart';
import '../domain/repository/home_repository.dart';
import '../data/repository/home_repository_impl.dart';
import '../domain/usecase/get_home_users.dart';

final GetIt locator = GetIt.instance;

void setupLocator() {
  // External
  locator.registerLazySingleton<Dio>(() => Dio());
  locator.registerLazySingleton<LocalStorageService>(() => LocalStorageService());

  // Repositories
  locator.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(dio: locator<Dio>()),
  );

  // Usecases
  locator.registerLazySingleton<GetHomeUsers>(
    () => GetHomeUsers(repository: locator<HomeRepository>()),
  );
}
