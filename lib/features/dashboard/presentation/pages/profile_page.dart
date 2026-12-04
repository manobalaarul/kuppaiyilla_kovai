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
    final pointsState = context.watch<PointsBloc>().state;
    if (currentUser?.isMotivator == true &&
        pointsState.todayStatus == null &&
        !pointsState.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.read<PointsBloc>().add(const LoadPointsOverviewRequested());
        }
      });
    }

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

    return BlocListener<ConfigBloc, ConfigState>(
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
                  ],
                ),
                if (currentUser?.isMotivator == true) ...[
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Builder(builder: (context) {
                    final todayPts =
                        pointsState.todayStatus?.pointsEarnedToday ?? 0;
                    final monthlyPts =
                        pointsState.todayStatus?.monthlyBonusPoints ??
                            currentUser!.monthlyBonusPoints;
                    final totalPts =
                        pointsState.todayStatus?.totalBonusPoints ??
                            currentUser!.totalBonusPoints;
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(
                              context,
                              isTamil ? 'இன்றைய புள்ளிகள்' : 'Today Points',
                              '$todayPts',
                            ),
                            Container(
                              height: 30,
                              width: 1,
                              color: isDark
                                  ? AppColors.darkCardBorder
                                  : Colors.grey[200],
                            ),
                            _buildStatItem(
                              context,
                              isTamil ? 'மாதப் புள்ளிகள்' : 'Monthly Points',
                              '$monthlyPts',
                            ),
                            Container(
                              height: 30,
                              width: 1,
                              color: isDark
                                  ? AppColors.darkCardBorder
                                  : Colors.grey[200],
                            ),
                            _buildStatItem(
                              context,
                              isTamil ? 'மொத்த புள்ளிகள்' : 'Total Points',
                              '$totalPts',
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD97706),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PointsScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.stars_rounded, size: 18),
                            label: Text(
                              isTamil
                                  ? 'போனஸ் புள்ளிகள் & வரலாறு'
                                  : 'Add & View Bonus Points',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Master Data & Hive DB Sync Card
          BlocBuilder<ConfigBloc, ConfigState>(
            builder: (context, configState) {
              final isRefetching =
                  configState is ConfigLoaded && configState.isRefetching;
              final isInitialLoading = configState is ConfigLoading;

              int districtCount = 0;
              int blockCount = 0;
              int panchayatCount = 0;
              DateTime? lastSynced;

              if (configState is ConfigLoaded) {
                districtCount = configState.config.districts.length;
                blockCount = configState.config.blocks.length;
                panchayatCount = configState.config.panchayats.length;
                lastSynced = configState.lastSynced;
              }

              final syncTimeString = lastSynced != null
                  ? '${lastSynced.hour.toString().padLeft(2, '0')}:${lastSynced.minute.toString().padLeft(2, '0')} (${lastSynced.day}/${lastSynced.month}/${lastSynced.year})'
                  : 'Cached in Hive DB';

              return Container(
                padding: const EdgeInsets.all(16),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color:
                                (isDark
                                        ? AppColors.primaryLight
                                        : AppColors.primary)
                                    .withValues(alpha: isDark ? 0.2 : 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.storage_rounded,
                            color: isDark
                                ? AppColors.primaryLight
                                : AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.configMasterData,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isDark ? Colors.white : null,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${strings.lastSynced}: $syncTimeString',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.innerBoxBg(context),
                        borderRadius: BorderRadius.circular(10),
                        border: isDark
                            ? Border.all(color: AppColors.darkCardBorder)
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMasterMiniStat(
                            context,
                            'Districts',
                            '$districtCount',
                          ),
                          Container(
                            height: 20,
                            width: 1,
                            color: isDark
                                ? AppColors.darkCardBorder
                                : Colors.grey[300],
                          ),
                          _buildMasterMiniStat(
                            context,
                            'Blocks',
                            '$blockCount',
                          ),
                          Container(
                            height: 20,
                            width: 1,
                            color: isDark
                                ? AppColors.darkCardBorder
                                : Colors.grey[300],
                          ),
                          _buildMasterMiniStat(
                            context,
                            'Panchayats',
                            '$panchayatCount',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: ElevatedButton.icon(
                        onPressed: isRefetching || isInitialLoading
                            ? null
                            : () {
                                context.read<ConfigBloc>().add(
                                  RefetchConfigRequested(),
                                );
                              },
                        icon: (isRefetching || isInitialLoading)
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.sync_rounded, size: 18),
                        label: Text(
                          isRefetching
                              ? 'Updating Hive DB...'
                              : strings.syncConfig,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),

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
                  trailing: SegmentedButton<AppLanguage>(
                    segments: const [
                      ButtonSegment(
                        value: AppLanguage.english,
                        label: Text('EN'),
                      ),
                      ButtonSegment(
                        value: AppLanguage.tamil,
                        label: Text('தமிழ்'),
                      ),
                    ],
                    selected: {context.watch<LanguageBloc>().state.language},
                    onSelectionChanged: (Set<AppLanguage> newSelection) {
                      context.read<LanguageBloc>().add(
                        ChangeLanguageEvent(newSelection.first),
                      );
                    },
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),
                const Divider(height: 1),
                // Dark Theme Toggle Tile
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                  title: Text(
                    isTamil ? 'இரவு பயன்முறை' : 'Dark Mode',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isDark ? Colors.white : null,
                    ),
                  ),
                  trailing: Switch(
                    value: isDark,
                    activeColor: AppColors.primaryLight,
                    onChanged: (_) {
                      context.read<ThemeBloc>().add(ToggleThemeEvent());
                    },
                  ),
                ),
                const Divider(height: 1),
                // Color Scheme Selector
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.palette_rounded,
                            color: isDark
                                ? AppColors.primaryLight
                                : AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            strings.colorSchemeSetting,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: isDark ? Colors.white : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: AppColorSchemeData.allSchemes.map((scheme) {
                            final isSelected =
                                context.watch<ThemeBloc>().state.colorScheme ==
                                scheme.themeColor;
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: InkWell(
                                onTap: () {
                                  context.read<ThemeBloc>().add(
                                    ChangeColorSchemeEvent(scheme.themeColor),
                                  );
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 82,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? (isDark
                                              ? Colors.white12
                                              : scheme.secondaryBackground)
                                        : (isDark
                                              ? const Color(0xFF151C18)
                                              : const Color(0xFFF9FAFB)),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? scheme.primary
                                          : (isDark
                                                ? AppColors.darkCardBorder
                                                : const Color(0xFFE5E7EB)),
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Color preview palette
                                      Container(
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: scheme.secondaryBackground,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: isDark
                                                ? Colors.white24
                                                : Colors.black12,
                                          ),
                                        ),
                                        child: Stack(
                                          children: [
                                            Positioned(
                                              left: 6,
                                              top: 6,
                                              child: Container(
                                                width: 14,
                                                height: 14,
                                                decoration: BoxDecoration(
                                                  color: scheme.primary,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              right: 6,
                                              bottom: 6,
                                              child: Container(
                                                width: 14,
                                                height: 14,
                                                decoration: BoxDecoration(
                                                  color: scheme.accent,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                            if (isSelected)
                                              Center(
                                                child: Container(
                                                  width: 20,
                                                  height: 20,
                                                  decoration:
                                                      const BoxDecoration(
                                                        color: Colors.white,
                                                        shape: BoxShape.circle,
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color:
                                                                Colors.black26,
                                                            blurRadius: 4,
                                                          ),
                                                        ],
                                                      ),
                                                  child: Icon(
                                                    Icons.check_rounded,
                                                    size: 14,
                                                    color: scheme.primary,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        strings.getThemeName(scheme.themeColor),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: isSelected
                                              ? (isDark
                                                    ? Colors.white
                                                    : scheme.primary)
                                              : (isDark
                                                    ? Colors.white70
                                                    : AppColors.textSecondary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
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
