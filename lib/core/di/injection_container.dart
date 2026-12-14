import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Auth
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
// Config
import '../../features/config/data/repositories/config_repository_impl.dart';
import '../../features/config/domain/repositories/config_repository.dart';
import '../../features/config/presentation/bloc/config_bloc.dart';
// Dashboard
import '../../features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/domain/usecases/dashboard_usecases.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
// Vehicle Driver
import '../../features/vehicle_driver/data/datasources/vehicle_driver_datasource.dart';
import '../../features/vehicle_driver/data/repositories/vehicle_driver_repository_impl.dart';
import '../../features/vehicle_driver/domain/repositories/vehicle_driver_repository.dart';
import '../../features/vehicle_driver/domain/usecases/vehicle_driver_usecases.dart';
import '../../features/vehicle_driver/presentation/bloc/vehicle_driver_bloc.dart';
// Dumpsites
import '../../features/dumpsites/data/datasources/dumpsite_datasource.dart';
import '../../features/dumpsites/data/repositories/dumpsite_repository_impl.dart';
import '../../features/dumpsites/domain/repositories/dumpsite_repository.dart';
import '../../features/dumpsites/domain/usecases/dumpsite_usecases.dart';
import '../../features/dumpsites/presentation/bloc/dumpsite_bloc.dart';
// Attendance
import '../../features/attendance/data/datasources/attendance_datasource.dart';
import '../../features/attendance/data/repositories/attendance_repository_impl.dart';
import '../../features/attendance/domain/repositories/attendance_repository.dart';
import '../../features/attendance/presentation/bloc/attendance_bloc.dart';
// Points
import '../../features/points/data/datasources/points_datasource.dart';
import '../../features/points/data/repositories/points_repository_impl.dart';
import '../../features/points/domain/repositories/points_repository.dart';
import '../../features/points/presentation/bloc/points_bloc.dart';
// Waste Receipts
import '../../features/waste_receipts/data/datasources/waste_receipt_datasource.dart';
import '../../features/waste_receipts/data/repositories/waste_receipt_repository_impl.dart';
import '../../features/waste_receipts/domain/repositories/waste_receipt_repository.dart';
import '../../features/waste_receipts/domain/usecases/waste_receipt_usecases.dart';
import '../../features/waste_receipts/presentation/bloc/waste_receipt_bloc.dart';
// CSC (Community Sanitary Complex)
import '../../features/csc/data/datasources/csc_datasource.dart';
import '../../features/csc/data/repositories/csc_repository_impl.dart';
import '../../features/csc/domain/repositories/csc_repository.dart';
import '../../features/csc/domain/usecases/csc_usecases.dart';
import '../../features/csc/presentation/bloc/csc_bloc.dart';
// Hotspot Cleaning
import '../../features/hotspot_cleaning/data/datasources/hotspot_cleaning_datasource.dart';
import '../../features/hotspot_cleaning/data/repositories/hotspot_cleaning_repository_impl.dart';
import '../../features/hotspot_cleaning/domain/repositories/hotspot_cleaning_repository.dart';
import '../../features/hotspot_cleaning/domain/usecases/hotspot_cleaning_usecases.dart';
import '../../features/hotspot_cleaning/presentation/bloc/hotspot_cleaning_bloc.dart';
// Door to Door
import '../../features/door_to_door/data/datasources/door_to_door_datasource.dart';
import '../../features/door_to_door/data/repositories/door_to_door_repository_impl.dart';
import '../../features/door_to_door/domain/repositories/door_to_door_repository.dart';
import '../../features/door_to_door/domain/usecases/door_to_door_usecases.dart';
import '../../features/door_to_door/presentation/bloc/door_to_door_bloc.dart';
// Compost Operations
import '../../features/compost_operations/data/datasources/compost_operations_datasource.dart';
import '../../features/compost_operations/data/repositories/compost_operations_repository_impl.dart';
import '../../features/compost_operations/domain/repositories/compost_operations_repository.dart';
import '../../features/compost_operations/domain/usecases/compost_operations_usecases.dart';
import '../../features/compost_operations/presentation/bloc/compost_operations_bloc.dart';
// MCC Operations
import '../../features/mcc_operations/data/datasources/mcc_operations_datasource.dart';
import '../../features/mcc_operations/data/repositories/mcc_operations_repository_impl.dart';
import '../../features/mcc_operations/domain/repositories/mcc_operations_repository.dart';
import '../../features/mcc_operations/domain/usecases/mcc_operations_usecases.dart';
import '../../features/mcc_operations/presentation/bloc/mcc_operations_bloc.dart';
// MCC Inspections
import '../../features/mcc_operations/data/datasources/mcc_inspections_datasource.dart';
import '../../features/mcc_operations/data/repositories/mcc_inspections_repository_impl.dart';
import '../../features/mcc_operations/domain/repositories/mcc_inspections_repository.dart';
import '../../features/mcc_operations/domain/usecases/mcc_inspections_usecases.dart';
import '../../features/mcc_operations/presentation/bloc/mcc_inspections_bloc.dart';
// PWMU Operations
import '../../features/pwmu_operations/data/datasources/pwmu_operations_datasource.dart';
import '../../features/pwmu_operations/data/repositories/pwmu_operations_repository_impl.dart';
import '../../features/pwmu_operations/domain/repositories/pwmu_operations_repository.dart';
import '../../features/pwmu_operations/domain/usecases/pwmu_operations_usecases.dart';
import '../../features/pwmu_operations/presentation/bloc/pwmu_operations_bloc.dart';
// PWMU Inspections
import '../../features/pwmu_operations/data/datasources/pwmu_inspections_datasource.dart';
import '../../features/pwmu_operations/data/repositories/pwmu_inspections_repository_impl.dart';
import '../../features/pwmu_operations/domain/repositories/pwmu_inspections_repository.dart';
import '../../features/pwmu_operations/domain/usecases/pwmu_inspections_usecases.dart';
import '../../features/pwmu_operations/presentation/bloc/pwmu_inspections_bloc.dart';
// Segregation Shed Operations
import '../../features/segregation_shed/data/datasources/segregation_shed_datasource.dart';
import '../../features/segregation_shed/data/repositories/segregation_shed_repository_impl.dart';
import '../../features/segregation_shed/domain/repositories/segregation_shed_repository.dart';
import '../../features/segregation_shed/domain/usecases/segregation_shed_usecases.dart';
import '../../features/segregation_shed/presentation/bloc/segregation_shed_bloc.dart';
// Pit Master
import '../../features/pit_master/data/datasources/pit_master_datasource.dart';
import '../../features/pit_master/data/repositories/pit_master_repository_impl.dart';
import '../../features/pit_master/domain/repositories/pit_master_repository.dart';
import '../../features/pit_master/domain/usecases/pit_master_usecases.dart';
import '../../features/pit_master/presentation/bloc/pit_master_bloc.dart';
// Vermicompost Operations
import '../../features/vermicompost_operations/data/datasources/vermicompost_operations_datasource.dart';
import '../../features/vermicompost_operations/data/repositories/vermicompost_operations_repository_impl.dart';
import '../../features/vermicompost_operations/domain/repositories/vermicompost_operations_repository.dart';
import '../../features/vermicompost_operations/domain/usecases/vermicompost_operations_usecases.dart';
import '../../features/vermicompost_operations/presentation/bloc/vermicompost_operations_bloc.dart';
// Vermicompost Inspections
import '../../features/vermicompost_operations/data/datasources/vermicompost_inspections_datasource.dart';
import '../../features/vermicompost_operations/data/repositories/vermicompost_inspections_repository_impl.dart';
import '../../features/vermicompost_operations/domain/repositories/vermicompost_inspections_repository.dart';
import '../../features/vermicompost_operations/domain/usecases/vermicompost_inspections_usecases.dart';
import '../../features/vermicompost_operations/presentation/bloc/vermicompost_inspections_bloc.dart';

