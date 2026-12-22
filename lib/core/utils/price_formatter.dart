import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:wanderstay/core/settings/app_settings_cubit.dart';

/// Shared locale- and settings-aware currency conversion and formatting helper.
abstract final class PriceFormatter {
  static const Map<String, double> _usdRates = <String, double>{
    'USD': 1.0,
    'INR': 84.0,
    'AED': 3.67,
    'EUR': 0.92,
  };

  static String? _readSettingsCurrency(BuildContext context) {
    try {
      return context.select<AppSettingsCubit, String?>(
        (AppSettingsCubit c) => c.state.currencyCode,
      );
    } catch (_) {
      return null;
    }
  }

  /// Resolves the active display currency code from [AppSettingsCubit] or the
  /// device/app locale (`INR` for Indian locales, otherwise `USD`).
  static String resolveCurrencyCode(BuildContext context) {
    final String? override = _readSettingsCurrency(context);
    if (override != null && override.isNotEmpty) {
      return override;
    }
    final Locale appLocale = Localizations.localeOf(context);
    final Locale platformLocale = View.of(context).platformDispatcher.locale;
    final bool isIndianLocale = appLocale.languageCode == 'hi' ||
        appLocale.countryCode?.toUpperCase() == 'IN' ||
        platformLocale.countryCode?.toUpperCase() == 'IN';
    return isIndianLocale ? 'INR' : 'USD';
  }

  static double _convertPrice(double amount, String fromCode, String toCode) {
    if (fromCode == toCode) return amount;
    final double? fromRate = _usdRates[fromCode];
    final double? toRate = _usdRates[toCode];
    if (fromRate == null || toRate == null) return amount;
    return (amount / fromRate) * toRate;
  }

  /// Formats any monetary [amount] from [sourceCurrency] using the active
  /// `AppSettingsCubit` currency override (or Indian `INR` fallback).
  static String formatPrice(
    BuildContext context, {
    required double amount,
    required String sourceCurrency,
  }) {
    final Locale appLocale = Localizations.localeOf(context);
    final String sourceCode = sourceCurrency.trim().isEmpty
        ? 'USD'
        : sourceCurrency.trim().toUpperCase();
    final String targetCode = resolveCurrencyCode(context);
    final double displayAmount = _convertPrice(amount, sourceCode, targetCode);
    final String formatLocale = targetCode == 'INR'
        ? '${appLocale.languageCode}_IN'
        : appLocale.languageCode;
    try {
      return NumberFormat.simpleCurrency(
        locale: formatLocale,
        name: targetCode,
        decimalDigits: 0,
      ).format(displayAmount.round());
    } catch (_) {
      return '$targetCode ${displayAmount.round()}';
    }
  }
}
