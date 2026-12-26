import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

import 'core/di/injection_container.dart' as di;
import 'core/localization/language_bloc/language_bloc.dart';
import 'core/network/network_info.dart';
import 'core/services/app_update_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_bloc/theme_bloc.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/splash_page.dart';
import 'features/config/presentation/bloc/config_bloc.dart';
import 'features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'features/dashboard/presentation/pages/home_dashboard_screen.dart';
import 'features/vehicle_driver/presentation/bloc/vehicle_driver_bloc.dart';
import 'features/vehicle_driver/presentation/pages/driver_details_page.dart';
import 'features/vehicle_driver/presentation/pages/vehicle_details_page.dart';
import 'features/waste_receipts/presentation/bloc/waste_receipt_bloc.dart';
import 'features/waste_receipts/presentation/pages/waste_receipts_screen.dart';
import 'features/csc/presentation/bloc/csc_bloc.dart';
import 'features/csc/presentation/pages/csc_list_screen.dart';
import 'features/hotspot_cleaning/presentation/bloc/hotspot_cleaning_bloc.dart';
import 'features/hotspot_cleaning/presentation/pages/add_hotspot_cleaning_sheet.dart';
import 'features/hotspot_cleaning/presentation/pages/add_hotspot_inspection_screen.dart';
import 'features/hotspot_cleaning/presentation/pages/hotspot_cleaning_list_screen.dart';
import 'features/hotspot_cleaning/presentation/pages/hotspot_inspections_list_screen.dart';
import 'features/door_to_door/presentation/bloc/door_to_door_bloc.dart';
import 'features/door_to_door/presentation/pages/door_to_door_inspections_list_screen.dart';
import 'features/door_to_door/presentation/pages/door_to_door_list_screen.dart';
import 'features/compost_operations/presentation/bloc/compost_operations_bloc.dart';
import 'features/compost_operations/presentation/pages/compost_operations_list_screen.dart';
import 'features/compost_operations/presentation/pages/compost_unit_inspections_list_screen.dart';
import 'features/mcc_operations/presentation/bloc/mcc_operations_bloc.dart';
import 'features/mcc_operations/presentation/bloc/mcc_inspections_bloc.dart';
import 'features/mcc_operations/presentation/pages/add_mcc_inspection_screen.dart';
import 'features/mcc_operations/presentation/pages/mcc_inspections_list_screen.dart';
import 'features/mcc_operations/presentation/pages/mcc_operations_list_screen.dart';
import 'features/pwmu_operations/presentation/bloc/pwmu_operations_bloc.dart';
import 'features/pwmu_operations/presentation/bloc/pwmu_inspections_bloc.dart';
import 'features/pwmu_operations/presentation/pages/add_pwmu_operation_screen.dart';
import 'features/pwmu_operations/presentation/pages/add_pwmu_inspection_screen.dart';
import 'features/pwmu_operations/presentation/pages/pwmu_inspections_list_screen.dart';
import 'features/pwmu_operations/presentation/pages/pwmu_operations_list_screen.dart';
import 'features/segregation_shed/presentation/bloc/segregation_shed_bloc.dart';
import 'features/segregation_shed/presentation/pages/segregation_shed_inspections_list_screen.dart';
import 'features/segregation_shed/presentation/pages/segregation_shed_list_screen.dart';
import 'features/pit_master/presentation/bloc/pit_master_bloc.dart';
import 'features/pit_master/presentation/pages/pit_master_list_screen.dart';
import 'features/vermicompost_operations/presentation/bloc/vermicompost_operations_bloc.dart';
import 'features/vermicompost_operations/presentation/bloc/vermicompost_operations_event.dart';
import 'features/vermicompost_operations/presentation/bloc/vermicompost_inspections_bloc.dart';
import 'features/vermicompost_operations/presentation/pages/add_vermicompost_inspection_screen.dart';
import 'features/vermicompost_operations/presentation/pages/vermicompost_inspections_list_screen.dart';
import 'features/vermicompost_operations/presentation/pages/vermicompost_operations_list_screen.dart';
import 'features/csc/presentation/pages/add_csc_inspection_screen.dart';
import 'features/csc/presentation/pages/add_csc_sheet.dart';
import 'features/csc/presentation/pages/csc_inspections_list_screen.dart';
import 'features/dumpsites/presentation/bloc/dumpsite_bloc.dart';
import 'features/dumpsites/presentation/bloc/dumpsite_event.dart';
import 'features/dumpsites/presentation/pages/add_dumpsite_cleaning_sheet.dart';
import 'features/dumpsites/presentation/pages/add_dumpsite_inspection_sheet.dart';
import 'features/dumpsites/presentation/pages/dumpsite_cleanings_list_screen.dart';
import 'features/dumpsites/presentation/pages/dumpsite_inspections_list_screen.dart';
import 'features/attendance/presentation/bloc/attendance_bloc.dart';
import 'features/attendance/presentation/pages/attendance_screen.dart';
import 'features/points/presentation/bloc/points_bloc.dart';
import 'features/points/presentation/pages/points_screen.dart';

