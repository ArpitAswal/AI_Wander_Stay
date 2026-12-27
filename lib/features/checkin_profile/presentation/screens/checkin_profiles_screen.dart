import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/shared_widgets/app_confirm_dialog.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';
import 'package:wanderstay/features/checkin_profile/presentation/screens/checkin_profile_form_screen.dart';
import 'package:wanderstay/features/checkin_profile/presentation/viewmodels/checkin_profile_cubit.dart';
import 'package:wanderstay/features/checkin_profile/presentation/viewmodels/checkin_profile_state.dart';
import 'package:wanderstay/features/checkin_profile/presentation/widgets/checkin_profile_card.dart';

/// Profile-linked management screen allowing signed-in users to add, edit, or
/// delete up to 2 Check-in & Official ID verification profiles.
///
/// Guests are prompted to sign in before storing or syncing check-in details.
class CheckinProfilesScreen extends StatefulWidget {
  /// Creates a [CheckinProfilesScreen].
  const CheckinProfilesScreen({super.key});

  @override
  State<CheckinProfilesScreen> createState() => _CheckinProfilesScreenState();
}

class _CheckinProfilesScreenState extends State<CheckinProfilesScreen> {
  static const double _maxContentWidth = 900.0;

  @override
  void dispose() {
    LoadingOverlay.hide();
    super.dispose();
  }

  T? _tryRead<T extends StateStreamableSource<Object?>>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _openForm(
    BuildContext context, {
    CheckinProfile? editingProfile,
  }) async {
    context.unfocusKeyboard();
    await CheckinProfileFormScreen.showModal(
      context,
      editingProfile: editingProfile,
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    CheckinProfileCubit cubit,
    CheckinProfile profile,
  ) async {
    final bool confirmed = await AppConfirmDialog.show(
      context,
      routeName: 'deleteCheckinProfileDialog',
      title: l10n.checkinDeleteDialogTitle,
      message: l10n.checkinDeleteDialogMessage(profile.fullName),
      confirmLabel: l10n.savedRemoveDialogConfirm,
      cancelLabel: l10n.cancel,
      confirmBackgroundColor: scheme.error,
      confirmForegroundColor: scheme.onError,
    );
    if (!confirmed || !context.mounted) return;

    LoadingOverlay.show(context, message: l10n.checkinSavingOverlay);
    try {
      final bool deleted = await cubit.deleteProfile(profile.id);
      if (!context.mounted) return;
      if (deleted) {
        context.showSuccessToast(l10n.checkinDeletedToast);
      } else {
        context.showError(l10n.checkinSaveFailedError);
      }
    } finally {
      LoadingOverlay.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final sessionState = context.watch<SessionCubit>().state;
    final CheckinProfileCubit? checkinCubit =
        _tryRead<CheckinProfileCubit>(context);
    final bool isGuest =
        sessionState.tier == AuthTier.guest || sessionState.user == null;
    final double horizontalPadding = context.isCompactLayout
        ? AppConstants.sectionSpacing
        : AppConstants.pagePadding;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.detailGoBack,
          onPressed: () {
            if (context.appNavigator.canPop) {
              context.appNavigator.pop();
            } else {
              context.appNavigator.go(AppRouteNames.profile);
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          l10n.checkinDetailsTitle,
          style: (context.isCompact
                  ? textTheme.headlineSmall
                  : textTheme.headlineMedium)
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: isGuest
                ? _buildGuestView(context, l10n, scheme, textTheme)
                : (checkinCubit == null
                    ? SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.all(horizontalPadding),
                        child:
                            _buildEmptyView(context, l10n, scheme, textTheme),
                      )
                    : BlocBuilder<CheckinProfileCubit, CheckinProfileState>(
                        bloc: checkinCubit,
                        builder: (
                          BuildContext context,
                          CheckinProfileState state,
                        ) {
                          if (state.isLoading && state.profiles.isEmpty) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          return SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            padding: EdgeInsets.all(horizontalPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                if (state.isOffline) ...<Widget>[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.secondaryContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Icon(
                                          Icons.cloud_off_outlined,
                                          size: 18,
                                          color: scheme.onSecondaryContainer,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            l10n.profileSyncOffline,
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              color:
                                                  scheme.onSecondaryContainer,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: AppConstants.sectionSpacing,
                                  ),
                                ],
                                if (state.profiles.isEmpty)
                                  _buildEmptyView(
                                      context, l10n, scheme, textTheme)
                                else ...<Widget>[
                                  _buildProfilesList(
                                    context,
                                    l10n,
                                    scheme,
                                    checkinCubit,
                                    state.profiles,
                                  ),
                                  const SizedBox(
                                    height: AppConstants.sectionSpacing,
                                  ),
                                  if (state.canAddMore)
                                    context.themedOutlinedButton(
                                      onPressed: () => _openForm(context),
                                      icon: Icon(
                                        Icons.add_rounded,
                                        size: 20,
                                        color: scheme.primary,
                                      ),
                                      label: l10n.checkinAddButton,
                                      minimumSize: const Size.fromHeight(
                                        AppConstants.minTapTargetSize,
                                      ),
                                      borderRadius: 28,
                                      side: BorderSide(
                                        color: scheme.primary
                                            .withValues(alpha: 0.45),
                                      ),
                                    )
                                  else
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Icon(
                                            Icons.info_outline_rounded,
                                            size: 18,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              l10n.checkinProfilesLimitNote(
                                                state.profiles.length,
                                              ),
                                              style:
                                                  textTheme.bodySmall?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          );
                        },
                      )),
          ),
        ),
      ),
    );
  }

  Widget _buildGuestView(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.pagePadding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(AppConstants.pagePadding),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppConstants.cardRadius),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.badge_outlined,
                    size: 28,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.checkinEmptyProfilesTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.checkinEmptyProfilesSubtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                context.themedElevatedButton(
                  label: l10n.cartGuestSignInCta,
                  onPressed: () {
                    context.appNavigator.push<void>(
                      AppRouteNames.auth,
                      queryParameters: const <String, dynamic>{
                        AppRoutes.fromQueryParam: AppRoutes.checkinProfiles,
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyView(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: CheckinEmptyGateCard(onAddTap: () => _openForm(context)),
    );
  }

  Widget _buildProfilesList(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    CheckinProfileCubit cubit,
    List<CheckinProfile> profiles,
  ) {
    if (context.isCompactLayout || profiles.length == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < profiles.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppConstants.sectionSpacing),
            CheckinProfileCard(
              profile: profiles[i],
              profileIndex: i + 1,
              onEditTap: () => _openForm(context, editingProfile: profiles[i]),
              onDeleteTap: () => _confirmDelete(
                context,
                l10n,
                scheme,
                cubit,
                profiles[i],
              ),
            ),
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < profiles.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppConstants.sectionSpacing),
          Expanded(
            child: CheckinProfileCard(
              profile: profiles[i],
              profileIndex: i + 1,
              onEditTap: () => _openForm(context, editingProfile: profiles[i]),
              onDeleteTap: () => _confirmDelete(
                context,
                l10n,
                scheme,
                cubit,
                profiles[i],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
