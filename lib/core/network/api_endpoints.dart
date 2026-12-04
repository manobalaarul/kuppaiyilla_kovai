class ApiEndpoints {
  static const String baseUrl = 'https://kuppaiyillakovai.com/api';
  static const String apiKey =
      'sa1bg8NXsDgacRq521wqj580FNdyj1RFgJ41cN1R2ZAsZytm52iRpq2t96VrsuwG';

  static const String login = '/login';
  static const String profile = '/profile';
  static const String dashboard = '/dashboard';
  static const String logout = '/logout';
  static const String config = '/config';

  // Cascading Location Endpoints
  static String blocks(String districtCode) => '/blocks/$districtCode';
  static String panchayats(String blockCode) => '/panchayats/$blockCode';
  static String habitations(dynamic panchayatId) =>
      '/get-habitations/$panchayatId';
  static String streets(String habitationCode) =>
      '/get-streets/$habitationCode';

  // Processing & Dependent Unit Endpoints
  static const String processingUnits = '/processing-units';
  static const String unitsMcc = '/units/mcc';
  static const String unitsCompost = '/units/compost';
  static const String unitsShed = '/units/shed';
  static const String unitsPwmu = '/units/pwmu';

  // Dependent Unit Endpoints by District Code
  static String mccUnits(String districtCode) => '/mcc-units/$districtCode';
  static String pwmuUnits(String districtCode) => '/pwmu-units/$districtCode';
  static String segregationUnits(String districtCode) =>
      '/segregation-units/$districtCode';
  static String vermicompostUnits(String districtCode) =>
      '/vermicompost-units/$districtCode';
  static String otherUnits(String districtCode) => '/other-units/$districtCode';

  // Waste Receipt Endpoints
  static const String wasteReceipt = '/waste-receipt';

  // Door to Door Collection Endpoints
  static const String doorToDoor = '/door-to-door';
  static const String doorToDoorCreate = '/door-to-door/create';
  static String doorToDoorUpdate(dynamic id) => '/door-to-door/$id';
  static String doorToDoorEdit(dynamic id) => '/door-to-door/$id/edit';
  static const String doorToDoorVehicles = '/door-to-door/vehicles';
  static const String doorToDoorInspections = '/door-to-door/inspections';
  static String doorToDoorInspectionEdit(dynamic id) =>
      '/door-to-door/inspections/$id/edit';
  static String doorToDoorInspectionSubmit(dynamic id) =>
      '/door-to-door/inspections';
  static String doorToDoorInspectionUpdate(dynamic id) =>
      '/door-to-door/inspections/$id';

  // Compost Unit Operation Endpoints
  static const String compostUnitOperations = '/compost-unit-operations';
  static const String compostUnitOperationsCreate =
      '/compost-unit-operations/create';
  static String compostUnitOperationUpdate(dynamic id) =>
      '/compost-unit-operations/$id';
  static String compostUnitOperationDelete(dynamic id) =>
      '/compost-unit-operations/$id';
  static const String compostUnitInspections =
      '/compost-unit-operations/inspections';
  static const String compostUnitInspectionCreate =
      '/compost-unit-operations/inspections/create';
  static String compostUnitInspectionEdit(dynamic id) =>
      '/compost-unit-operations/inspections/$id/edit';

  // MCC Unit Operation Endpoints
  static const String mccUnitOperations = '/mcc-unit-operations';
  static const String mccUnitOperationsCreate = '/mcc-unit-operations/create';
  static String mccConfirmReceipt(dynamic id) =>
      '/mcc-unit-operations/confirm-receipt/$id';

  // MCC Unit Inspection Endpoints
  static const String mccUnitInspections = '/mcc-units/inspections';
  static const String mccUnitInspectionsCreate = '/mcc-units/inspections/create';
  static String mccUnitInspectionEdit(dynamic id) =>
      '/mcc-units/inspections/$id/edit';
  static String mccUnitInspectionUpdate(dynamic id) =>
      '/mcc-units/inspections/$id';
  static String mccUnitInspectionDelete(dynamic id) =>
      '/mcc-units/inspections/$id';

  // Vermicompost Unit Operation Endpoints
  static const String vermicompostUnitOperations =
      '/vermicompost-unit-operations';
  static const String vermicompostUnitOperationsCreate =
      '/vermicompost-unit-operations/create';
  static String vermicompostUnitOperationEdit(dynamic id) =>
      '/vermicompost-unit-operations/$id/edit';
  static String vermicompostUnitOperationUpdate(dynamic id) =>
      '/vermicompost-unit-operations/$id';
  static String vermicompostUnitOperationDelete(dynamic id) =>
      '/vermicompost-unit-operations/$id';
  static String vermicompostConfirmTransfer(dynamic id) =>
      '/vermicompost-unit-operations/confirm-receipt/$id';
  static String vermicompostConfirmReceipt(dynamic id) =>
      '/vermicompost-unit-operations/confirm-receipt/$id';

  // Vermicompost Unit Inspection Endpoints
  static const String vermicompostUnitInspections =
      '/vermicompost-units/inspections';
  static const String vermicompostUnitInspectionsCreate =
      '/vermicompost-units/inspections/create';
  static String vermicompostUnitInspectionEdit(dynamic id) =>
      '/vermicompost-units/inspections/$id/edit';
  static String vermicompostUnitInspectionUpdate(dynamic id) =>
      '/vermicompost-units/inspections/$id';
  static String vermicompostUnitInspectionDelete(dynamic id) =>
      '/vermicompost-units/inspections/$id';

  // Pit Master Endpoints
  static const String pitMaster = '/pit/pit-master';
  static String pitMasterDetail(dynamic id) => '/pit/pit-master/$id';

  // Vermicompost Pit Master Endpoints (used for Segregation Shed Vermicompost Transfers)
  static const String vermicompostPitMaster = '/vermicompost-pit/pit-master';
  static String vermicompostPitMasterDetail(dynamic id) =>
      '/vermicompost-pit/pit-master/$id';

  // Community Sanitary Complex (CSC) Endpoints
  static const String csc = '/csc';
  static const String cscCreate = '/csc/create';
  static const String cscInspections = '/csc/inspections';
  static const String cscInspectionCreate = '/csc/inspections/create';

  // PWMU Unit Operations Endpoints
  static const String pwmuUnitOperations = '/pwmu-unit-operations';
  static const String pwmuUnitOperationsCreate = '/pwmu-unit-operations/create';
  static String pwmuUnitOperationEdit(dynamic id) =>
      '/pwmu-unit-operations/$id/edit';
  static String pwmuUnitOperationUpdate(dynamic id) =>
      '/pwmu-unit-operations/$id';
  static String pwmuUnitOperationDelete(dynamic id) =>
      '/pwmu-unit-operations/$id';

  // PWMU Unit Inspection Endpoints
  static const String pwmuUnitInspections = '/pwmu-units/inspections';
  static const String pwmuUnitInspectionsCreate =
      '/pwmu-units/inspections/create';
  static String pwmuUnitInspectionEdit(dynamic id) =>
      '/pwmu-units/inspections/$id/edit';
  static String pwmuUnitInspectionUpdate(dynamic id) =>
      '/pwmu-units/inspections/$id';
  static String pwmuUnitInspectionDelete(dynamic id) =>
      '/pwmu-units/inspections/$id';

  // SCSH / Segregation Shed Unit Operations Endpoints
  static const String scshUnitOperations = '/segregation-shed-unit-operations';
  static const String segregationShedUnitOperations =
      '/segregation-shed-unit-operations';
  static const String segregationShedUnitOperationsCreate =
      '/segregation-shed-unit-operations/create';
  static const String segregationShedUnits = '/segregation-shed-units';
  static String segregationShedUnitOperationEdit(dynamic id) =>
      '/segregation-shed-unit-operations/$id/edit';
  static String scshUnitOperationUpdate(dynamic id) =>
      '/segregation-shed-unit-operations/$id';
  static String scshUnitOperationDelete(dynamic id) =>
      '/segregation-shed-unit-operations/$id';
  static String segregationShedUnitOperationUpdate(dynamic id) =>
      '/segregation-shed-unit-operations/$id';
  static String segregationShedUnitOperationDelete(dynamic id) =>
      '/segregation-shed-unit-operations/$id';

  // Segregation Shed Unit Inspection Endpoints
  static const String segregationShedUnitInspections =
      '/segregation-shed-units/inspections';
  static const String segregationShedUnitInspectionCreate =
      '/segregation-shed-units/inspections/create';
  static String segregationShedUnitInspectionEdit(dynamic id) =>
      '/segregation-shed-units/inspections/$id/edit';
  static String segregationShedUnitInspectionUpdate(dynamic id) =>
      '/segregation-shed-units/inspections/$id';

  // Hotspot Cleaning Endpoints
  static const String hotspotCleaning = '/cleaning-details';
  static const String hotspotCleaningLegacy = '/hotspot-cleaning';
  static const String hotspotCleaningCreate = '/cleaning-details/create';
  static String hotspotCleaningUpdate(dynamic id) => '/cleaning-details/$id';

  // Hotspot Inspection Endpoints
  static const String hotspotInspections = '/hotspots/inspections';
  static const String hotspotInspectionCreate = '/hotspots/inspections/create';
  static String hotspotInspectionEdit(dynamic id) =>
      '/hotspots/inspections/$id/edit';
  static String hotspotInspectionUpdate(dynamic id) =>
      '/hotspots/inspections/$id';

  // Dumpsite Cleanings & Inspections
  static const String dumpsites = '/dumpsites';
  static const String dumpsiteCleanings = '/dumpsite-cleanings';
  static const String dumpsiteCleaningsCreate = '/dumpsite-cleanings/create';
  static String dumpsiteCleaningUpdate(dynamic id) => '/dumpsite-cleanings/$id';
  static String dumpsiteCleaningEdit(dynamic id) => '/dumpsite-cleanings/$id/edit';

  static const String dumpsiteInspections = '/dumpsite-inspections';
  static const String dumpsitesInspections = '/dumpsites/inspections';
  static const String dumpsiteInspectionCreate = '/dumpsite-inspections/create';
  static String dumpsiteInspectionUpdate(dynamic id) => '/dumpsite-inspections/$id';
  static String dumpsiteInspectionEdit(dynamic id) => '/dumpsite-inspections/$id/edit';

  // Attendance
  static const String attendanceToday = '/attendance/today';
  static const String attendanceUsers = '/attendance/users';
  static const String attendanceCreate = '/attendance/create';

  // Bonus Points
  static const String pointsToday = '/points/today';
  static const String pointsAdd = '/points/add';
  static const String pointsSummary = '/points/summary';
  static const String pointsHistory = '/points/history';
  static String pointDetail(dynamic id) => '/points/$id';

  // Community Sanitary Complex (CSC) Endpoints

  // Legacy/Local features
  static const String currentUser = '/profile';
  static const String areasProgress = '/dashboard/areas-progress';
  static const String uploadProgress = '/dashboard/upload-progress';
  static const String vehicleRegister = '/vehicles/register';
  static const String wasteReceipts = '/receipts';
}
