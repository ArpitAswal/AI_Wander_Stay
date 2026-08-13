import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';

import 'app_locale.dart';

/// Abstract parent representing state configurations.
abstract class LocalizationState extends Equatable {
  final Locale currentLocale;
  const LocalizationState(this.currentLocale);

  @override
  List<Object?> get props => [currentLocale];
}

/// Initial/Updated active states emitted to trigger rebuilding actions.
class LocalizationUpdated extends LocalizationState {
  const LocalizationUpdated(super.locale);
}

/// Architecture controller wrapping the third-party FlutterLocalization singleton instance.
class LocalizationCubit extends Cubit<LocalizationState> {
  final FlutterLocalization _localization = FlutterLocalization.instance;

  LocalizationCubit() : super(LocalizationUpdated(const Locale('en'))) {
    _initLocalization();
  }

  /// Initial config setup routine running during early startup dependencies.
  void _initLocalization() {
    _localization.init(
      initLanguageCode: 'en',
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

  /// Public intent handler triggered when selecting setting modifier choices.
  void changeLanguage(String languageCode) {
    _localization.translate(languageCode);
  }

  /// Read-only delegation mappings tracking active state criteria configs.
  Iterable<Locale> get supportedLocales => _localization.supportedLocales;
  Iterable<LocalizationsDelegate<dynamic>> get delegates => _localization.localizationsDelegates;
}