import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/storage/offline_sync_service.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/theme/theme_bloc/theme_bloc.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../../points/presentation/bloc/points_bloc.dart';
import '../../../points/presentation/bloc/points_event.dart';
import '../../../points/presentation/bloc/points_state.dart';
import '../../../points/presentation/pages/points_screen.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatelessWidget {
  final int assignedAreas;
  final int completedAreas;
  final double totalCollected;

  const ProfilePage({
    super.key,
    required this.assignedAreas,
    required this.completedAreas,
    required this.totalCollected,
  });

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil =
        context.watch<LanguageBloc>().state.language == AppLanguage.tamil;
    final isDark = context.watch<ThemeBloc>().state.isDark;

    final authState = context.watch<AuthBloc>().state;
    final UserEntity? currentUser = authState is Authenticated
        ? authState.user
        : null;
    // final pointsState = context.watch<PointsBloc>().state;
    // if (currentUser?.isMotivator == true &&
    //     pointsState.todayStatus == null &&
    //     !pointsState.isLoading) {
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     if (context.mounted) {
    //       context.read<PointsBloc>().add(const LoadPointsOverviewRequested());
    //     }
    //   });
    // }

    final officerName = currentUser?.fullName.isNotEmpty == true
        ? currentUser!.fullName
        : (currentUser?.username ?? 'Officer');
    final officerRole = currentUser?.role.isNotEmpty == true
        ? currentUser!.role
        : 'Officer';
    final districtCode = currentUser?.districtCode ?? '';
    final blockCode = currentUser?.blockCode ?? '';
    final jurisdictionText = [
      if (districtCode.isNotEmpty) 'District: $districtCode',
      if (blockCode.isNotEmpty) 'Block: $blockCode',
    ].join(' • ');

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            if (authState is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(authState.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
        ),
        BlocListener<ConfigBloc, ConfigState>(
          listener: (context, configState) {
            if (configState is ConfigLoaded &&
                configState.feedbackMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(configState.feedbackMessage!),
                  backgroundColor: AppColors.completed,
                  duration: const Duration(seconds: 3),
                ),
              );
            } else if (configState is ConfigError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Config error: ${configState.message}'),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // Officer Profile Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark
                    ? AppColors.darkCardBorder
                    : const Color(0xFFE5E7EB),
              ),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor:
                          (isDark ? AppColors.primaryLight : AppColors.primary)
                              .withValues(alpha: 0.15),
                      child: Text(
                        officerName.isNotEmpty
                            ? officerName[0].toUpperCase()
                            : 'O',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            officerName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1F2937),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  (isDark
                                          ? AppColors.primaryLight
                                          : AppColors.primary)
                                      .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              officerRole.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.primaryLight
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                          if (currentUser?.phone.isNotEmpty == true) ...[
                            const SizedBox(height: 4),
                            Text(
                              currentUser!.phone,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.white70
                                    : Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          if (jurisdictionText.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              jurisdictionText,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.white60
                                    : Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: isTamil ? 'சுயவிவரத்தைத் திருத்து' : 'Edit Profile',
                      icon: Icon(
                        Icons.edit_outlined,
                        color: isDark ? AppColors.primaryLight : AppColors.primary,
                      ),
                      onPressed: currentUser == null
                          ? null
                          : () => EditProfilePage.show(context, currentUser),
                    ),
                  ],
                ),
                // if (currentUser?.isMotivator == true) ...[
                //   const SizedBox(height: 16),
                //   const Divider(height: 1),
                //   const SizedBox(height: 16),
                //   Builder(builder: (context) {
                //     final todayPts =
                //         pointsState.todayStatus?.pointsEarnedToday ?? 0;
                //     final monthlyPts =
                //         pointsState.todayStatus?.monthlyBonusPoints ??
                //             currentUser!.monthlyBonusPoints;
                //     final totalPts =
                //         pointsState.todayStatus?.totalBonusPoints ??
                //             currentUser!.totalBonusPoints;
                //     return Column(
                //       children: [
                //         Row(
                //           mainAxisAlignment: MainAxisAlignment.spaceAround,
                //           children: [
                //             _buildStatItem(
                //               context,
                //               isTamil ? 'இன்றைய புள்ளிகள்' : 'Today Points',
                //               '$todayPts',
                //             ),
                //             Container(
                //               height: 30,
                //               width: 1,
                //               color: isDark
                //                   ? AppColors.darkCardBorder
                //                   : Colors.grey[200],
                //             ),
                //             _buildStatItem(
                //               context,
                //               isTamil ? 'மாதப் புள்ளிகள்' : 'Monthly Points',
                //               '$monthlyPts',
                //             ),
                //             Container(
                //               height: 30,
                //               width: 1,
                //               color: isDark
                //                   ? AppColors.darkCardBorder
                //                   : Colors.grey[200],
                //             ),
                //             _buildStatItem(
                //               context,
                //               isTamil ? 'மொத்த புள்ளிகள்' : 'Total Points',
                //               '$totalPts',
                //             ),
                //           ],
                //         ),
                //         const SizedBox(height: 14),
                //         SizedBox(
                //           width: double.infinity,
                //           child: ElevatedButton.icon(
                //             style: ElevatedButton.styleFrom(
                //               backgroundColor: const Color(0xFFD97706),
                //               foregroundColor: Colors.white,
                //               shape: RoundedRectangleBorder(
                //                 borderRadius: BorderRadius.circular(10),
                //               ),
                //             ),
                //             onPressed: () {
                //               Navigator.push(
                //                 context,
                //                 MaterialPageRoute(
                //                   builder: (_) => const PointsScreen(),
                //                 ),
                //               );
                //             },
                //             icon: const Icon(Icons.stars_rounded, size: 18),
                //             label: Text(
                //               isTamil
                //                   ? 'போனஸ் புள்ளிகள் & வரலாறு'
                //                   : 'Add & View Bonus Points',
                //               style: const TextStyle(fontWeight: FontWeight.bold),
                //             ),
                //           ),
                //         ),
                //       ],
                //     );
                //   }),
                // ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Master Data & Hive DB Sync Card (synced automatically on splash screen)
          // BlocBuilder<ConfigBloc, ConfigState>(
          //   builder: (context, configState) {
          //     ...
          //   },
          // ),
          // const SizedBox(height: 16),

          // Settings Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark
                    ? AppColors.darkCardBorder
                    : const Color(0xFFE5E7EB),
              ),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Column(
              children: [
                // Edit Profile Tile (Name & Phone Number)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.manage_accounts_outlined,
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                  title: Text(
                    isTamil ? 'சுயவிவரத்தைத் திருத்து' : 'Edit Profile',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isDark ? Colors.white : null,
                    ),
                  ),
                  subtitle: Text(
                    isTamil
                        ? 'பெயர் & தொலைபேசி எண்ணை மாற்றவும்'
                        : 'Update your name & phone number',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white60 : Colors.grey[600],
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: isDark ? Colors.white38 : Colors.grey[400],
                  ),
                  onTap: currentUser == null
                      ? null
                      : () => EditProfilePage.show(context, currentUser),
                ),
                const Divider(height: 1),
                // Language Switcher Tile
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.translate_rounded,
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                  title: Text(
                    strings.languageSetting,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isDark ? Colors.white : null,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.16)
                            : AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<AppLanguage>(
                        value: context.watch<LanguageBloc>().state.language,
                        isDense: true,
                        borderRadius: BorderRadius.circular(12),
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                        ),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                        dropdownColor:
                            isDark ? const Color(0xFF1E293B) : Colors.white,
                        items: const [
                          DropdownMenuItem(
                            value: AppLanguage.english,
                            child: Text('English'),
                          ),
                          DropdownMenuItem(
                            value: AppLanguage.tamil,
                            child: Text('தமிழ்'),
                          ),
                        ],
                        onChanged: (AppLanguage? newLang) {
                          if (newLang != null) {
                            context.read<LanguageBloc>().add(
                                  ChangeLanguageEvent(newLang),
                                );
                          }
                        },
                      ),
                    ),
                  ),
                ),
                // const Divider(height: 1),
                // Dark Theme Toggle Tile
                // ListTile(
                //   contentPadding: EdgeInsets.zero,
                //   leading: Icon(
                //     isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                //     color: isDark ? AppColors.primaryLight : AppColors.primary,
                //   ),
                //   title: Text(
                //     isTamil ? 'இரவு பயன்முறை' : 'Dark Mode',
                //     style: TextStyle(
                //       fontWeight: FontWeight.w600,
                //       fontSize: 14,
                //       color: isDark ? Colors.white : null,
                //     ),
                //   ),
                //   trailing: Switch(
                //     value: isDark,
                //     activeColor: AppColors.primaryLight,
                //     onChanged: (_) {
                //       context.read<ThemeBloc>().add(ToggleThemeEvent());
                //     },
                //   ),
                // ),
                // const Divider(height: 1),
                // Color Scheme Selector (Sky Blue primary only)
                // Padding(
                //   ...
                // ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Logout Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => _confirmLogout(context, strings),
              icon: const Icon(Icons.logout_rounded),
              label: Text(
                strings.logout,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // App Version Footer
          Center(
            child: Column(
              children: [
                Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white38 : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppConstants.developerCredit,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Colors.white24 : AppColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.primary,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? Colors.white60 : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildMasterMiniStat(
    BuildContext context,
    String label,
    String count,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.primaryLight : AppColors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? Colors.white60 : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  void _confirmLogout(BuildContext context, AppStrings strings) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.logout),
        content: Text(strings.confirmLogout),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(AuthLogoutRequested());
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            child: Text(strings.logout),
          ),
        ],
      ),
    );
  }
}
