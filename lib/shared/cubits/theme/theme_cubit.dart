import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wander_stay/shared/cubits/theme/theme_state.dart';

import '../../../core/services/storage_service.dart';

class ThemeCubit extends Cubit<ThemeState> {
  final LocalStorageService _storageService;

  // Receives initial mode directly to prevent async flashes before runApp
  ThemeCubit({
    required LocalStorageService storageService,
    required ThemeMode initialMode,
  }) : _storageService = storageService,
       super(ThemeState(initialMode));

  Future<void> toggleTheme() async {
    final newMode = state.themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    await _storageService.setThemeMode(newMode); // Persist first
    emit(ThemeState(newMode)); // Update UI
  }
}
