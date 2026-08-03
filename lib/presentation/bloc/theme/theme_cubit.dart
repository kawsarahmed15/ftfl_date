import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/constants/app_colors.dart';

class ThemeCubit extends Cubit<bool> {
  final LocalStorageService _storageService;

  ThemeCubit({required LocalStorageService storageService})
      : _storageService = storageService,
        super(storageService.isDarkMode()) {
    // Sync initial state to AppColors
    AppColors.isDarkMode = state;
  }

  void toggleTheme(bool isDark) async {
    await _storageService.setDarkMode(isDark);
    AppColors.isDarkMode = isDark;
    emit(isDark);
  }
}
