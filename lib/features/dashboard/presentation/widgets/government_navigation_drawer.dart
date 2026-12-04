import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/services/app_module_service.dart';
import '../../../../core/widgets/curved_header_clipper.dart';
import '../../../../core/widgets/tamil_nadu_gov_emblem.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../pit_master/presentation/pages/pit_master_list_screen.dart';
import '../pages/new_record_selection_screen.dart';

/// Official Tamil Nadu Government Navigation Drawer
/// directly inspired by the official inspection software UI.
class GovernmentNavigationDrawer extends StatelessWidget {
  final VoidCallback? onNavigateToProfile;

  const GovernmentNavigationDrawer({super.key, this.onNavigateToProfile});

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;
    final authState = context.watch<AuthBloc>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String officerName = 'Officer';
    String officerRole = 'Field Inspector';
    String district = 'Coimbatore';
    String block = 'Thondamuthur';

    if (authState is Authenticated) {
      officerName = authState.user.fullName.isNotEmpty
          ? authState.user.fullName
          : authState.user.username;
      officerRole = authState.user.role.isNotEmpty
          ? authState.user.role
          : 'Inspection Officer';
      district = authState.user.districtCode ?? 'Coimbatore';
      block = authState.user.blockCode ?? 'Thondamuthur';
    }

    final user = authState is Authenticated ? authState.user : null;
    final permittedModules = AppModuleService.getPermittedModules(user);

