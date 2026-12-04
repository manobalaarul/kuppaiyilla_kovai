import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/services/app_module_service.dart';
import '../../../../core/storage/offline_sync_service.dart';
import '../../../../core/widgets/curved_header_clipper.dart';
import '../../../../core/widgets/government_card.dart';
import '../../../../core/widgets/tamil_nadu_gov_emblem.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../compost_operations/presentation/pages/add_compost_unit_inspection_screen.dart';
import '../../../compost_operations/presentation/pages/compost_operations_list_screen.dart';
import '../../../compost_operations/presentation/pages/compost_unit_inspections_list_screen.dart';
import '../../../csc/presentation/pages/add_csc_inspection_screen.dart';
import '../../../csc/presentation/pages/add_csc_sheet.dart';
import '../../../csc/presentation/pages/csc_inspections_list_screen.dart';
import '../../../csc/presentation/pages/csc_list_screen.dart';
import '../../../attendance/presentation/pages/attendance_screen.dart';
import '../../../dumpsites/presentation/pages/add_dumpsite_cleaning_sheet.dart';
import '../../../dumpsites/presentation/pages/add_dumpsite_inspection_sheet.dart';
import '../../../dumpsites/presentation/pages/dumpsite_cleanings_list_screen.dart';
import '../../../dumpsites/presentation/pages/dumpsite_inspections_list_screen.dart';
import '../../../door_to_door/presentation/pages/add_door_to_door_inspection_screen.dart';
import '../../../door_to_door/presentation/pages/add_door_to_door_sheet.dart';
import '../../../door_to_door/presentation/pages/door_to_door_inspections_list_screen.dart';
import '../../../door_to_door/presentation/pages/door_to_door_list_screen.dart';
import '../../../hotspot_cleaning/presentation/pages/add_hotspot_cleaning_sheet.dart';
import '../../../hotspot_cleaning/presentation/pages/add_hotspot_inspection_screen.dart';
import '../../../hotspot_cleaning/presentation/pages/hotspot_cleaning_list_screen.dart';
import '../../../hotspot_cleaning/presentation/pages/hotspot_inspections_list_screen.dart';
import '../../../mcc_operations/presentation/pages/add_mcc_operation_sheet.dart';
import '../../../mcc_operations/presentation/pages/add_mcc_inspection_screen.dart';
import '../../../mcc_operations/presentation/pages/mcc_inspections_list_screen.dart';
import '../../../mcc_operations/presentation/pages/mcc_operations_list_screen.dart';
import '../../../pit_master/presentation/pages/pit_master_list_screen.dart';
import '../../../pwmu_operations/presentation/pages/add_pwmu_operation_screen.dart';
import '../../../pwmu_operations/presentation/pages/add_pwmu_inspection_screen.dart';
import '../../../pwmu_operations/presentation/pages/pwmu_inspections_list_screen.dart';
import '../../../pwmu_operations/presentation/pages/pwmu_operations_list_screen.dart';
import '../../../segregation_shed/presentation/pages/add_segregation_shed_inspection_screen.dart';
import '../../../segregation_shed/presentation/pages/edit_segregation_shed_screen.dart';
import '../../../segregation_shed/presentation/pages/segregation_shed_inspections_list_screen.dart';
import '../../../segregation_shed/presentation/pages/segregation_shed_list_screen.dart';
import '../../../vermicompost_operations/presentation/pages/add_vermicompost_inspection_screen.dart';
import '../../../vermicompost_operations/presentation/pages/vermicompost_inspections_list_screen.dart';
import '../../../vermicompost_operations/presentation/pages/add_vermicompost_operation_sheet.dart';
import '../../../vermicompost_operations/presentation/pages/vermicompost_operations_list_screen.dart';
import '../bloc/dashboard_bloc.dart';
import '../widgets/government_navigation_drawer.dart';
import '../widgets/live_dashboard_cards.dart';
import 'new_record_selection_screen.dart';
import 'profile_page.dart';

