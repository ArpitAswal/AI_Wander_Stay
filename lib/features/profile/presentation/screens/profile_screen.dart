import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/extensions/app_strings.dart';
import '../../../../core/routing/app_routes/route_config.dart';
import '../../../../shared/cubits/localization/localization_cubit.dart';
import '../../../../shared/cubits/theme/theme_cubit.dart';
import '../../../auth/domain/repositories/auth_repository.dart';


/// Screen widget for the user's Profile configuration and settings view.
///
/// Under Clean Architecture, this screen manages the presentation of user settings,
/// dynamic theme switches, language toggles, and coordinates the sign-out flow.
/// It acts as the composition point for [ThemeCubit], [LocalizationCubit], and [AuthRepository].
class ProfileScreen extends StatelessWidget {
  /// Default constructor for Profile screen.
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Resolve current session information.
    final user = FirebaseAuth.instance.currentUser;
    final isDarkMode = context.watch<ThemeCubit>().state.themeMode == ThemeMode.dark;
    final currentLang = context.watch<LocalizationCubit>().state.currentLocale.languageCode;
    final strings = context.strings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.profile)),
      body: ListView(
        padding: const EdgeInsets.all(AppDimens.paddingMedium),
        children: [
          // User Avatar section
          CircleAvatar(
            radius: AppDimens.avatarRadius,
            backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
            child: user?.photoURL == null 
                ? Icon(Icons.person, size: AppDimens.iconSizeAvatar, color: Theme.of(context).colorScheme.outline) 
                : null,
          ),
          const SizedBox(height: AppDimens.spacingHeader),
          
          // User Name & Email display
          Text(
            user?.displayName ?? 'User',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: AppDimens.fontSizeHeader, 
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            user?.email ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const Divider(height: AppDimens.dividerHeight),

          // Theme Toggle - Drives ThemeCubit and local SharedPreferences persistence
          SwitchListTile(
            title: Text(strings.darkMode),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: isDarkMode,
            onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
          ),

          // Language Toggle - Drives LocalizationCubit and SharedPreferences persistence
          ListTile(
            title: Text(strings.language),
            leading: const Icon(Icons.language),
            trailing: ToggleButtons(
              isSelected: [currentLang == 'en', currentLang == 'hi'],
              onPressed: (index) {
                final newLang = index == 0 ? 'en' : 'hi';
                context.read<LocalizationCubit>().changeLanguage(newLang);
              },
              children: const [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingSmall), 
                  child: Text('EN'),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingSmall), 
                  child: Text('HI'),
                ),
              ],
            ),
          ),

          const Divider(height: AppDimens.dividerHeight),

          // Sign Out tile. Uses AuthRepository to terminate current session.
          ListTile(
            title: Text(
              strings.signOut, 
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
            onTap: () async {
              // TERMINATE SESSION: Terminate active token session.
              await context.read<AuthRepository>().signOut();
              
              // ROUTE SWITCH: Replaces entire navigation tree to prevent history backtracking.
              if (context.mounted) {
                context.go(signInRoute);
              }
            },
          ),
        ],
      ),
    );
  }
}