import 'core/storage/offline_sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ImagePickerPlatform imagePickerImplementation =
      ImagePickerPlatform.instance;
  if (imagePickerImplementation is ImagePickerAndroid) {
    imagePickerImplementation.useAndroidPhotoPicker = true;
  }
  await di.initDependencies();
  runApp(const CleaningProgressApp());
}

class CleaningProgressApp extends StatefulWidget {
  const CleaningProgressApp({super.key});

  @override
  State<CleaningProgressApp> createState() => _CleaningProgressAppState();
}

class _CleaningProgressAppState extends State<CleaningProgressApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NetworkInfo.startMonitoring();
      AppUpdateService.checkForMandatoryUpdate();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AppUpdateService.checkForMandatoryUpdate();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    NetworkInfo.stopMonitoring();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LanguageBloc>(create: (_) => di.sl<LanguageBloc>()),
        BlocProvider<ThemeBloc>(create: (_) => di.sl<ThemeBloc>()),
        BlocProvider<ConfigBloc>(create: (_) => di.sl<ConfigBloc>()),
        BlocProvider<AuthBloc>(
          create: (_) => di.sl<AuthBloc>()..add(AuthCheckStatusRequested()),
        ),
        BlocProvider<DashboardBloc>(
          create: (_) => di.sl<DashboardBloc>()..add(LoadDashboardRequested()),
        ),
        BlocProvider<VehicleDriverBloc>(
          create: (_) =>
              di.sl<VehicleDriverBloc>()
                ..add(LoadRegisteredVehiclesRequested()),
        ),
        BlocProvider<WasteReceiptBloc>(
          create: (_) =>
              di.sl<WasteReceiptBloc>()
                ..add(const LoadWasteReceiptsRequested()),
        ),
        BlocProvider<CscBloc>(
          create: (_) =>
              di.sl<CscBloc>()
                ..add(const LoadCscListRequested()),
        ),
        BlocProvider<HotspotCleaningBloc>(
          create: (_) =>
              di.sl<HotspotCleaningBloc>()
                ..add(const LoadHotspotCleaningsRequested()),
        ),
        BlocProvider<DoorToDoorBloc>(
          create: (_) =>
              di.sl<DoorToDoorBloc>()
                ..add(const LoadDoorToDoorListRequested()),
        ),
        BlocProvider<CompostOperationsBloc>(
          create: (_) =>
              di.sl<CompostOperationsBloc>()
                ..add(const LoadCompostOperationsRequested()),
        ),
        BlocProvider<MccOperationsBloc>(
          create: (_) =>
              di.sl<MccOperationsBloc>()
                ..add(const LoadMccOperationsRequested()),
        ),
        BlocProvider<MccInspectionsBloc>(
          create: (_) =>
              di.sl<MccInspectionsBloc>()
                ..add(const LoadMccInspectionsRequested()),
        ),
        BlocProvider<PwmuOperationsBloc>(
          create: (_) =>
              di.sl<PwmuOperationsBloc>()
                ..add(const LoadPwmuOperationsRequested()),
        ),
        BlocProvider<PwmuInspectionsBloc>(
          create: (_) =>
              di.sl<PwmuInspectionsBloc>()
                ..add(const LoadPwmuInspectionsRequested()),
        ),
        BlocProvider<SegregationShedBloc>(
          create: (_) =>
              di.sl<SegregationShedBloc>()
                ..add(const LoadSegregationShedOperationsRequested()),
        ),
        BlocProvider<PitMasterBloc>(
          create: (_) =>
              di.sl<PitMasterBloc>()
                ..add(const LoadPitsRequested()),
        ),
        BlocProvider<VermicompostOperationsBloc>(
          create: (_) =>
              di.sl<VermicompostOperationsBloc>()
                ..add(const LoadVermicompostOperationsRequested()),
        ),
        BlocProvider<VermicompostInspectionsBloc>(
          create: (_) =>
              di.sl<VermicompostInspectionsBloc>()
                ..add(const LoadVermicompostInspectionsRequested()),
        ),
        BlocProvider<DumpsiteBloc>(
          create: (_) =>
              di.sl<DumpsiteBloc>()
                ..add(const LoadDumpsiteCleaningsRequested()),
        ),
        BlocProvider<AttendanceBloc>(
          create: (_) => di.sl<AttendanceBloc>(),
        ),
        BlocProvider<PointsBloc>(
          create: (_) => di.sl<PointsBloc>(),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<LanguageBloc, LanguageState>(
            builder: (context, languageState) {
              return MaterialApp(
                navigatorKey: NetworkInfo.navigatorKey,
                title: languageState.strings.appName,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme(themeState.schemeData),
                darkTheme: AppTheme.darkTheme(themeState.schemeData),
                themeMode: themeState.themeMode,
                initialRoute: '/',
                routes: {
                  '/': (context) => const SplashPage(),
                  '/login': (context) => const LoginPage(),
                  '/dashboard': (context) => const HomeDashboardScreen(),
                  '/vehicle-details': (context) => const VehicleDetailsPage(),
                  '/driver-details': (context) => const DriverDetailsPage(),
                  '/waste-receipts': (context) => const WasteReceiptsScreen(),
                  '/csc': (context) => const CscListScreen(),
                  '/csc-inspections': (context) => const CscInspectionsListScreen(),
                  '/csc-inspection': (context) => const AddCscInspectionScreen(),
                  '/csc-operations': (context) => const AddCscSheet(),
                  '/hotspot-cleaning': (context) => const HotspotCleaningListScreen(),
                  '/hotspot-cleaning-create': (context) => const AddHotspotCleaningSheet(),
                  '/hotspot-inspections': (context) => const HotspotInspectionsListScreen(),
                  '/add-hotspot-inspection': (context) => const AddHotspotInspectionScreen(),
                  '/door-to-door': (context) => const DoorToDoorListScreen(),
                  '/door-to-door-inspections': (context) =>
                      const DoorToDoorInspectionsListScreen(),
                  '/compost-operations': (context) => const CompostUnitOperationsListScreen(),
                  '/compost-unit-inspections': (context) => const CompostUnitInspectionsListScreen(),
                  '/mcc-operations': (context) => const MccOperationsListScreen(),
                  '/mcc-unit-inspections': (context) => const MccInspectionsListScreen(),
                  '/add-mcc-inspection': (context) => const AddMccInspectionScreen(),
                  '/pit-master': (context) => const PitMasterListScreen(),
                  '/pwmu-operations': (context) => const PwmuOperationsListScreen(),
                  '/add-pwmu-operation': (context) => const AddPwmuOperationScreen(),
                  '/pwmu-inspections': (context) => const PwmuInspectionsListScreen(),
                  '/add-pwmu-inspection': (context) => const AddPwmuInspectionScreen(),
                  '/segregation-shed-operations': (context) => const SegregationShedListScreen(),
                  '/segregation-shed-unit-inspections': (context) => const SegregationShedInspectionsListScreen(),
                  '/vermicompost-unit-operations': (context) => const VermicompostOperationsListScreen(),
                  '/vermicompost-unit-inspections': (context) => const VermicompostInspectionsListScreen(),
                  '/add-vermicompost-inspection': (context) => const AddVermicompostInspectionScreen(),
                  '/dumpsite-cleanings': (context) => const DumpsiteCleaningsListScreen(),
                  '/add-dumpsite-cleaning': (context) => const AddDumpsiteCleaningSheet(),
                  '/dumpsite-inspections': (context) => const DumpsiteInspectionsListScreen(),
                  '/add-dumpsite-inspection': (context) => const AddDumpsiteInspectionSheet(),
                  '/attendance': (context) => const AttendanceScreen(),
                  '/points': (context) => const PointsScreen(),
                },
              );
            },
          );
        },
      ),
    );
  }
}
