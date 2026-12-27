import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/shared_widgets/app_text_field.dart';
import 'package:wanderstay/core/utils/app_validators.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';
import 'package:wanderstay/features/checkin_profile/presentation/viewmodels/checkin_profile_cubit.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_cubit.dart';

/// Add/Edit form for storing a Booking Profile (`fullName`, read-only Auth
/// `email`, `+91` 10-digit `phone`, 4-digit OTP `verificationPin`, visitor
/// status, and conditional uppercase `govtIdNumber`).
///
/// Opens as an adaptive Material 3 modal bottom sheet via [showModal] (center-bottom
/// with `maxWidth: 560` on tablets, full-width on mobile, sized to its children,
/// scrollable on short screens, and inset-padded above the soft keyboard).
class CheckinProfileFormScreen extends StatelessWidget {
  /// Creates a [CheckinProfileFormScreen] (full-route wrapper for deep links
  /// and standalone widget tests).
  const CheckinProfileFormScreen({
    this.editingProfile,
    super.key,
  });

  /// Profile being edited from `CheckinProfilesScreen`, or `null` when adding.
  final CheckinProfile? editingProfile;

  /// Opens the Booking Profile form as a Material 3 modal bottom sheet.
  static Future<CheckinProfile?> showModal(
    BuildContext context, {
    CheckinProfile? editingProfile,
    CheckinProfileCubit? checkinProfileCubit,
  }) {
    final SessionCubit? sessionCubit = _tryRead<SessionCubit>(context);
    final CheckinProfileCubit? effectiveCheckinCubit =
        checkinProfileCubit ?? _tryRead<CheckinProfileCubit>(context);
    final UserProfileCubit? userProfileCubit =
        _tryRead<UserProfileCubit>(context);

    return showModalBottomSheet<CheckinProfile?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.colorScheme.surface,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.bottomSheetRadius),
        ),
      ),
      routeSettings:
          const RouteSettings(name: AppRouteNames.checkinProfileForm),
      builder: (BuildContext sheetContext) {
        final Widget content = _CheckinProfileFormView(
          editingProfile: editingProfile,
          isModalSheet: true,
        );

        final List<BlocProvider<dynamic>> providers = <BlocProvider<dynamic>>[
          if (sessionCubit != null)
            BlocProvider<SessionCubit>.value(value: sessionCubit),
          if (effectiveCheckinCubit != null)
            BlocProvider<CheckinProfileCubit>.value(
              value: effectiveCheckinCubit,
            ),
          if (userProfileCubit != null)
            BlocProvider<UserProfileCubit>.value(value: userProfileCubit),
        ];

        if (providers.isEmpty) return content;
        return MultiBlocProvider(providers: providers, child: content);
      },
    );
  }

  static T? _tryRead<T extends StateStreamableSource<Object?>>(
    BuildContext context,
  ) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _CheckinProfileFormView(
      editingProfile: editingProfile,
      isModalSheet: false,
    );
  }
}

class _CheckinProfileFormView extends StatefulWidget {
  const _CheckinProfileFormView({
    required this.isModalSheet,
    this.editingProfile,
  });

  final CheckinProfile? editingProfile;
  final bool isModalSheet;

  @override
  State<_CheckinProfileFormView> createState() =>
      _CheckinProfileFormViewState();
}