    final moduleDrawerBuilders = <String, List<Widget> Function()>{
      'door_to_door': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.local_shipping_rounded,
          iconColor: const Color(0xFF3B82F6),
          title: isTamil
              ? 'வீட்டுக்கு வீடு கழிவு சேகரிப்பு'
              : 'Door to Door Collection',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/door-to-door');
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.fact_check_rounded,
          iconColor: const Color(0xFF0284C7),
          title: isTamil
              ? 'கதவு தோறும் ஆய்வுகள் (D2D Inspections)'
              : 'D2D Inspections',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/door-to-door-inspections');
          },
        ),
      ],
      'compost_units': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.compost_rounded,
          iconColor: const Color(0xFF0074D0),
          title: isTamil
              ? 'சமுதாய உரக்குழி (Community Compost Pit)'
              : 'Community Compost Pit',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/compost-operations');
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.fact_check_rounded,
          iconColor: const Color(0xFF059669),
          title: isTamil
              ? 'உர அலகு ஆய்வுகள் (Compost Inspections)'
              : 'Compost Unit Inspections',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/compost-unit-inspections');
          },
        ),
      ],
      'mcc_units': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.factory_rounded,
          iconColor: const Color(0xFF0F766E),
          title: isTamil
              ? 'நுண் உர மையம் (MCC Units & Operations)'
              : 'MCC Units & Operations',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/mcc-operations');
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.fact_check_rounded,
          iconColor: const Color(0xFF0F766E),
          title: isTamil
              ? 'நுண் உர ஆய்வுகள் (MCC Inspections)'
              : 'MCC Unit Inspections',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/mcc-unit-inspections');
          },
        ),
      ],
      'pit_management': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.grid_view_rounded,
          iconColor: const Color(0xFF15803D),
          title: isTamil
              ? 'MCC குழி மேலாண்மை (MCC Pit Master)'
              : 'MCC Pit Master',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/pit-master');
          },
        ),
      ],
      'vermicompost_units': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.compost_rounded,
          iconColor: const Color(0xFF15803D),
          title: isTamil
              ? 'மண்புழு உர மையம் (Vermicompost Units)'
              : 'Vermicompost Units',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(
              context,
              '/vermicompost-unit-operations',
            );
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.fact_check_rounded,
          iconColor: const Color(0xFF15803D),
          title: isTamil
              ? 'மண்புழு உர ஆய்வுகள் (Vermicompost Inspections)'
              : 'Vermicompost Unit Inspections',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(
              context,
              '/vermicompost-unit-inspections',
            );
          },
        ),
      ],
      'vermicompost_pit_master': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.grid_view_rounded,
          iconColor: const Color(0xFF047857),
          title: isTamil
              ? 'மண்புழு உரக் குழி (Vermicompost Pit Master)'
              : 'Vermicompost Pit Master',
          onTap: () {
            Navigator.pop(context);
            PitMasterListScreen.show(context, isVermicompost: true);
          },
        ),
      ],
      'pwmu_units': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.precision_manufacturing_rounded,
          iconColor: const Color(0xFF0284C7),
          title: isTamil
              ? 'பிளாஸ்டிக் கழிவு மையம் (PWMU Plastic Units)'
              : 'PWMU Plastic Units',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/pwmu-operations');
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.fact_check_rounded,
          iconColor: const Color(0xFF0284C7),
          title: isTamil
              ? 'பிளாஸ்டிக் மேலாண்மை ஆய்வுகள் (PWMU Inspections)'
              : 'PWMU Unit Inspections',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/pwmu-inspections');
          },
        ),
      ],
      'hotspots': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.cleaning_services_rounded,
          iconColor: const Color(0xFFF59E0B),
          title: isTamil
              ? 'ஹாட்ஸ்பாட் தூய்மை பணி (Hotspot Cleaning Details)'
              : 'Hotspot Cleaning Details',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/hotspot-cleaning');
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.fact_check_rounded,
          iconColor: const Color(0xFFD97706),
          title: isTamil
              ? 'ஹாட்ஸ்பாட் ஆய்வுகள் (Hotspot Inspections)'
              : 'Hotspot Inspections',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/hotspot-inspections');
          },
        ),
      ],
      'csc': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.assignment_turned_in_rounded,
          iconColor: const Color(0xFF2563EB),
          title: isTamil
              ? 'CSC செயல்பாடுகள் (CSC Operations)'
              : 'CSC Operations',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/csc');
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.fact_check_rounded,
          iconColor: const Color(0xFF2563EB),
          title: isTamil
              ? 'CSC ஆய்வுகள் (CSC Inspections)'
              : 'CSC Inspections',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/csc-inspections');
          },
        ),
      ],
      'scsh_units': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.warehouse_rounded,
          iconColor: const Color(0xFF0E526E),
          title: isTamil
              ? 'கழிவு பிரித்தல் கொட்டகை (Segregation Shed Units)'
              : 'Segregation Shed Units',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(
              context,
              '/segregation-shed-operations',
            );
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.fact_check_rounded,
          iconColor: const Color(0xFF0E526E),
          title: isTamil
              ? 'கொட்டகை ஆய்வுகள் (Shed Inspections)'
              : 'Segregation Shed Inspections',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(
              context,
              '/segregation-shed-unit-inspections',
            );
          },
        ),
      ],
      'dumpsites': () => [
        _buildDrawerItem(
          context: context,
          icon: Icons.delete_sweep_rounded,
          iconColor: const Color(0xFF15803D),
          title: isTamil
              ? 'குப்பை கொட்டும் இட தூய்மை பணி (Dump Site Cleanings)'
              : 'Dump Site Cleanings',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/dumpsite-cleanings');
          },
        ),
        _buildDrawerItem(
          context: context,
          icon: Icons.fact_check_outlined,
          iconColor: const Color(0xFF0284C7),
          title: isTamil
              ? 'குப்பை கொட்டும் இட ஆய்வுகள் (Dump Site Inspections)'
              : 'Dump Site Inspections',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/dumpsite-inspections');
          },
        ),
      ],
    };

    return Drawer(
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      child: Column(
        children: [
          // Drawer Header with Curved Wave (Matching Image 1)
          ClipPath(
            clipper: DrawerHeaderWaveClipper(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 36),
              color: AppColors.primary,
              child: Row(
                children: [
                  // Circular User Avatar with white ring border
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.9),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Officer & Jurisdiction Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          officerName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        // State Badge (State : Tamil Nadu)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isTamil
                                ? 'மாநிலம் : தமிழ்நாடு'
                                : 'State : Tamil Nadu',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (district.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              '$district • $block',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Drawer Menu List Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                // 1. Dashboard
                _buildDrawerItem(
                  context: context,
                  icon: Icons.dashboard_rounded,
                  iconColor: AppColors.primary,
                  title: isTamil
                      ? 'முகப்பு டாஷ்போர்டு'
                      : 'Inspection Dashboard',
                  onTap: () => Navigator.pop(context),
                ),

                    const Divider(height: 1, indent: 16, endIndent: 16),

                    // Permitted and Ordered Module Items
                    for (final module in permittedModules)
                      if (moduleDrawerBuilders.containsKey(module.id))
                        ...moduleDrawerBuilders[module.id]!(),

                    const Divider(height: 1, indent: 16, endIndent: 16),

                    // 8. Record Inspection Data
                    if (user?.isMotivator == true)
                      _buildDrawerItem(
                        context: context,
                        icon: Icons.stars_rounded,
                        iconColor: const Color(0xFFD97706),
                        title: isTamil
                            ? 'போனஸ் புள்ளிகள் (Bonus Points)'
                            : 'Bonus Points',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, '/points');
                        },
                      ),
                    _buildDrawerItem(
                      context: context,
                      icon: Icons.how_to_reg_rounded,
                      iconColor: const Color(0xFF15803D),
                      title: isTamil
                          ? 'தினசரி வருகைப் பதிவு (Attendance)'
                          : 'Daily Attendance',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/attendance');
                      },
                    ),
                    _buildDrawerItem(
                      context: context,
                      icon: Icons.post_add_rounded,
                      iconColor: const Color(0xFF0284C7),
                      title: isTamil
                          ? 'ஆய்வு தரவு சேர்க்க'
                          : 'Record Inspection Data',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NewRecordSelectionScreen(),
                          ),
                        );
                      },
                    ),

                    const Divider(height: 1, indent: 16, endIndent: 16),

                    // 9. Vehicles & Drivers
                    _buildDrawerItem(
                      context: context,
                  icon: Icons.directions_car_filled_rounded,
                  iconColor: const Color(0xFF64748B),
                  title: isTamil
                      ? 'வாகனங்கள் & ஓட்டுநர்'
                      : 'Vehicles & Drivers',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/vehicle-details');
                  },
                ),

                // 10. Language Toggle
                _buildDrawerItem(
                  context: context,
                  icon: Icons.translate_rounded,
                  iconColor: AppColors.primary,
                  title: isTamil
                      ? 'Change to English'
                      : 'தமிழுக்கு மாறவும் (Tamil)',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isTamil ? 'English' : 'தமிழ்',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  onTap: () {
                    context.read<LanguageBloc>().add(ToggleLanguageEvent());
                  },
                ),

                // 11. Profile & Settings
                _buildDrawerItem(
                  context: context,
                  icon: Icons.account_circle_outlined,
                  iconColor: const Color(0xFF475569),
                  title: strings.tabProfile,
                  onTap: () {
                    Navigator.pop(context);
                    if (onNavigateToProfile != null) {
                      onNavigateToProfile!();
                    }
                  },
                ),
              ],
            ),
          ),

          // Footer with Logout & Official Branding
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161F1A) : const Color(0xFFF8FAFC),
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : const Color(0xFFE2E8F0),
                ),
              ),
            ),
            child: Row(
              children: [
                const TamilNaduGovEmblem(size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isTamil ? 'தமிழ்நாடு அரசு' : 'Government of Tamil Nadu',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'RD & PR Department • v1.0.0',
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark ? Colors.white60 : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Logout',
                  icon: const Icon(
                    Icons.power_settings_new,
                    color: Colors.redAccent,
                  ),
                  onPressed: () => _confirmLogout(context, isTamil),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -1),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: isDark ? 0.2 : 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : const Color(0xFF1E293B),
        ),
      ),
      trailing:
          trailing ??
          Icon(
            Icons.chevron_right,
            size: 18,
            color: isDark ? Colors.white30 : Colors.grey[400],
          ),
      onTap: onTap,
    );
  }

  void _confirmLogout(BuildContext context, bool isTamil) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: Colors.redAccent),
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
              Navigator.pop(ctx); // Close dialog
              Navigator.pop(context); // Close drawer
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
}