/// Redesigned Government Inspection Dashboard inspired by the official
/// Tamil Nadu inspection application layout.
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _currentTab = 0;
  int _dashboardViewIndex = 0; // 0: Government Modules, 1: Live Analytics

  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(LoadDashboardRequested());
  }

  void _confirmLogout(BuildContext context, bool isTamil) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.power_settings_new, color: Colors.redAccent),
            const SizedBox(width: 8),
            Text(isTamil ? 'வெளியேறு' : 'Logout'),
          ],
        ),
        content: Text(
          isTamil
              ? 'போர்ட்டலில் இருந்து நிச்சயமாக வெளியேற விரும்புகிறீர்களா?'
              : 'Are you sure you want to log out from the inspection portal?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isTamil ? 'ரத்து' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(AuthLogoutRequested());
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            child: Text(isTamil ? 'வெளியேறு' : 'Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil =
        context.watch<LanguageBloc>().state.language == AppLanguage.tamil;

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            if (authState is Unauthenticated) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            }
          },
        ),
        BlocListener<DashboardBloc, DashboardState>(
          listener: (context, state) {
            if (state.successMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.successMessage!),
                  backgroundColor: AppColors.completed,
                  duration: const Duration(seconds: 2),
                ),
              );
            } else if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) async {
              if (didPop) return;
              final shouldExit = await showCupertinoDialog<bool>(
                context: context,
                builder: (ctx) => CupertinoAlertDialog(
                  title: Text(isTamil ? 'பயன்பாட்டிலிருந்து வெளியேறவா?' : 'Exit Application?'),
                  content: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      isTamil
                          ? 'நீங்கள் செயலியை விட்டு வெளியேற விரும்புகிறீர்களா?'
                          : 'Are you sure you want to close the application?',
                    ),
                  ),
                  actions: [
                    CupertinoDialogAction(
                      child: Text(isTamil ? 'ரத்து' : 'Cancel'),
                      onPressed: () => Navigator.of(ctx).pop(false),
                    ),
                    CupertinoDialogAction(
                      isDestructiveAction: true,
                      child: Text(isTamil ? 'வெளியேறு' : 'Exit'),
                      onPressed: () => Navigator.of(ctx).pop(true),
                    ),
                  ],
                ),
              );
              if (shouldExit == true) {
                await SystemNavigator.pop();
              }
            },
            child: Scaffold(
              drawer: GovernmentNavigationDrawer(
                onNavigateToProfile: () => setState(() => _currentTab = 3),
              ),
              appBar: _buildGovernmentAppBar(context, strings, isTamil, state),
              body: _buildTabBody(context, state, strings, isTamil),
              floatingActionButton: FloatingActionButton(
                tooltip: isTamil ? 'தரவு சேர்க்க' : 'Add / Record Data',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NewRecordSelectionScreen(),
                    ),
                  );
                },
                backgroundColor: AppColors.primary,
                elevation: 4,
                shape: const CircleBorder(),
                child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
              ),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerDocked,
              bottomNavigationBar: _buildBottomBar(context),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildGovernmentAppBar(
    BuildContext context,
    AppStrings strings,
    bool isTamil,
    DashboardState state,
  ) {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.primary,
      leading: Builder(
        builder: (ctx) => IconButton(
          tooltip: 'Menu',
          icon: const Icon(Icons.menu, color: Colors.white, size: 26),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(2),
            child: ClipOval(
              child: Image.asset(
                'assets/kuppaiilla_kovai.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const TamilNaduGovEmblem(size: 32),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _getPageTitle(strings),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  isTamil ? 'தமிழ்நாடு அரசு • RD & PR' : 'State : Tamil Nadu',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Language Quick Toggle
        IconButton(
          tooltip: 'Toggle Language',
          icon: const Icon(
            Icons.translate_rounded,
            color: Colors.white,
            size: 22,
          ),
          onPressed: () {
            context.read<LanguageBloc>().add(ToggleLanguageEvent());
          },
        ),
        // Logout Power Button (Matching Image 2)
        IconButton(
          tooltip: 'Logout',
          icon: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.2),
            ),
            child: const Icon(
              Icons.power_settings_new,
              color: Colors.white,
              size: 20,
            ),
          ),
          onPressed: () => _confirmLogout(context, isTamil),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  String _getPageTitle(AppStrings strings) {
    switch (_currentTab) {
      case 1:
        return strings.isTamil
            ? 'வீட்டுக்கு வீடு சேகரிப்பு'
            : 'Door to Door Collection';
      case 2:
        return strings.isTamil ? 'CSC ஆய்வுகள்' : 'CSC Inspections';
      case 3:
        return strings.tabProfile;
      case 0:
      default:
        return strings.isTamil ? 'குப்பையில்லா - கோவை' : 'Kuppaiyilla Kovai';
    }
  }

  Widget _buildTabBody(
    BuildContext context,
    DashboardState state,
    AppStrings strings,
    bool isTamil,
  ) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    switch (_currentTab) {
      case 1:
        if (!AppModuleService.canView('door_to_door', user)) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline_rounded, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    isTamil ? 'அனுமதி மறுக்கப்பட்டது' : 'Access Restricted',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isTamil
                        ? 'உங்கள் அதிகார நிலைக்கு இந்த தொகுதிக்கு அனுமதி இல்லை'
                        : 'Your user role does not have permission to view Door to Door Collection',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }
        return const DoorToDoorListScreen(isEmbedded: true);
      case 2:
        if (!AppModuleService.canView('csc', user)) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline_rounded, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    isTamil ? 'அனுமதி மறுக்கப்பட்டது' : 'Access Restricted',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isTamil
                        ? 'உங்கள் அதிகார நிலைக்கு இந்த தொகுதிக்கு அனுமதி இல்லை'
                        : 'Your user role does not have permission to view CSC Inspections',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }
        return const CscInspectionsListScreen(isEmbedded: true);
      case 3:
        return ProfilePage(
          assignedAreas: state.allAreas.length,
          completedAreas: state.completedCount,
          totalCollected: state.totalCollected,
        );
      case 0:
      default:
        return RefreshIndicator(
          onRefresh: () async {
            context.read<DashboardBloc>().add(RefreshDashboardRequested());
            await Future.delayed(const Duration(milliseconds: 600));
          },
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // 1. Curved Hero Header with Avatar & Jurisdiction (Image 2)
              _buildCurvedHeroSection(context, state, isTamil),

              // 2. Main Content Body with padding
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 95),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Segmented Selector: Government Modules vs Live Analytics
                    _buildSegmentedSwitch(isTamil),
                    const SizedBox(height: 14),

                    if (_dashboardViewIndex == 0) ...[
                      // Official Government Service Cards (Image 2)
                      _buildGovernmentServiceModules(context, isTamil),
                    ] else ...[
                      // Analytics & Statistical Overview
                      if (state.summary != null) ...[
                        JurisdictionCard(summary: state.summary!),
                        const SizedBox(height: 14),
                        MccStatsCardGrid(summary: state.summary!),
                        const SizedBox(height: 14),
                        FinancialSummaryCard(summary: state.summary!),
                      ] else ...[
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }

  /// Convex Curved Hero Section (Directly matching Image 2)
  Widget _buildCurvedHeroSection(
    BuildContext context,
    DashboardState state,
    bool isTamil,
  ) {
    final authState = context.watch<AuthBloc>().state;
    String officerName = 'Field Inspector';
    String officerRole = 'RDPR Block Coordinator';
    String district = 'Coimbatore';
    String block = 'Thondamuthur';

    if (authState is Authenticated) {
      officerName = authState.user.fullName.isNotEmpty
          ? authState.user.fullName
          : authState.user.username;
      officerRole = authState.user.role.isNotEmpty
          ? authState.user.role
          : 'RDPR Block Coordinator';
      district = authState.user.districtCode ?? 'Coimbatore';
      block = authState.user.blockCode ?? 'Thondamuthur';
    }

    return ClipPath(
      clipper: const CurvedHeaderClipper(curveDepth: 42),
      child: Container(
        color: AppColors.primary,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 48),
        child: Column(
          children: [
            // Prominent Circular Profile Avatar (Matching Image 2)
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.95),
                  width: 3.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.person,
                  size: 48,
                  color: Colors.white.withValues(alpha: 0.95),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Officer Name & Designation
            Text(
              officerName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              officerRole,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),

            // State : Tamil Nadu Badge (Matching Image 2)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isTamil ? 'மாநிலம் : தமிழ்நாடு' : 'State : Tamil Nadu',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '•  $district / $block',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Segmented control switching between Government Modules and Live Analytics
  Widget _buildSegmentedSwitch(bool isTamil) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _dashboardViewIndex = 0),
              borderRadius: BorderRadius.circular(11),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: _dashboardViewIndex == 0
                      ? (isDark ? AppColors.primary : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: _dashboardViewIndex == 0
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.account_balance_rounded,
                      size: 16,
                      color: _dashboardViewIndex == 0
                          ? (_isDarkColor(isDark))
                          : Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isTamil ? 'அரசு சேவைகள்' : 'Govt Modules',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _dashboardViewIndex == 0
                            ? (_isDarkColor(isDark))
                            : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _dashboardViewIndex = 1),
              borderRadius: BorderRadius.circular(11),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: _dashboardViewIndex == 1
                      ? (isDark ? AppColors.primary : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: _dashboardViewIndex == 1
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bar_chart_rounded,
                      size: 16,
                      color: _dashboardViewIndex == 1
                          ? (_isDarkColor(isDark))
                          : Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isTamil ? 'நேரலை புள்ளிவிவரங்கள்' : 'Live Analytics',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _dashboardViewIndex == 1
                            ? (_isDarkColor(isDark))
                            : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _isDarkColor(bool isDark) {
    if (isDark) return Colors.white;
    return AppColors.primary;
  }

  /// Government Modules List (Matching the signature cards from Image 2 & 3)
  /// Dynamic access control and order based on user role and login response permissions.
  Widget _buildGovernmentServiceModules(BuildContext context, bool isTamil) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    final permittedModules = AppModuleService.getPermittedModules(user);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBuilders = <String, Widget Function()>{
      'door_to_door': () => _buildDoorToDoorCard(context, isTamil, isDark, user),
      'compost_units': () => _buildCompostCard(context, isTamil, isDark, user),
      'mcc_units': () => _buildMccCard(context, isTamil, isDark, user),
      'pit_management': () => _buildPitCard(context, isTamil, isDark, user),
      'vermicompost_units': () => _buildVermicompostUnitCard(context, isTamil, isDark, user),
      'vermicompost_pit_master': () => _buildVermicompostPitCard(context, isTamil, isDark, user),
      'pwmu_units': () => _buildPwmuCard(context, isTamil, isDark, user),
      'hotspots': () => _buildHotspotCard(context, isTamil, isDark, user),
      'csc': () => _buildCscCard(context, isTamil, isDark, user),
      'scsh_units': () => _buildShedCard(context, isTamil, isDark, user),
      'dumpsites': () => _buildDumpsiteCard(context, isTamil, isDark, user),
      'attendance': () => _buildAttendanceCard(context, isTamil, isDark, user),
    };

    return Column(
      children: [
        // Permitted and Ordered Cards
        for (final module in permittedModules)
          if (cardBuilders.containsKey(module.id))
            cardBuilders[module.id]!(),
      ],
    );
  }

  Widget _buildCompostCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('compost_units', user);
    final canInspect = AppModuleService.canInspect('compost_units', user);
    return GovernmentCard(
      title: isTamil ? 'சமூக உரம் குழி' : 'Community Compost Pit',
      subtitle: isTamil
          ? 'உரக்குழி செயலாக்கம் மற்றும் ஈரப்பதம் கண்காணிப்பு'
          : 'Compost collections, pit processing & moisture logs',
      icon: Icons.compost_rounded,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'View Collections',
          icon: Icons.list_alt_rounded,
          color: AppColors.primary,
          isDark: isDark,
          onTap: () => CompostUnitOperationsListScreen.show(context),
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'புதிய சுழற்சி பதிவு' : 'New Entry',
            icon: Icons.add_circle_outline_rounded,
            color: AppColors.primary,
            isDark: isDark,
            onTap: () => CompostUnitOperationsListScreen.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வுகள் பட்டியல்' : 'Inspection List',
          icon: Icons.fact_check_rounded,
          color: AppColors.primary,
          isDark: isDark,
          onTap: () => CompostUnitInspectionsListScreen.show(context),
        ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: AppColors.primary,
            isDark: isDark,
            onTap: () => AddCompostUnitInspectionScreen.show(context),
          ),
      ],
    );
  }

  Widget _buildMccCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('mcc_units', user);
    final canInspect = AppModuleService.canInspect('mcc_units', user);
    const cardColor = Color(0xFF0F766E); // Spruce Teal
    return GovernmentCard(
      title: isTamil ? 'MCC அலகுகள் & செயல்பாடுகள்' : 'MCC Units & Collections',
      subtitle: isTamil
          ? 'நுண் உரம் செயலாக்கம், குழி சுழற்சி & கழிவு ரசீதுகள்'
          : 'Micro Compost Centre, pit cycles & stock processing',
      icon: Icons.factory_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
          icon: Icons.list_alt_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => MccOperationsListScreen.show(context),
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
            icon: Icons.add_circle_outline_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddMccOperationSheet.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வுகள் பட்டியல்' : 'Inspection List',
          icon: Icons.fact_check_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => MccInspectionsListScreen.show(context),
        ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddMccInspectionScreen.show(context),
          ),
      ],
    );
  }

  Widget _buildPitCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('pit_management', user);
    const cardColor = Color(0xFF15803D); // Forest Emerald
    return GovernmentCard(
      title: isTamil ? 'MCC குழி மாஸ்டர்' : 'MCC Pit Master',
      subtitle: isTamil
          ? '14 குழிகள், 2 தொகுதிகள், 42 நாள் சுழற்சி நிலை & உரம் அறுவடை'
          : '14 Composting pits, 2 batches, 42-day aerobic cycle & harvest tracking',
      icon: Icons.grid_view_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'குழிகள் பட்டியல்' : 'View Pits',
          icon: Icons.grid_on_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => PitMasterListScreen.show(context),
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'குழி நிரப்பு' : 'Fill Pit',
            icon: Icons.add_task_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddMccOperationSheet.show(context),
          ),
      ],
    );
  }

  Widget _buildShedCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('scsh_units', user);
    final canInspect = AppModuleService.canInspect('scsh_units', user);
    const cardColor = Color(0xFF0E526E); // Navy Blue
    return GovernmentCard(
      title: isTamil
          ? 'கழிவு பிரித்தல் கொட்டகை அலகுகள்'
          : 'Segregation Shed Units',
      subtitle: isTamil
          ? 'உலர்ந்த கழிவு தரம் பிரித்தல் மற்றும் எடை பதிவு'
          : 'Dry waste sorting, plastic recovery & shed weighing',
      icon: Icons.warehouse_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'பதிவுகள் காண்க' : 'View Shed Records',
          icon: Icons.visibility_outlined,
          color: cardColor,
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SegregationShedListScreen(),
              ),
            );
          },
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'புதிய பதிவு' : 'Record Collection',
            icon: Icons.add_circle_outline,
            color: cardColor,
            isDark: isDark,
            onTap: () => EditSegregationShedScreen.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வுகள் பட்டியல்' : 'Inspection List',
          icon: Icons.fact_check_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => SegregationShedInspectionsListScreen.show(context),
        ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddSegregationShedInspectionScreen.show(context),
          ),
      ],
    );
  }

  Widget _buildVermicompostPitCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('vermicompost_pit_master', user);
    const cardColor = Color(0xFF047857); // Deep Emerald
    return GovernmentCard(
      title: isTamil
          ? 'மண்புழு உரக் குழி மாஸ்டர்'
          : 'Vermicompost Pit Master',
      subtitle: isTamil
          ? '45 மண்புழு உர குழிகள், தரம் பிரித்த கழிவு சுழற்சி & அறுவடை கண்காணிப்பு'
          : '45 Vermicompost pits, segregated waste cycles & 45-day tracking',
      icon: Icons.grid_view_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'குழிகள் பட்டியல்' : 'View Pits',
          icon: Icons.grid_on_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => PitMasterListScreen.show(context, isVermicompost: true),
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'குழி நிரப்பு' : 'Fill Pit',
            icon: Icons.add_task_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddVermicompostOperationSheet.show(context),
          ),
      ],
    );
  }

  Widget _buildVermicompostUnitCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('vermicompost_units', user);
    final canInspect = AppModuleService.canInspect('vermicompost_units', user);
    const cardColor = Color(0xFF15803D); // Forest Green
    return GovernmentCard(
      title: isTamil
          ? 'மண்புழு உர அலகுகள்'
          : 'Vermicompost Units',
      subtitle: isTamil
          ? 'உர வரத்து ரசீதுகள், இருப்பு செயலாக்கம் & குழி சுழற்சி'
          : 'Incoming compost transfers, stock processing & pit cycles',
      icon: Icons.compost_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
          icon: Icons.list_alt_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => VermicompostOperationsListScreen.show(context),
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
            icon: Icons.add_circle_outline_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddVermicompostOperationSheet.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வுகள் பட்டியல்' : 'Inspection List',
          icon: Icons.fact_check_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => VermicompostInspectionsListScreen.show(context),
        ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddVermicompostInspectionScreen.show(context),
          ),
      ],
    );
  }

  Widget _buildPwmuCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('pwmu_units', user);
    final canInspect = AppModuleService.canInspect('pwmu_units', user);
    const cardColor = Color(0xFF0284C7); // Blue
    return GovernmentCard(
      title: isTamil
          ? 'PWMU பிளாஸ்டிக் அலகுகள்'
          : 'PWMU Plastic Units',
      subtitle: isTamil
          ? 'பிளாஸ்டிக் அரவை, பேலிங் மற்றும் மறுசுழற்சி இருப்பு'
          : 'Shredding, baling stock & recycled inventory',
      icon: Icons.precision_manufacturing_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
          icon: Icons.folder_open_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PwmuOperationsListScreen(),
            ),
          ),
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
            icon: Icons.add_circle_outline_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddPwmuOperationScreen.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வுகள் பட்டியல்' : 'Inspection List',
          icon: Icons.fact_check_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => PwmuInspectionsListScreen.show(context),
        ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddPwmuInspectionScreen.show(context),
          ),
      ],
    );
  }

  Widget _buildDoorToDoorCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('door_to_door', user);
    final canInspect = AppModuleService.canInspect('door_to_door', user);
    const cardColor = Color(0xFF2563EB); // Royal Blue
    return GovernmentCard(
      title: isTamil
          ? 'வீட்டுக்கு வீடு கழிவு சேகரிப்பு'
          : 'Door to Door Collection',
      subtitle: isTamil
          ? 'வாகன சேகரிப்பு வழித்தடம் மற்றும் எடை கணக்கீடு'
          : 'Household collection, vehicle routes & team weights',
      icon: Icons.local_shipping_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
          icon: Icons.view_list_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => setState(() => _currentTab = 1),
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
            icon: Icons.add_circle_outline_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddDoorToDoorSheet.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வுகள் பட்டியல்' : 'Inspection List',
          icon: Icons.fact_check_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const DoorToDoorInspectionsListScreen(),
            ),
          ),
        ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddDoorToDoorInspectionScreen.show(context),
          ),
      ],
    );
  }

  Widget _buildCscCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('csc', user);
    final canInspect = AppModuleService.canInspect('csc', user);
    const cardColor = Color(0xFF0284C7); // Sky Blue
    return GovernmentCard(
      title: isTamil ? 'CSC செயல்பாடுகள்' : 'CSC Collections',
      subtitle: isTamil
          ? 'தினசரி தூய்மை பணி, புவிசார் புகைப்படங்கள் & ஆய்வு'
          : 'Daily maintenance, geotagged photos & inspection',
      icon: Icons.assignment_turned_in_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
          icon: Icons.assignment_outlined,
          color: cardColor,
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CscListScreen()),
            );
          },
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
            icon: Icons.camera_alt_outlined,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddCscSheet.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வு பட்டியல்' : 'Inspection List',
          icon: Icons.fact_check_outlined,
          color: cardColor,
          isDark: isDark,
          onTap: () => CscInspectionsListScreen.show(context),
        ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddCscInspectionScreen.show(context),
          ),
      ],
    );
  }

  Widget _buildHotspotCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('hotspots', user);
    final canInspect = AppModuleService.canInspect('hotspots', user);
    const cardColor = Color(0xFFD97706); // Amber
    return GovernmentCard(
      title: isTamil
          ? 'ஹாட்ஸ்பாட் சுத்தம் விவரங்கள்'
          : 'Hotspot Cleaning Details',
      subtitle: isTamil
          ? 'திறந்தவெளி கழிவு குவிப்பு அகற்றம் & புகைப்படங்கள்'
          : 'Vulnerable waste dump cleaning & before/after GPS photos',
      icon: Icons.cleaning_services_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
          icon: Icons.location_on_outlined,
          color: cardColor,
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const HotspotCleaningListScreen(),
              ),
            );
          },
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
            icon: Icons.add_a_photo_outlined,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddHotspotCleaningSheet.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வு பட்டியல்' : 'Inspection List',
          icon: Icons.fact_check_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () => HotspotInspectionsListScreen.show(context),
        ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddHotspotInspectionScreen.show(context),
          ),
      ],
    );
  }

  Widget _buildDumpsiteCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('dumpsites', user);
    final canInspect = AppModuleService.canInspect('dumpsites', user);
    const cardColor = Color(0xFF15803D); // Emerald Green
    return GovernmentCard(
      title: isTamil ? 'குப்பை கொட்டும் இட தூய்மை பணி' : 'Dump Site Cleanings',
      subtitle: isTamil
          ? 'குப்பை தள தூய்மை பணி, அளவீடு மற்றும் புகைப்படங்கள்'
          : 'Dump site clearing, dimension volume & before/during/after photos',
      icon: Icons.delete_sweep_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'தூய்மை பணிகள் பட்டியல்' : 'Cleanings List',
          icon: Icons.list_alt_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DumpsiteCleaningsListScreen(),
              ),
            );
          },
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'புதிய தூய்மை பதிவு' : 'Record Cleaning',
            icon: Icons.add_task_rounded,
            color: cardColor,
            isDark: isDark,
            onTap: () => AddDumpsiteCleaningSheet.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வுகள் பட்டியல்' : 'Inspections List',
          icon: Icons.fact_check_outlined,
          color: const Color(0xFF0284C7),
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DumpsiteInspectionsListScreen(),
              ),
            );
          },
        ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு பதிவு' : 'Record Inspection',
            icon: Icons.add_a_photo_outlined,
            color: const Color(0xFF0284C7),
            isDark: isDark,
            onTap: () => AddDumpsiteInspectionSheet.show(context),
          ),
      ],
    );
  }

  Widget _buildAttendanceCard(BuildContext context, bool isTamil, bool isDark, UserEntity? user) {
    final canCreate = AppModuleService.canCreate('attendance', user);
    const cardColor = Color(0xFF0284C7);
    return GovernmentCard(
      title: isTamil ? 'தினசரி வருகைப் பதிவு' : 'Daily Attendance',
      subtitle: isTamil
          ? 'தூய்மை பணியாளர்கள் வருகை பதிவு & இன்றைய விவரம்'
          : 'Mark worker daily attendance with GPS & photo & view today summary',
      icon: Icons.how_to_reg_rounded,
      cardColor: cardColor,
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'வருகை பதிவு / பட்டியல்' : (canCreate ? 'Mark & View Attendance' : 'View Attendance'),
          icon: Icons.fact_check_rounded,
          color: cardColor,
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AttendanceScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionOption({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    Color? color,
    bool isDark = false,
  }) {
    final effectiveColor = color ?? AppColors.primary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: effectiveColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 17, color: effectiveColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: isDark ? Colors.white38 : Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final iconList = <IconData>[
      Icons.home_rounded,
      Icons.local_shipping_outlined,
      Icons.assignment_turned_in_outlined,
      Icons.person_outline,
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBottomNavigationBar(
      icons: iconList,
      activeIndex: _currentTab,
      gapLocation: GapLocation.center,
      notchSmoothness: NotchSmoothness.verySmoothEdge,
      leftCornerRadius: 24,
      rightCornerRadius: 24,
      activeColor: isDark ? AppColors.primaryLight : AppColors.primary,
      inactiveColor: isDark ? Colors.white60 : Colors.grey,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shadow: isDark
          ? null
          : BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
      onTap: (index) => setState(() => _currentTab = index),
    );
  }
}