class _CheckinProfileFormViewState extends State<_CheckinProfileFormView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState<String>> _pinFieldKey =
      GlobalKey<FormFieldState<String>>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _govtIdController = TextEditingController();

  String _pinValue = '';
  bool _isForeignVisitor = false;
  bool _isSubmitting = false;

  bool get _isEditing => widget.editingProfile != null;

  @override
  void initState() {
    super.initState();
    final CheckinProfile? editing = widget.editingProfile;
    final AuthUser? authUser =
        CheckinProfileFormScreen._tryRead<SessionCubit>(context)?.state.user;
    final UserProfile? userProfile =
        CheckinProfileFormScreen._tryRead<UserProfileCubit>(context)
            ?.state
            .profile;

    if (editing != null) {
      _fullNameController.text = editing.fullName;
      _emailController.text = editing.email;
      _phoneController.text = _stripIndiaPrefix(editing.phone);
      _isForeignVisitor = editing.isForeignVisitor;
      unawaited(_prefillLocalSecrets(editing.id));
    } else {
      final String defaultName =
          userProfile?.displayName.trim().isNotEmpty == true
              ? userProfile!.displayName.trim()
              : (authUser?.displayName.trim() ?? '');
      final String defaultEmail = (userProfile?.email.trim().isNotEmpty == true)
          ? userProfile!.email.trim()
          : (authUser?.email.trim() ?? '');
      _fullNameController.text = defaultName;
      _emailController.text = defaultEmail;
    }
  }

  static String _stripIndiaPrefix(String rawPhone) {
    final String digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10 && digits.startsWith('91')) {
      return digits.substring(digits.length - 10);
    }
    return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
  }

  Future<void> _prefillLocalSecrets(String profileId) async {
    final CheckinProfileCubit? cubit =
        CheckinProfileFormScreen._tryRead<CheckinProfileCubit>(context);
    if (cubit == null) return;
    final ({String? checkinPin, String? govtIdNumber}) secrets =
        await cubit.readLocalSecrets(profileId);
    if (!mounted) return;
    if (_govtIdController.text.isEmpty &&
        !_isForeignVisitor &&
        secrets.govtIdNumber != null &&
        secrets.govtIdNumber!.isNotEmpty) {
      _govtIdController.text = secrets.govtIdNumber!.toUpperCase();
    }
    if (_pinValue.isEmpty &&
        secrets.checkinPin != null &&
        secrets.checkinPin!.isNotEmpty) {
      final String normalizedPin = secrets.checkinPin!.replaceAll(
        RegExp(r'\D'),
        '',
      );
      final String fourDigit = normalizedPin.length > 4
          ? normalizedPin.substring(0, 4)
          : normalizedPin;
      setState(() => _pinValue = fourDigit);
      _pinFieldKey.currentState?.didChange(fourDigit);
    }
  }

  void _dismiss([CheckinProfile? result]) {
    context.unfocusKeyboard();
    if (widget.isModalSheet) {
      Navigator.of(context).pop(result);
    } else if (context.appNavigator.canPop) {
      context.appNavigator.pop<CheckinProfile?>(result);
    } else {
      context.appNavigator.go(AppRouteNames.profile);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    context.unfocusKeyboard();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final AppLocalizations l10n = AppLocalization.of(context);
    final AuthUser? authUser =
        CheckinProfileFormScreen._tryRead<SessionCubit>(context)?.state.user;
    final String uid = widget.editingProfile?.uid ?? authUser?.uid.trim() ?? '';
    if (uid.isEmpty) {
      context.showError(l10n.checkinSaveFailedError);
      return;
    }

    final CheckinProfileCubit cubit = context.read<CheckinProfileCubit>();
    setState(() => _isSubmitting = true);
    LoadingOverlay.show(context, message: l10n.checkinSavingOverlay);

    try {
      final String normalizedDigits = _phoneController.text.trim();
      final CheckinProfile? saved = await cubit.saveProfile(
        CheckinProfileInput(
          existingProfile: widget.editingProfile,
          uid: uid,
          fullName: _fullNameController.text,
          email: _emailController.text,
          phone: '+91 $normalizedDigits',
          govtIdNumber: _isForeignVisitor ? '' : _govtIdController.text,
          checkinPin: _pinValue,
          isForeignVisitor: _isForeignVisitor,
        ),
      );

      if (!mounted) return;
      LoadingOverlay.hide();
      if (saved != null) {
        context.showSuccessToast(l10n.checkinSavedToast);
        _dismiss(saved);
      } else {
        context.showError(l10n.checkinSaveFailedError);
      }
    } finally {
      LoadingOverlay.hide();
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    LoadingOverlay.hide();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _govtIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final double horizontalPadding = context.isCompactLayout
        ? AppConstants.sectionSpacing
        : AppConstants.pagePadding;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    final Widget formContent = Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppTextField(
            controller: _fullNameController,
            labelText: l10n.fullNameLabel,
            hintText: l10n.fullNameHint,
            prefixIcon: const Icon(Icons.person_outline_rounded),
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            autofillHints: const <String>[AutofillHints.name],
            textInputAction: TextInputAction.next,
            validator: (String? v) => AppValidators.fullName(v, l10n),
          ),
          const SizedBox(height: AppConstants.sectionSpacing),
          AppTextField(
            controller: _emailController,
            labelText: l10n.emailLabel,
            hintText: l10n.emailHint,
            prefixIcon: const Icon(Icons.email_outlined),
            readOnly: true,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (String? v) => AppValidators.email(v, l10n),
          ),
          const SizedBox(height: AppConstants.sectionSpacing),
          AppTextField(
            controller: _phoneController,
            labelText: l10n.checkoutPhoneLabel,
            hintText: l10n.checkinPhoneHint,
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.phone_outlined, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    '+91',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            keyboardType: TextInputType.phone,
            autofillHints: const <String>[AutofillHints.telephoneNumber],
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            textInputAction: TextInputAction.next,
            validator: (String? v) =>
                AppValidators.indianPhone10Digits(v, l10n),
          ),
          const SizedBox(height: AppConstants.sectionSpacing),
          _OtpPinFormField(
            fieldKey: _pinFieldKey,
            label: l10n.checkinPinLabel,
            helperText: l10n.checkinPinHelper,
            initialValue: _pinValue,
            validator: (String? v) => AppValidators.checkinPin(v, l10n),
            onChanged: (String value) {
              _pinValue = value;
            },
          ),
          const SizedBox(height: AppConstants.sectionSpacing),
          CheckboxListTile(
            value: _isForeignVisitor,
            onChanged: (bool? checked) {
              context.unfocusKeyboard();
              setState(() {
                _isForeignVisitor = checked ?? false;
                if (_isForeignVisitor) {
                  _govtIdController.clear();
                }
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.checkinForeignVisitorCheckbox,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (_isForeignVisitor) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                l10n.checkinForeignVisitorDisclaimer,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          AppTextField(
            controller: _govtIdController,
            enabled: !_isForeignVisitor,
            labelText: l10n.checkinGovtIdLabel,
            hintText: l10n.checkinGovtIdHint,
            prefixIcon: Icon(
              Icons.credit_card_outlined,
              color: _isForeignVisitor
                  ? scheme.onSurfaceVariant.withValues(alpha: 0.45)
                  : null,
            ),
            fillColor: _isForeignVisitor ? scheme.surfaceContainerHigh : null,
            labelStyle: _isForeignVisitor
                ? textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
                  )
                : null,
            hintStyle: _isForeignVisitor
                ? textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.45),
                  )
                : null,
            decoration: InputDecoration(
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.inputRadius),
                borderSide: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                  width: AppConstants.defaultBorderWidth,
                ),
              ),
            ),
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: <TextInputFormatter>[_UpperCaseTextFormatter()],
            textInputAction: TextInputAction.done,
            validator: (String? v) =>
                _isForeignVisitor ? null : AppValidators.govtId(v, l10n),
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppConstants.pagePadding),
          context.themedElevatedButton(
            label: l10n.checkinSaveButton,
            minimumSize: const Size.fromHeight(AppConstants.minTapTargetSize),
            onPressed: _isSubmitting ? null : _submit,
          ),
        ],
      ),
    );

    if (widget.isModalSheet) {
      return GestureDetector(
        onTap: () => context.unfocusKeyboard(),
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboardInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  0,
                  horizontalPadding,
                  AppConstants.itemSpacing,
                ),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      tooltip: l10n.cancel,
                      onPressed: () => _dismiss(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _isEditing
                            ? l10n.checkinFormEditTitle
                            : l10n.checkinFormAddTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (context.isCompact
                                ? textTheme.titleLarge
                                : textTheme.headlineSmall)
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    AppConstants.itemSpacing,
                    horizontalPadding,
                    AppConstants.pagePadding +
                        (keyboardInset > 0 ? AppConstants.sectionSpacing : 0),
                  ),
                  child: formContent,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => context.unfocusKeyboard(),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.cancel,
            onPressed: () => _dismiss(),
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(
            _isEditing ? l10n.checkinFormEditTitle : l10n.checkinFormAddTitle,
            style: (context.isCompact
                    ? textTheme.headlineSmall
                    : textTheme.headlineMedium)
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.all(horizontalPadding),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: formContent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

class _OtpPinFormField extends FormField<String> {
  _OtpPinFormField({
    required GlobalKey<FormFieldState<String>> fieldKey,
    required String label,
    required String helperText,
    required super.initialValue,
    required super.validator,
    required ValueChanged<String> onChanged,
  }) : super(
          key: fieldKey,
          builder: (FormFieldState<String> state) {
            return _OtpPinBoxes(
              label: label,
              helperText: helperText,
              value: state.value ?? '',
              errorText: state.errorText,
              onChanged: (String next) {
                state.didChange(next);
                onChanged(next);
              },
            );
          },
        );
}

class _OtpPinBoxes extends StatefulWidget {
  const _OtpPinBoxes({
    required this.label,
    required this.helperText,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final String helperText;
  final String value;
  final String? errorText;
  final ValueChanged<String> onChanged;

  @override
  State<_OtpPinBoxes> createState() => _OtpPinBoxesState();
}

class _OtpPinBoxesState extends State<_OtpPinBoxes> {
  static const int _pinLength = 4;
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _controllers = List<TextEditingController>.generate(
      _pinLength,
      (_) => TextEditingController(),
    );
    _focusNodes = List<FocusNode>.generate(_pinLength, (_) => FocusNode());
    _applyValueToBoxes(widget.value);
  }

  @override
  void didUpdateWidget(covariant _OtpPinBoxes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value != _combinedPin) {
      _applyValueToBoxes(widget.value);
    }
  }

  String get _combinedPin =>
      _controllers.map((TextEditingController c) => c.text).join();

  void _applyValueToBoxes(String value) {
    _isSyncing = true;
    for (int i = 0; i < _pinLength; i++) {
      final String ch = i < value.length ? value[i] : '';
      if (_controllers[i].text != ch) {
        _controllers[i].text = ch;
      }
    }
    _isSyncing = false;
  }

  void _onBoxChanged(int index, String text) {
    if (_isSyncing) return;

    if (text.length > 1) {
      final String digits = text.replaceAll(RegExp(r'\D'), '');
      _applyValueToBoxes(
        digits.length > _pinLength ? digits.substring(0, _pinLength) : digits,
      );
      final int focusIndex =
          digits.length >= _pinLength ? _pinLength - 1 : digits.length;
      _focusNodes[focusIndex].requestFocus();
    } else if (text.isNotEmpty) {
      if (index < _pinLength - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    widget.onChanged(_combinedPin);
  }

  @override
  void dispose() {
    for (final TextEditingController controller in _controllers) {
      controller.dispose();
    }
    for (final FocusNode node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final bool hasError =
        widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          widget.label,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: hasError ? scheme.error : scheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List<Widget>.generate(_pinLength, (int index) {
            return Padding(
              padding: EdgeInsets.only(
                right: index < _pinLength - 1 ? 12 : 0,
              ),
              child: SizedBox(
                width: 52,
                child: TextField(
                  key: Key('checkin_pin_box_$index'),
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  obscureText: true,
                  obscuringCharacter: '*',
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  textInputAction: index < _pinLength - 1
                      ? TextInputAction.next
                      : TextInputAction.done,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(index == 0 ? 4 : 1),
                  ],
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    enabledBorder: hasError
                        ? OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.inputRadius,
                            ),
                            borderSide: BorderSide(
                              color: scheme.error,
                              width: AppConstants.defaultBorderWidth,
                            ),
                          )
                        : null,
                    focusedBorder: hasError
                        ? OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppConstants.inputRadius,
                            ),
                            borderSide: BorderSide(
                              color: scheme.error,
                              width: AppConstants.focusedBorderWidth,
                            ),
                          )
                        : null,
                  ),
                  onChanged: (String value) => _onBoxChanged(index, value),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Text(
          widget.helperText,
          style: textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            widget.errorText!,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
