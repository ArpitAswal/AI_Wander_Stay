import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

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