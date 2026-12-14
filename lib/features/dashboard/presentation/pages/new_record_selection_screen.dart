import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/services/app_module_service.dart';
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

/// Full screen for selecting and recording new field inspection data,
/// displaying government service cards styled exactly like the inspection dashboard.
class NewRecordSelectionScreen extends StatelessWidget {
  const NewRecordSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    final permittedModules = AppModuleService.getPermittedModules(user);

    final cardBuilders = <String, Widget Function()>{
      'door_to_door': () => _buildDoorToDoorCard(context, isTamil, isDark, user),
      'compost_units': () => _buildCompostCard(context, isTamil, isDark, user),
      'mcc_units': () => _buildMccCard(context, isTamil, isDark, user),
      // 'pit_management': () => _buildPitCard(context, isTamil, isDark, user),
      'vermicompost_units': () => _buildVermicompostUnitCard(context, isTamil, isDark, user),
      // 'vermicompost_pit_master': () => _buildVermicompostPitCard(context, isTamil, isDark, user),
      'pwmu_units': () => _buildPwmuCard(context, isTamil, isDark, user),
      'hotspots': () => _buildHotspotCard(context, isTamil, isDark, user),
      'csc': () => _buildCscCard(context, isTamil, isDark, user),
      'scsh_units': () => _buildShedCard(context, isTamil, isDark, user),
      'dumpsites': () => _buildDumpsiteCard(context, isTamil, isDark, user),
      // 'attendance': () => _buildAttendanceCard(context, isTamil, isDark, user),
    };

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF0F7FD),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        leading: IconButton(
          tooltip: isTamil ? 'பின்னே' : 'Back',
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const TamilNaduGovEmblem(size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isTamil
                        ? 'அரசு ஆய்வு தரவு சேர்க்க'
                        : 'Record Inspection Data',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    isTamil
                        ? 'தமிழ்நாடு அரசு • கள ஆய்வு'
                        : 'Government of Tamil Nadu • Field Entry',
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
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Curved Hero Dome (Matching Dashboard Style)
            ClipPath(
              clipper: const CurvedHeaderClipper(curveDepth: 28),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
                color: AppColors.primary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        isTamil
                            ? 'படிவத்தைத் தேர்ந்தெடுத்து தரவு பதிவு செய்க'
                            : 'Select a Service to Record Inspection Data',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Government Service Cards List (Matching Dashboard Home Tab)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final module in permittedModules)
                    if (cardBuilders.containsKey(module.id))
                      cardBuilders[module.id]!(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompostCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    // final canCreate = AppModuleService.canCreate('compost_units', user);
    final canInspect = AppModuleService.canInspect('compost_units', user);
    return GovernmentCard(
      title: isTamil
          ? 'சமுதாய உரக்குழி (Community Compost Pit)'
          : 'Community Compost Pit',
      subtitle: isTamil
          ? 'உரக்குழி செயலாக்கம் மற்றும் புதிய பதிவு'
          : 'Compost collections, pit processing & moisture logs',
      icon: Icons.compost_rounded,
      actionsAxis: Axis.vertical,
      actions: [
        // _buildActionOption(
        //   label: isTamil ? 'பட்டியல் காண்க' : 'View Collections',
        //   icon: Icons.list_alt_rounded,
        //   color: AppColors.primary,
        //   isDark: isDark,
        //   onTap: () {
        //     CompostUnitOperationsListScreen.show(context);
        //   },
        // ),
        // if (canCreate)
        //   _buildActionOption(
        //     label: isTamil ? 'புதிய பதிவு' : 'New Entry',
        //     icon: Icons.add_circle_outline_rounded,
        //     color: AppColors.primary,
        //     isDark: isDark,
        //     onTap: () {
        //       CompostUnitOperationsListScreen.show(context);
        //     },
        //   ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: AppColors.primary,
            isDark: isDark,
            onTap: () {
              AddCompostUnitInspectionScreen.show(context);
            },
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வு அறிக்கை' : 'Inspection Report',
          icon: Icons.fact_check_rounded,
          color: AppColors.primary,
          isDark: isDark,
          onTap: () {
            CompostUnitInspectionsListScreen.show(context);
          },
        ),
      ],
    );
  }

  Widget _buildMccCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    // final canCreate = AppModuleService.canCreate('mcc_units', user);
    final canInspect = AppModuleService.canInspect('mcc_units', user);
    return GovernmentCard(
      title: isTamil
          ? 'MCC அலகு & செயல்பாடுகள்'
          : 'MCC Units & Collections',
      subtitle: isTamil
          ? 'நுண் உரம் செயலாக்கம், குழி சுழற்சி & கழிவு ரசீதுகள்'
          : 'Micro Compost Centre, pit cycles & stock processing',
      icon: Icons.factory_rounded,
      cardColor: const Color(0xFF0F766E), // Spruce Teal
      actionsAxis: Axis.vertical,
      actions: [
        // _buildActionOption(
        //   label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
        //   icon: Icons.list_alt_rounded,
        //   color: const Color(0xFF0F766E),
        //   isDark: isDark,
        //   onTap: () {
        //     MccOperationsListScreen.show(context);
        //   },
        // ),
        // if (canCreate)
        //   _buildActionOption(
        //     label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
        //     icon: Icons.add_circle_outline_rounded,
        //     color: const Color(0xFF0F766E),
        //     isDark: isDark,
        //     onTap: () {
        //       AddMccOperationSheet.show(context);
        //     },
        //   ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: const Color(0xFF0F766E),
            isDark: isDark,
            onTap: () {
              AddMccInspectionScreen.show(context);
            },
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வு அறிக்கை' : 'Inspection Report',
          icon: Icons.fact_check_rounded,
          color: const Color(0xFF0F766E),
          isDark: isDark,
          onTap: () {
            MccInspectionsListScreen.show(context);
          },
        ),
      ],
    );
  }

  Widget _buildPitCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    final canCreate = AppModuleService.canCreate('pit_management', user);
    return GovernmentCard(
      title: isTamil
          ? 'MCC குழி மேலாண்மை (MCC Pit Master)'
          : 'MCC Pit Master',
      subtitle: isTamil
          ? '14 உரம் தயாரிப்பு குழிகள், தொகுதி & சுழற்சி நிலை'
          : '14 Composting pits, 2 batches, aerobic cycle & harvest tracking',
      icon: Icons.grid_view_rounded,
      cardColor: const Color(0xFF15803D), // Forest Emerald
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'குழிகள் பட்டியல்' : 'View Pits',
          icon: Icons.grid_on_rounded,
          color: const Color(0xFF15803D),
          isDark: isDark,
          onTap: () {
            PitMasterListScreen.show(context);
          },
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'குழி நிரப்பு' : 'Fill Pit',
            icon: Icons.add_task_rounded,
            color: const Color(0xFF15803D),
            isDark: isDark,
            onTap: () {
              AddMccOperationSheet.show(context);
            },
          ),
      ],
    );
  }

  Widget _buildShedCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    // final canCreate = AppModuleService.canCreate('scsh_units', user);
    final canInspect = AppModuleService.canInspect('scsh_units', user);
    return GovernmentCard(
      title: isTamil
          ? 'கழிவு பிரித்தல் கொட்டகை (Segregation Shed Units)'
          : 'Segregation Shed Units',
      subtitle: isTamil
          ? 'உலர்ந்த கழிவு தரம் பிரித்தல் மற்றும் எடை பதிவு'
          : 'Dry waste sorting, plastic recovery & shed weighing',
      icon: Icons.warehouse_rounded,
      cardColor: const Color(0xFF0E526E), // Navy Blue
      actionsAxis: Axis.vertical,
      actions: [
        // _buildActionOption(
        //   label: isTamil ? 'பதிவுகள் காண்க' : 'View Shed Records',
        //   icon: Icons.visibility_outlined,
        //   color: const Color(0xFF0E526E),
        //   isDark: isDark,
        //   onTap: () {
        //     Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //         builder: (_) => const SegregationShedListScreen(),
        //       ),
        //     );
        //   },
        // ),
        // if (canCreate)
        //   _buildActionOption(
        //     label: isTamil ? 'புதிய பதிவு' : 'Record Collection',
        //     icon: Icons.add_circle_outline,
        //     color: const Color(0xFF0E526E),
        //     isDark: isDark,
        //     onTap: () {
        //       EditSegregationShedScreen.show(context);
        //     },
        //   ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: const Color(0xFF0E526E),
            isDark: isDark,
            onTap: () => AddSegregationShedInspectionScreen.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வு அறிக்கை' : 'Inspection Report',
          icon: Icons.fact_check_rounded,
          color: const Color(0xFF0E526E),
          isDark: isDark,
          onTap: () => SegregationShedInspectionsListScreen.show(context),
        ),
      ],
    );
  }

  Widget _buildVermicompostPitCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    final canCreate = AppModuleService.canCreate('vermicompost_pit_master', user);
    return GovernmentCard(
      title: isTamil
          ? 'மண்புழு உரக் குழி (Vermicompost Pit Master)'
          : 'Vermicompost Pit Master',
      subtitle: isTamil
          ? '45 மண்புழு உர குழிகள், தரம் பிரித்த கழிவு சுழற்சி & அறுவடை கண்காணிப்பு'
          : '45 Vermicompost pits, segregated waste cycles & 45-day tracking',
      icon: Icons.grid_view_rounded,
      cardColor: const Color(0xFF047857), // Deep Emerald
      actionsAxis: Axis.vertical,
      actions: [
        _buildActionOption(
          label: isTamil ? 'குழிகள் பட்டியல்' : 'View Pits',
          icon: Icons.grid_on_rounded,
          color: const Color(0xFF047857),
          isDark: isDark,
          onTap: () {
            PitMasterListScreen.show(
              context,
              isVermicompost: true,
            );
          },
        ),
        if (canCreate)
          _buildActionOption(
            label: isTamil ? 'குழி நிரப்பு' : 'Fill Pit',
            icon: Icons.add_task_rounded,
            color: const Color(0xFF047857),
            isDark: isDark,
            onTap: () {
              AddVermicompostOperationSheet.show(context);
            },
          ),
      ],
    );
  }

  Widget _buildVermicompostUnitCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    // final canCreate = AppModuleService.canCreate('vermicompost_units', user);
    final canInspect = AppModuleService.canInspect('vermicompost_units', user);
    return GovernmentCard(
      title: isTamil
          ? 'மண்புழு உர மையம் (Vermicompost Units)'
          : 'Vermicompost Units',
      subtitle: isTamil
          ? 'உர வரத்து ரசீதுகள், குழி சுழற்சி & படுக்கை கள ஆய்வுகள்'
          : 'Compost receipts, pit cycles & facility moisture inspections',
      icon: Icons.compost_rounded,
      cardColor: const Color(0xFF15803D), // Forest Green
      actionsAxis: Axis.vertical,
      actions: [
        // _buildActionOption(
        //   label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
        //   icon: Icons.list_alt_rounded,
        //   color: const Color(0xFF15803D),
        //   isDark: isDark,
        //   onTap: () {
        //     VermicompostOperationsListScreen.show(context);
        //   },
        // ),
        // if (canCreate)
        //   _buildActionOption(
        //     label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
        //     icon: Icons.add_circle_outline_rounded,
        //     color: const Color(0xFF15803D),
        //     isDark: isDark,
        //     onTap: () {
        //       AddVermicompostOperationSheet.show(context);
        //     },
        //   ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: const Color(0xFF15803D),
            isDark: isDark,
            onTap: () {
              AddVermicompostInspectionScreen.show(context);
            },
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வு அறிக்கை' : 'Inspection Report',
          icon: Icons.fact_check_rounded,
          color: const Color(0xFF15803D),
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const VermicompostInspectionsListScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPwmuCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    // final canCreate = AppModuleService.canCreate('pwmu_units', user);
    final canInspect = AppModuleService.canInspect('pwmu_units', user);
    return GovernmentCard(
      title: isTamil
          ? 'PWMU பிளாஸ்டிக் அலகுகள்'
          : 'PWMU Plastic Units',
      subtitle: isTamil
          ? 'பிளாஸ்டிக் அரவை, பேலிங் மற்றும் அலகு கள ஆய்வுகள்'
          : 'Shredding, baling stock & facility inspections',
      icon: Icons.precision_manufacturing_rounded,
      cardColor: const Color(0xFF0284C7), // Blue
      actionsAxis: Axis.vertical,
      actions: [
        // _buildActionOption(
        //   label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
        //   icon: Icons.folder_open_rounded,
        //   color: const Color(0xFF0284C7),
        //   isDark: isDark,
        //   onTap: () {
        //     Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //         builder: (_) => const PwmuOperationsListScreen(),
        //       ),
        //     );
        //   },
        // ),
        // if (canCreate)
        //   _buildActionOption(
        //     label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
        //     icon: Icons.add_circle_outline_rounded,
        //     color: const Color(0xFF0284C7),
        //     isDark: isDark,
        //     onTap: () {
        //       AddPwmuOperationScreen.show(context);
        //     },
        //   ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: const Color(0xFF0284C7),
            isDark: isDark,
            onTap: () {
              AddPwmuInspectionScreen.show(context);
            },
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வு அறிக்கை' : 'Inspection Report',
          icon: Icons.fact_check_rounded,
          color: const Color(0xFF0284C7),
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const PwmuInspectionsListScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDoorToDoorCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    final showCollection = AppModuleService.canAccessDoorToDoorCollection(user);
    final canInspect = AppModuleService.canInspect('door_to_door', user);
    final isD2dOnly = AppModuleService.isDoorToDoorOnlyRole(user);
    return GovernmentCard(
      title: isTamil
          ? 'வீட்டுக்கு வீடு கழிவு சேகரிப்பு'
          : 'Door to Door Collection',
      subtitle: isTamil
          ? 'வாகன சேகரிப்பு வழித்தடம் மற்றும் எடை கணக்கீடு'
          : 'Household collection, vehicle routes & team weights',
      icon: Icons.local_shipping_rounded,
      cardColor: const Color(0xFF2563EB), // Royal Blue
      actionsAxis: Axis.vertical,
      actions: [
        if (showCollection)
          _buildActionOption(
            label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
            icon: Icons.add_circle_outline_rounded,
            color: const Color(0xFF2563EB),
            isDark: isDark,
            onTap: () {
              AddDoorToDoorSheet.show(context);
            },
          ),
        if (showCollection)
          _buildActionOption(
            label: isTamil ? 'செயல்பாடுகள் அறிக்கை' : 'Collections Report',
            icon: Icons.view_list_rounded,
            color: const Color(0xFF2563EB),
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DoorToDoorListScreen(),
                ),
              );
            },
          ),
        if (canInspect && !isD2dOnly)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: const Color(0xFF2563EB),
            isDark: isDark,
            onTap: () => AddDoorToDoorInspectionScreen.show(context),
          ),
        if (!isD2dOnly)
          _buildActionOption(
            label: isTamil ? 'ஆய்வு அறிக்கை' : 'Inspection Report',
            icon: Icons.fact_check_rounded,
            color: const Color(0xFF2563EB),
            isDark: isDark,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DoorToDoorInspectionsListScreen(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCscCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    // final canCreate = AppModuleService.canCreate('csc', user);
    final canInspect = AppModuleService.canInspect('csc', user);
    return GovernmentCard(
      title: isTamil ? 'CSC செயல்பாடுகள்' : 'CSC Collections',
      subtitle: isTamil
          ? 'தினசரி தூய்மை பணி, புவிசார் புகைப்படங்கள் & ஆய்வு'
          : 'Daily maintenance, geotagged photos & inspection',
      icon: Icons.assignment_turned_in_rounded,
      cardColor: const Color(0xFF0284C7), // Sky Blue
      actionsAxis: Axis.vertical,
      actions: [
        // _buildActionOption(
        //   label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
        //   icon: Icons.assignment_outlined,
        //   color: const Color(0xFF0284C7),
        //   isDark: isDark,
        //   onTap: () {
        //     Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //         builder: (_) => const CscListScreen(),
        //       ),
        //     );
        //   },
        // ),
        // if (canCreate)
        //   _buildActionOption(
        //     label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
        //     icon: Icons.camera_alt_outlined,
        //     color: const Color(0xFF0284C7),
        //     isDark: isDark,
        //     onTap: () {
        //       AddCscSheet.show(context);
        //     },
        //   ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: const Color(0xFF0284C7),
            isDark: isDark,
            onTap: () {
              AddCscInspectionScreen.show(context);
            },
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வு அறிக்கை' : 'Inspection Report',
          icon: Icons.fact_check_outlined,
          color: const Color(0xFF0284C7),
          isDark: isDark,
          onTap: () => CscInspectionsListScreen.show(context),
        ),
      ],
    );
  }

  Widget _buildHotspotCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    // final canCreate = AppModuleService.canCreate('hotspots', user);
    final canInspect = AppModuleService.canInspect('hotspots', user);
    return GovernmentCard(
      title: isTamil
          ? 'ஹாட்ஸ்பாட் சுத்தம் விவரங்கள்'
          : 'Hotspot Cleaning Details',
      subtitle: isTamil
          ? 'திறந்தவெளி கழிவு குவிப்பு அகற்றம் & புகைப்படங்கள்'
          : 'Vulnerable waste dump cleaning & before/after GPS photos',
      icon: Icons.cleaning_services_rounded,
      cardColor: const Color(0xFFD97706), // Amber
      actionsAxis: Axis.vertical,
      actions: [
        // _buildActionOption(
        //   label: isTamil ? 'செயல்பாடுகள் பட்டியல்' : 'Collections List',
        //   icon: Icons.location_on_outlined,
        //   color: const Color(0xFFD97706),
        //   isDark: isDark,
        //   onTap: () {
        //     Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //         builder: (_) => const HotspotCleaningListScreen(),
        //       ),
        //     );
        //   },
        // ),
        // if (canCreate)
        //   _buildActionOption(
        //     label: isTamil ? 'புதிய செயல்பாடு' : 'Create Collection',
        //     icon: Icons.add_a_photo_outlined,
        //     color: const Color(0xFFD97706),
        //     isDark: isDark,
        //     onTap: () {
        //       AddHotspotCleaningSheet.show(context);
        //     },
        //   ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: Icons.add_task_rounded,
            color: const Color(0xFFD97706),
            isDark: isDark,
            onTap: () {
              AddHotspotInspectionScreen.show(context);
            },
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வு அறிக்கை' : 'Inspection Report',
          icon: Icons.fact_check_rounded,
          color: const Color(0xFFD97706),
          isDark: isDark,
          onTap: () => HotspotInspectionsListScreen.show(context),
        ),
      ],
    );
  }

  Widget _buildDumpsiteCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
    // final canCreate = AppModuleService.canCreate('dumpsites', user);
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
        // _buildActionOption(
        //   label: isTamil ? 'தூய்மை பணிகள் பட்டியல்' : 'Cleanings List',
        //   icon: Icons.list_alt_rounded,
        //   color: cardColor,
        //   isDark: isDark,
        //   onTap: () {
        //     Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //         builder: (_) => const DumpsiteCleaningsListScreen(),
        //       ),
        //     );
        //   },
        // ),
        // if (canCreate)
        //   _buildActionOption(
        //     label: isTamil ? 'புதிய தூய்மை பதிவு' : 'Record Cleaning',
        //     icon: Icons.add_task_rounded,
        //     color: cardColor,
        //     isDark: isDark,
        //     onTap: () => AddDumpsiteCleaningSheet.show(context),
        //   ),
        if (canInspect)
          _buildActionOption(
            label: isTamil ? 'புதிய ஆய்வு பதிவு' : 'Create Inspection',
            icon: Icons.add_a_photo_outlined,
            color: const Color(0xFF0284C7),
            isDark: isDark,
            onTap: () => AddDumpsiteInspectionSheet.show(context),
          ),
        _buildActionOption(
          label: isTamil ? 'ஆய்வு அறிக்கை' : 'Inspection Report',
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
      ],
    );
  }

  Widget _buildAttendanceCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    UserEntity? user,
  ) {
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
          label: isTamil
              ? 'வருகை பதிவு / பட்டியல்'
              : (canCreate ? 'Mark & View Attendance' : 'View Attendance'),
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
}