import '../localization/language_bloc/language_bloc.dart';
import '../network/api_service.dart';
import '../storage/hive_storage_service.dart';
import '../storage/offline_sync_service.dart';
import '../theme/theme_bloc/theme_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // -------------------------------------------------------------
  // External & Local Storage
  // -------------------------------------------------------------
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  final hiveStorageService = HiveStorageService();
  await hiveStorageService.init();
  sl.registerLazySingleton<HiveStorageService>(() => hiveStorageService);

  sl.registerLazySingleton<ApiService>(
    () => HttpApiService(sharedPreferences: sl()),
  );

  final offlineSyncService = OfflineSyncService(apiService: sl());
  await offlineSyncService.init();
  sl.registerLazySingleton<OfflineSyncService>(() => offlineSyncService);

  // -------------------------------------------------------------
  // Core Blocs
  // -------------------------------------------------------------
  sl.registerLazySingleton<LanguageBloc>(() => LanguageBloc());
  sl.registerLazySingleton<ThemeBloc>(() => ThemeBloc(prefs: sl()));

  // -------------------------------------------------------------
  // Feature: Config (Master Data & Hive Local Cache)
  // -------------------------------------------------------------
  sl.registerLazySingleton<ConfigRepository>(
    () => ConfigRepositoryImpl(apiService: sl(), hiveStorageService: sl()),
  );
  sl.registerFactory(() => ConfigBloc(configRepository: sl()));

  // -------------------------------------------------------------
  // Feature: Auth
  // -------------------------------------------------------------
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiService: sl(), sharedPreferences: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(sl()));
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      logoutUseCase: sl(),
      getCurrentUserUseCase: sl(),
      updateProfileUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Dashboard
  // -------------------------------------------------------------
  sl.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
    ),
  );
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetAreasProgressUseCase(sl()));
  sl.registerLazySingleton(() => RecordCollectionUseCase(sl()));
  sl.registerFactory(
    () => DashboardBloc(
      getAreasProgressUseCase: sl(),
      recordCollectionUseCase: sl(),
      dashboardRepository: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Vehicle Driver
  // -------------------------------------------------------------
  sl.registerLazySingleton<VehicleDriverDataSource>(
    () =>
        VehicleDriverDataSourceImpl(apiService: sl(), sharedPreferences: sl()),
  );
  sl.registerLazySingleton<VehicleDriverRepository>(
    () => VehicleDriverRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => RegisterVehicleDriverUseCase(sl()));
  sl.registerLazySingleton(() => GetRegisteredVehiclesUseCase(sl()));
  sl.registerFactory(
    () => VehicleDriverBloc(
      registerVehicleDriverUseCase: sl(),
      getRegisteredVehiclesUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Waste Receipts
  // -------------------------------------------------------------
  sl.registerLazySingleton<WasteReceiptDataSource>(
    () => WasteReceiptDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
      offlineSyncService: sl(),
    ),
  );
  sl.registerLazySingleton<WasteReceiptRepository>(
    () => WasteReceiptRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetWasteReceiptsUseCase(sl()));
  sl.registerLazySingleton(() => AddWasteReceiptUseCase(sl()));
  sl.registerLazySingleton(() => DeleteWasteReceiptUseCase(sl()));
  sl.registerFactory(
    () => WasteReceiptBloc(
      getWasteReceiptsUseCase: sl(),
      addWasteReceiptUseCase: sl(),
      deleteWasteReceiptUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: CSC (Community Sanitary Complex)
  // -------------------------------------------------------------
  sl.registerLazySingleton<CscDataSource>(
    () => CscDataSourceImpl(
      apiService: sl(),
      offlineSyncService: sl(),
    ),
  );
  sl.registerLazySingleton<CscRepository>(
    () => CscRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetCscListUseCase(sl()));
  sl.registerLazySingleton(() => CreateCscUseCase(sl()));
  sl.registerLazySingleton(() => CreateCscInspectionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCscInspectionUseCase(sl()));
  sl.registerLazySingleton(() => GetCscInspectionsUseCase(sl()));
  sl.registerFactory(
    () => CscBloc(
      getCscListUseCase: sl(),
      createCscUseCase: sl(),
      createCscInspectionUseCase: sl(),
      updateCscInspectionUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Hotspot Cleaning
  // -------------------------------------------------------------
  sl.registerLazySingleton<HotspotCleaningDataSource>(
    () => HotspotCleaningDataSourceImpl(
      apiService: sl(),
      offlineSyncService: sl(),
    ),
  );
  sl.registerLazySingleton<HotspotCleaningRepository>(
    () => HotspotCleaningRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetHotspotCleaningsUseCase(sl()));
  sl.registerLazySingleton(() => CreateHotspotCleaningUseCase(sl()));
  sl.registerLazySingleton(() => UpdateHotspotCleaningUseCase(sl()));
  sl.registerLazySingleton(() => GetHotspotInspectionsUseCase(sl()));
  sl.registerLazySingleton(() => GetHotspotInspectionFormDataUseCase(sl()));
  sl.registerLazySingleton(() => CreateHotspotInspectionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateHotspotInspectionUseCase(sl()));
  sl.registerFactory(
    () => HotspotCleaningBloc(
      getHotspotCleaningsUseCase: sl(),
      createHotspotCleaningUseCase: sl(),
      updateHotspotCleaningUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Door to Door Collections
  // -------------------------------------------------------------
  sl.registerLazySingleton<DoorToDoorDataSource>(
    () => DoorToDoorDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
      offlineSyncService: sl(),
    ),
  );
  sl.registerLazySingleton<DoorToDoorRepository>(
    () => DoorToDoorRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetDoorToDoorCollectionsUseCase(sl()));
  sl.registerLazySingleton(() => GetHabitationsUseCase(sl()));
  sl.registerLazySingleton(() => GetStreetsUseCase(sl()));
  sl.registerLazySingleton(() => GetDoorToDoorVehiclesUseCase(sl()));
  sl.registerLazySingleton(() => GetCompostUnitOperationsUseCase(sl()));
  sl.registerLazySingleton(() => CreateDoorToDoorCollectionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateDoorToDoorCollectionUseCase(sl()));
  sl.registerLazySingleton(() => GetDoorToDoorInspectionsUseCase(sl()));
  sl.registerLazySingleton(() => GetDoorToDoorInspectionEditDataUseCase(sl()));
  sl.registerLazySingleton(() => SubmitDoorToDoorInspectionUseCase(sl()));
  sl.registerFactory(
    () => DoorToDoorBloc(
      getDoorToDoorCollectionsUseCase: sl(),
      createDoorToDoorCollectionUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Compost Operations
  // -------------------------------------------------------------
  sl.registerLazySingleton<CompostOperationsDataSource>(
    () => CompostOperationsDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
    ),
  );
  sl.registerLazySingleton<CompostOperationsRepository>(
    () => CompostOperationsRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetCompostOperationsUseCase(sl()));
  sl.registerLazySingleton(() => GetCompostCreateFormDataUseCase(sl()));
  sl.registerLazySingleton(() => GetProcessingUnitsByDistrictUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCompostOperationUseCase(sl()));
  sl.registerLazySingleton(() => DeleteCompostOperationUseCase(sl()));
  sl.registerLazySingleton(() => GetCompostUnitInspectionsUseCase(sl()));
  sl.registerLazySingleton(() => SubmitCompostUnitInspectionUseCase(sl()));
  sl.registerFactory(
    () => CompostOperationsBloc(
      getCompostOperationsUseCase: sl(),
      deleteCompostOperationUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: MCC Operations
  // -------------------------------------------------------------
  sl.registerLazySingleton<MccOperationsDataSource>(
    () => MccOperationsDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
    ),
  );
  sl.registerLazySingleton<MccOperationsRepository>(
    () => MccOperationsRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetMccOperationsUseCase(sl()));
  sl.registerLazySingleton(() => CreateMccOperationUseCase(sl()));
  sl.registerLazySingleton(() => ConfirmMccReceiptUseCase(sl()));
  sl.registerFactory(
    () => MccOperationsBloc(
      getMccOperationsUseCase: sl(),
      createMccOperationUseCase: sl(),
      confirmMccReceiptUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: PWMU Operations
  // -------------------------------------------------------------
  sl.registerLazySingleton<PwmuOperationsDataSource>(
    () => PwmuOperationsDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
    ),
  );
  sl.registerLazySingleton<PwmuOperationsRepository>(
    () => PwmuOperationsRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetPwmuOperationsUseCase(sl()));
  sl.registerLazySingleton(() => GetPwmuFormDataUseCase(sl()));
  sl.registerLazySingleton(() => GetPwmuEditDataUseCase(sl()));
  sl.registerLazySingleton(() => CreatePwmuOperationUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePwmuOperationUseCase(sl()));
  sl.registerLazySingleton(() => DeletePwmuOperationUseCase(sl()));
  sl.registerFactory(
    () => PwmuOperationsBloc(
      getPwmuOperationsUseCase: sl(),
      updatePwmuOperationUseCase: sl(),
      deletePwmuOperationUseCase: sl(),
      createPwmuOperationUseCase: sl(),
      getPwmuFormDataUseCase: sl(),
      getPwmuEditDataUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: PWMU Inspections
  // -------------------------------------------------------------
  sl.registerLazySingleton<PwmuInspectionsDataSource>(
    () => PwmuInspectionsDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
    ),
  );
  sl.registerLazySingleton<PwmuInspectionsRepository>(
    () => PwmuInspectionsRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetPwmuInspectionsUseCase(sl()));
  sl.registerLazySingleton(() => GetPwmuInspectionFormDataUseCase(sl()));
  sl.registerLazySingleton(() => GetPwmuInspectionEditDataUseCase(sl()));
  sl.registerLazySingleton(() => CreatePwmuInspectionUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePwmuInspectionUseCase(sl()));
  sl.registerLazySingleton(() => DeletePwmuInspectionUseCase(sl()));
  sl.registerFactory(
    () => PwmuInspectionsBloc(
      getPwmuInspections: sl(),
      getPwmuInspectionFormData: sl(),
      createPwmuInspection: sl(),
      updatePwmuInspection: sl(),
      deletePwmuInspection: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Segregation Shed Operations
  // -------------------------------------------------------------
  sl.registerLazySingleton<SegregationShedDataSource>(
    () => SegregationShedDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
    ),
  );
  sl.registerLazySingleton<SegregationShedRepository>(
    () => SegregationShedRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetSegregationShedOperationsUseCase(sl()));
  sl.registerLazySingleton(() => GetSegregationShedFormDataUseCase(sl()));
  sl.registerLazySingleton(() => CreateSegregationShedOperationUseCase(sl()));
  sl.registerLazySingleton(() => UpdateSegregationShedOperationUseCase(sl()));
  sl.registerLazySingleton(() => DeleteSegregationShedOperationUseCase(sl()));
  sl.registerLazySingleton(() => GetSegregationShedInspectionsUseCase(sl()));
  sl.registerLazySingleton(() => SubmitSegregationShedInspectionUseCase(sl()));
  sl.registerFactory(
    () => SegregationShedBloc(
      getSegregationShedOperationsUseCase: sl(),
      getSegregationShedFormDataUseCase: sl(),
      createSegregationShedOperationUseCase: sl(),
      updateSegregationShedOperationUseCase: sl(),
      deleteSegregationShedOperationUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Pit Master
  // -------------------------------------------------------------
  sl.registerLazySingleton<PitMasterDataSource>(
    () => PitMasterDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
    ),
  );
  sl.registerLazySingleton<PitMasterRepository>(
    () => PitMasterRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetPitsUseCase(sl()));
  sl.registerLazySingleton(() => GetPitDetailUseCase(sl()));
  sl.registerFactory(
    () => PitMasterBloc(
      getPitsUseCase: sl(),
      getPitDetailUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Vermicompost Operations
  // -------------------------------------------------------------
  sl.registerLazySingleton<VermicompostOperationsDataSource>(
    () => VermicompostOperationsDataSourceImpl(apiService: sl()),
  );
  sl.registerLazySingleton<VermicompostOperationsRepository>(
    () => VermicompostOperationsRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetVermicompostOperationsUseCase(sl()));
  sl.registerLazySingleton(() => GetVermicompostCreateFormDataUseCase(sl()));
  sl.registerLazySingleton(() => CreateVermicompostOperationUseCase(sl()));
  sl.registerLazySingleton(() => UpdateVermicompostOperationUseCase(sl()));
  sl.registerLazySingleton(() => ConfirmVermicompostTransferUseCase(sl()));
  sl.registerFactory(
    () => VermicompostOperationsBloc(
      getOperationsUseCase: sl(),
      getCreateFormDataUseCase: sl(),
      createOperationUseCase: sl(),
      updateOperationUseCase: sl(),
      confirmTransferUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Vermicompost Inspections
  // -------------------------------------------------------------
  sl.registerLazySingleton<VermicompostInspectionsDataSource>(
    () => VermicompostInspectionsDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
    ),
  );
  sl.registerLazySingleton<VermicompostInspectionsRepository>(
    () => VermicompostInspectionsRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetVermicompostInspectionsUseCase(sl()));
  sl.registerLazySingleton(
    () => GetVermicompostInspectionFormDataUseCase(sl()),
  );
  sl.registerLazySingleton(
    () => GetVermicompostInspectionEditDataUseCase(sl()),
  );
  sl.registerLazySingleton(() => CreateVermicompostInspectionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateVermicompostInspectionUseCase(sl()));
  sl.registerLazySingleton(() => DeleteVermicompostInspectionUseCase(sl()));
  sl.registerFactory(
    () => VermicompostInspectionsBloc(
      getVermicompostInspections: sl(),
      getVermicompostInspectionFormData: sl(),
      createVermicompostInspection: sl(),
      updateVermicompostInspection: sl(),
      deleteVermicompostInspection: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: MCC Inspections
  // -------------------------------------------------------------
  sl.registerLazySingleton<MccInspectionsDataSource>(
    () => MccInspectionsDataSourceImpl(
      apiService: sl(),
      sharedPreferences: sl(),
    ),
  );
  sl.registerLazySingleton<MccInspectionsRepository>(
    () => MccInspectionsRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetMccInspectionsUseCase(sl()));
  sl.registerLazySingleton(() => GetMccInspectionFormDataUseCase(sl()));
  sl.registerLazySingleton(() => GetMccInspectionEditDataUseCase(sl()));
  sl.registerLazySingleton(() => CreateMccInspectionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMccInspectionUseCase(sl()));
  sl.registerLazySingleton(() => DeleteMccInspectionUseCase(sl()));
  sl.registerFactory(
    () => MccInspectionsBloc(
      getInspectionsUseCase: sl(),
      createInspectionUseCase: sl(),
      updateInspectionUseCase: sl(),
      deleteInspectionUseCase: sl(),
    ),
  );

  // -------------------------------------------------------------
  // Feature: Dumpsites & Cleanings
  // -------------------------------------------------------------
  sl.registerLazySingleton<DumpsiteDataSource>(
    () => DumpsiteDataSourceImpl(apiService: sl()),
  );
  sl.registerLazySingleton<DumpsiteRepository>(
    () => DumpsiteRepositoryImpl(dataSource: sl()),
  );
  sl.registerLazySingleton(() => GetDumpsiteCleaningsUseCase(sl()));
  sl.registerLazySingleton(() => GetDumpsitesUseCase(sl()));
  sl.registerLazySingleton(() => CreateDumpsiteCleaningUseCase(sl()));
  sl.registerLazySingleton(() => UpdateDumpsiteCleaningUseCase(sl()));
  sl.registerLazySingleton(() => GetDumpsiteInspectionsUseCase(sl()));
  sl.registerLazySingleton(() => CreateDumpsiteInspectionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateDumpsiteInspectionUseCase(sl()));
  sl.registerFactory(
    () => DumpsiteBloc(
      getDumpsiteCleaningsUseCase: sl(),
      getDumpsitesUseCase: sl(),
      createDumpsiteCleaningUseCase: sl(),
      updateDumpsiteCleaningUseCase: sl(),
      getDumpsiteInspectionsUseCase: sl(),
      createDumpsiteInspectionUseCase: sl(),
      updateDumpsiteInspectionUseCase: sl(),
    ),
  );

  // Feature: Attendance
  sl.registerLazySingleton<AttendanceDataSource>(
    () => AttendanceDataSourceImpl(apiService: sl()),
  );
  sl.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(dataSource: sl()),
  );
  sl.registerFactory(
    () => AttendanceBloc(repository: sl()),
  );

  // Feature: Bonus Points
  sl.registerLazySingleton<PointsDataSource>(
    () => PointsDataSourceImpl(apiService: sl()),
  );
  sl.registerLazySingleton<PointsRepository>(
    () => PointsRepositoryImpl(dataSource: sl()),
  );
  sl.registerFactory(
    () => PointsBloc(repository: sl()),
  );
}
