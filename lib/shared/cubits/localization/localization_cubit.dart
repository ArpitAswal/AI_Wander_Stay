import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';

import '../../../core/localization/app_locale.dart';
import '../../../core/services/storage_service.dart';
import 'localization_state.dart';

/// Architecture controller wrapping the third-party FlutterLocalization singleton instance.
class LocalizationCubit extends Cubit<LocalizationState> {
  final LocalStorageService _storageService;
  final FlutterLocalization _localization = FlutterLocalization.instance;

  /// Default constructor setup routine running during early startup dependencies.
  LocalizationCubit({
    required LocalStorageService storageService,
    required String initialLangCode,
  }) : _storageService = storageService,
       super(LocalizationUpdated(Locale(initialLangCode))) {
    _initLocalization(initialLangCode);
  }

  /// Initial config setup routine running during early startup dependencies.
  void _initLocalization(String initialLangCode) {
    _localization.init(
      initLanguageCode: initialLangCode,
      source: LocalizationSource.map,
      mapLocales: AppLocale.supportedLocales,
    );

    // Bind engine callback events to emit reactive state updates inside Bloc architecture
    // instead of local UI setState hooks.
    _localization.onTranslatedLanguage = (Locale? locale) {
      if (locale != null) {
        emit(LocalizationUpdated(locale));
      }
    };
  }

  Iterable<LocalizationsDelegate<dynamic>> get delegates =>
      _localization.localizationsDelegates;

  Future<void> changeLanguage(String langCode) async {
    await _storageService.setLanguageCode(langCode); // Write first
    _localization.translate(langCode); // Translate second
    emit(LocalizationUpdated(Locale(langCode)));
  }
}
