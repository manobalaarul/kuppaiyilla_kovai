import 'package:flutter/material.dart';

import '../theme/app_color_scheme.dart';

enum AppLanguage {
  english('en', 'English'),
  tamil('ta', 'தமிழ்');

  final String code;
  final String label;
  const AppLanguage(this.code, this.label);
}

class AppStrings {
  final AppLanguage language;

  AppStrings(this.language);

  bool get isTamil => language == AppLanguage.tamil;

  // General & Headers
  String get appName => isTamil ? 'குப்பையில்லா - கோவை' : 'Kuppaiyilla Kovai';
  String get portalName =>
      isTamil ? 'குப்பையில்லா - கோவை' : 'Kuppaiyilla Kovai';
  String get corporationName => isTamil
      ? 'ஊரக வளர்ச்சி மற்றும் ஊராட்சித் துறை'
      : 'Rural Development & PR Department';
  String get developerCredit => 'Developed by PB Twins Digitech';

  // Login
  String get welcomeBack => isTamil ? 'மீண்டும் வருக' : 'Welcome back';
  String get login => isTamil ? 'உள்நுழை' : 'Login';
  String get username => isTamil ? 'பயனர் பெயர்' : 'Username';
  String get password => isTamil ? 'கடவுச்சொல்' : 'Password';
  String get loginButton => isTamil ? 'உள்நுழையவும்' : 'Login';
  String get invalidCredentials => isTamil
      ? 'பயனர் பெயர் அல்லது கடவுச்சொல் தவறானது'
      : 'Invalid username or password';

  // Navigation Tabs
  String get tabDashboard => isTamil ? 'முகப்பு' : 'Kuppaiyilla Kovai';
  String get tabAreas => isTamil ? 'பகுதிகள்' : 'Areas';
  String get tabReports => isTamil ? 'அறிக்கைகள்' : 'Reports';
  String get tabProfile => isTamil ? 'சுயவிவரம்' : 'Profile';
  String get tabReceipts => isTamil ? 'ரசீதுகள்' : 'Receipts';

  // Vehicle Flow (Step 1 & 2)
  String get vehicleDetailsTitle =>
      isTamil ? 'வாகன விவரங்கள்' : 'Vehicle details';
  String get driverDetailsTitle =>
      isTamil ? 'ஓட்டுநர் விவரங்கள்' : 'Driver details';
  String get step1Of2 => isTamil ? 'படி 1 / 2' : 'Step 1 of 2';
  String get step2Of2 => isTamil ? 'படி 2 / 2' : 'Step 2 of 2';
  String get vehicleType => isTamil ? 'வாகன வகை' : 'Vehicle type';
  String get vehicleNumber => isTamil ? 'வாகன எண்' : 'Vehicle number';
  String get capacityKg => isTamil ? 'கொள்ளளவு (கிலோ)' : 'Capacity (kg)';
  String get continueBtn => isTamil ? 'தொடரவும்' : 'Continue';
  String get driverName => isTamil ? 'ஓட்டுநர் பெயர்' : 'Driver name';
  String get phoneNumber => isTamil ? 'தொலைபேசி எண்' : 'Phone number';
  String get submitBtn => isTamil ? 'சமர்ப்பிக்கவும்' : 'Submit';
  String get completed => isTamil ? 'முடிந்தது' : 'Completed';
  String get inProgress => isTamil ? 'பணியில்' : 'In Progress';
  String get pleaseFillAllFields => isTamil
      ? 'தயவுசெய்து அனைத்து விவரங்களையும் நிரப்பவும்'
      : 'Please fill all required fields';

  // Dashboard
  String get todaysCollection =>
      isTamil ? 'இன்றைய சேகரிப்பு' : "Today's Collection";
  String get kgTarget => isTamil ? 'கிலோ இலக்கு' : 'kg target';
  String get targetAchieved =>
      isTamil ? 'தினசரி இலக்கில் முடிந்தது' : 'of daily target achieved';
  String get totalAreas => isTamil ? 'மொத்த பகுதிகள்' : 'Total Areas';
  String get pending => isTamil ? 'நிலுவையில்' : 'Pending';
  String get totalKg => isTamil ? 'மொத்த கிலோ' : 'Total KG';
  String get areaWiseProgress =>
      isTamil ? 'பகுதி வாரியான முன்னேற்றம்' : 'Area-wise Progress';
  String get seeAll => isTamil ? 'அனைத்தும் காண்க' : 'See all';
  String get uploadCleaningProgress =>
      isTamil ? 'கழிவு சேகரிப்பு பதிவேற்றம்' : 'Upload Cleaning Progress';
  String get selectArea => isTamil ? 'பகுதியை தேர்வு செய்க' : 'Select Area';
  String get wasteCollectedKg =>
      isTamil ? 'சேகரிக்கப்பட்ட கழிவு (கிலோ)' : 'Waste Collected (kg)';
  String get attachPhotoProof =>
      isTamil ? 'புகைப்பட ஆதாரம் இணைக்க' : 'Attach Photo Proof';
  String get photoAttached =>
      isTamil ? 'புகைப்படம் இணைக்கப்பட்டது' : 'Photo Attached';
  String get progressUploadedSuccess => isTamil
      ? 'முன்னேற்றம் வெற்றிகரமாக பதிவேற்றப்பட்டது'
      : 'Progress uploaded successfully';

  // Areas
  String get allWards => isTamil ? 'அனைத்து வார்டுகள்' : 'All Wards';
  String get lowKg => isTamil ? 'குறைந்த அளவு' : 'Low KG';
  String get wardProgress => isTamil ? 'வார்டு முன்னேற்றம்' : 'Ward Progress';
  String get searchArea =>
      isTamil ? 'பகுதியைத் தேடுங்கள்...' : 'Search area or ward...';

  // Reports
  String get dailyReportSummary =>
      isTamil ? 'தினசரி அறிக்கை சுருக்கம்' : 'Daily Report Summary';
  String get areasCompleted =>
      isTamil ? 'பகுதிகள் நிறைவடைந்தன' : 'areas completed';
  String get dailyCollectionReport =>
      isTamil ? 'தினசரி சேகரிப்பு அறிக்கை' : 'Daily Collection Report';
  String get dailyReportSubtitle => isTamil
      ? 'இன்று, வாரம் மற்றும் மாத வாரியான கிலோ விவரம்'
      : 'View today, weekly, and monthly KG summary';
  String get wardComparison => isTamil ? 'வார்டு ஒப்பீடு' : 'Ward Comparison';
  String get wardComparisonSubtitle => isTamil
      ? 'நிறைவடைந்த மற்றும் நிலுவை வார்டுகள் ஒப்பீடு'
      : 'Compare completed and pending ward targets';
  String get exportPdf => isTamil ? 'PDF பதிவிறக்கம்' : 'Export PDF';
  String get exportPdfSubtitle => isTamil
      ? 'அதிகாரிகளுக்கான முன்னேற்ற அறிக்கை'
      : 'Download progress report for officers';
  String get photoProofReview =>
      isTamil ? 'புகைப்பட ஆய்வு' : 'Photo Proof Review';
  String get photoProofSubtitle => isTamil
      ? 'கள சரிபார்ப்பு படங்களைச் சரிபார்க்கவும்'
      : 'Check uploaded field verification images';
  String get topPerformingArea =>
      isTamil ? 'சிறந்த செயல்பாடுடைய பகுதி' : 'Top Performing Area';

  // Profile
  String get sanitationOfficer =>
      isTamil ? 'சுகாதார அதிகாரி' : 'Sanitation Officer';
  String get officerId =>
      isTamil ? 'அதிகாரி எண்: MCC-CBE-2024' : 'Officer ID: MCC-CBE-2024';
  String get bdoOffice =>
      isTamil ? 'காட்டாங்கொளத்தூர் பி.டி.ஓ' : 'Kattankulathur BDO';
  String get assignedAreas =>
      isTamil ? 'ஒதுக்கப்பட்ட பகுதிகள்' : 'Assigned Areas';
  String get completedAreas =>
      isTamil ? 'நிறைவடைந்த பகுதிகள்' : 'Completed Areas';
  String get languageSetting => isTamil ? 'மொழி (Language)' : 'Language';
  String get darkMode => isTamil ? 'இருண்ட பயன்முறை' : 'Dark Mode';
  String get colorSchemeSetting => isTamil ? 'வண்ண தீம்' : 'Color Scheme';

  String getThemeName(AppThemeColor theme) {
    if (isTamil) {
      switch (theme) {
        case AppThemeColor.skyBlue:
          return 'ஸ்கை ப்ளூ (Sky Blue)';
        case AppThemeColor.blue:
          return 'ப்ளூ (Blue)';
        case AppThemeColor.brownRed:
          return 'பிரவுன் / ரெட் (Brown / Red)';
        case AppThemeColor.maroon:
          return 'மெரூன் (Maroon)';
      }
    }
    return theme.label;
  }

  String get notifications => isTamil ? 'அறிவிப்புகள்' : 'Notifications';
  String get helpAndSupport =>
      isTamil ? 'உதவி மற்றும் ஆதரவு' : 'Help & Support';
  String get logout => isTamil ? 'வெளியேறு' : 'Logout';
  String get confirmLogout => isTamil
      ? 'நிச்சயமாக வெளியேற விரும்புகிறீர்களா?'
      : 'Are you sure you want to logout?';
  String get cancel => isTamil ? 'ரத்து' : 'Cancel';
  String get syncConfig =>
      isTamil ? 'முதன்மை தரவை புதுப்பிக்கவும்' : 'Refetch & Sync Config';
  String get configMasterData =>
      isTamil ? 'முதன்மை தரவு (Hive DB)' : 'Master Configuration (Hive DB)';
  String get lastSynced =>
      isTamil ? 'கடைசியாக புதுப்பிக்கப்பட்டது' : 'Last Synced';
  String get cachedMasters =>
      isTamil ? 'சேமிக்கப்பட்ட முதன்மை தரவு' : 'Cached Masters';

  // Waste Receipts (Kovai Trash Free Portal)
  String get wetWaste => isTamil ? 'ஈர கழிவு' : 'Wet Waste';
  String get dryWaste => isTamil ? 'உலர் கழிவு' : 'Dry Waste';
  String get addWasteReceipt =>
      isTamil ? 'கழிவு ரசீது சேர்க்க' : 'Add Waste Receipt';
  String get addWetReceipt =>
      isTamil ? 'ஈர கழிவு ரசீது சேர்க்க' : 'Add Wet Receipt';
  String get addDryReceipt =>
      isTamil ? 'உலர் கழிவு ரசீது சேர்க்க' : 'Add Dry Receipt';
  String get receiptDetails => isTamil ? 'ரசீது விவரங்கள்' : 'Receipt Details';
  String get districtName => isTamil ? 'மாவட்ட பெயர்' : 'District Name';
  String get blockName => isTamil ? 'வட்டார பெயர்' : 'Block Name';
  String get panchayatName => isTamil ? 'பஞ்சாயத்து பெயர்' : 'Panchayat Name';
  String get mccUnitId => isTamil ? 'MCC அலகு எண்' : 'MCC Unit ID';
  String get scshUnitId => isTamil ? 'SCSH அலகு எண்' : 'SCSH Unit ID';
  String get processingUnitId =>
      isTamil ? 'பதப்படுத்தும் அலகு எண்' : 'Processing Unit ID';
  String get qualityStatus => isTamil ? 'தர நிலை' : 'Quality Status';
  String get remarks => isTamil ? 'குறிப்புகள்' : 'Remarks';
  String get saveReceipt => isTamil ? 'ரசீதை சேமிக்கவும்' : 'Save Receipt';
  String get receiptSavedSuccess => isTamil
      ? 'ரசீது வெற்றிகரமாக சேமிக்கப்பட்டது'
      : 'Receipt saved successfully';
  String get filterReceipts =>
      isTamil ? 'ரசீதுகளை வடிகட்டு' : 'Filter Receipts';
  String get reset => isTamil ? 'மீட்டமை' : 'Reset';
  String get filter => isTamil ? 'வடிகட்டு' : 'Filter';

  // Community Sanitary Complex (CSC)
  String get cscTitle => cscListTitle;
  String get assignedVehicles =>
      isTamil ? 'வாகனங்கள் & ஓட்டுநர்கள்' : 'Vehicles & Drivers';
  String get cscMonitoring =>
      isTamil ? 'சமுதாய சுகாதார வளாகம்' : 'Community Sanitary Complex';
  String get cscShort => 'CSC';
  String get cscListTitle => isTamil ? 'சி.எஸ்.சி வளாகங்கள்' : 'CSC Monitoring';
  String get cscSubtitle => isTamil
      ? 'சமுதாய கழிப்பறை வளாக ஆய்வு மற்றும் நிலவரம்'
      : 'Sanitary complex inspection & maintenance log';
  String get addCscInspection => isTamil ? 'சி.எஸ்.சி சேர்க்க' : 'Add CSC';
  String get masterCsc => isTamil ? 'சி.எஸ்.சி அலகு' : 'CSC Master Unit';
  String get selectCscUnit =>
      isTamil ? 'சி.எஸ்.சி அலகைத் தேர்ந்தெடுக்கவும்' : 'Select CSC Unit';
  String get cscCode => isTamil ? 'சி.எஸ்.சி குறியீடு' : 'CSC Code';
  String get worker => isTamil ? 'பணியாளர்' : 'Assigned Worker';
  String get selectWorker =>
      isTamil ? 'பணியாளரைத் தேர்ந்தெடுக்கவும்' : 'Select Worker';
  String get selectUser =>
      isTamil ? 'பயனரைத் தேர்ந்தெடுக்கவும்' : 'Select User';
  String get inspectionDate =>
      isTamil ? 'சுத்தம்படுத்தும் தேதி' : 'Cleaning Date';
  String get latitude => isTamil ? 'அட்சரேகை (Latitude)' : 'Latitude';
  String get longitude => isTamil ? 'தீர்க்கரேகை (Longitude)' : 'Longitude';
  String get photoBefore =>
      isTamil ? 'ஆய்வுக்கு முன் புகைப்படம்' : 'Photo Before';
  String get photoAfter =>
      isTamil ? 'ஆய்வுக்குப் பின் புகைப்படம்' : 'Photo After';
  String get photoComplete =>
      isTamil ? 'நிறைவுப் புகைப்படம்' : 'Photo Complete';
  String get takePhoto => isTamil ? 'புகைப்படம் எடு' : 'Take Photo';
  String get chooseFromGallery =>
      isTamil ? 'கேலரியில் இருந்து தேர்வு செய்' : 'Choose from Gallery';
  String get removePhoto => isTamil ? 'நீக்கு' : 'Remove';
  String get changePhoto => isTamil ? 'மாற்று' : 'Change';
  String get statusActive => isTamil ? 'செயலில்' : 'Active';
  String get statusInactive => isTamil ? 'செயலற்ற' : 'Inactive';
  String get activeStatus => isTamil ? 'செயல் நிலை' : 'Active Status';
  String get cscCreatedSuccess => isTamil
      ? 'சி.எஸ்.சி ஆய்வு வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது'
      : 'CSC inspection recorded successfully';
  String get uploadingCscData => isTamil
      ? 'ஆய்வு மற்றும் புகைப்படங்கள் பதிவேற்றப்படுகின்றன...'
      : 'Uploading inspection details & photos...';
  String get inchargeName => isTamil ? 'பொறுப்பாளர்' : 'Incharge';
  String get inchargePhone =>
      isTamil ? 'பொறுப்பாளர் தொலைபேசி' : 'Incharge Phone';
  String get noCscRecords => isTamil
      ? 'பதிவு செய்யப்பட்ட சி.எஸ்.சி ஆய்வுகள் இல்லை'
      : 'No CSC inspections found';

  // Hotspot Cleaning
  String get hotspotCleaning =>
      isTamil ? 'ஹாட்ஸ்பாட் தூய்மை பணி' : 'Hotspot Cleaning';
  String get addHotspotCleaning =>
      isTamil ? 'ஹாட்ஸ்பாட் தூய்மை பணி பதிவு' : 'Add Hotspot Cleaning';
  String get hotspots => isTamil ? 'ஹாட்ஸ்பாட்கள்' : 'Hotspots';
  String get selectHotspot =>
      isTamil ? 'ஹாட்ஸ்பாட்டைத் தேர்ந்தெடுக்கவும்' : 'Select Hotspot';
  String get hotspotCode => isTamil ? 'ஹாட்ஸ்பாட் குறியீடு' : 'Hotspot Code';
  String get hotspotCleaned =>
      isTamil ? 'தூய்மை செய்யப்பட்டதா?' : 'Hotspot Cleaned?';
  String get cleaningDate => isTamil ? 'தூய்மை செய்த தேதி' : 'Cleaning Date';
  String get cleanedBy => isTamil ? 'தூய்மை செய்தவர்' : 'Cleaned By';
  String get status => isTamil ? 'நிலை' : 'Status';
  String get statusInProgress => isTamil ? 'பணியில் உள்ளது' : 'In Progress';
  String get statusCompleted => isTamil ? 'நிறைவடைந்தது' : 'Completed';
  String get statusPending => isTamil ? 'நிலுவையில்' : 'Pending';
  String get teamMembers =>
      isTamil ? 'குழு உறுப்பினர்கள் எண்ணிக்கை' : 'Team Members Count';
  String get beforePhotos =>
      isTamil ? 'தூய்மைக்கு முன் புகைப்படங்கள்' : 'Before Cleaning Photos';
  String get duringPhotos =>
      isTamil ? 'தூய்மை பணியின் போது புகைப்படங்கள்' : 'During Cleaning Photos';
  String get afterPhotos =>
      isTamil ? 'தூய்மைக்குப் பின் புகைப்படங்கள்' : 'After Cleaning Photos';
  String get hotspotCleaningSuccess => isTamil
      ? 'ஹாட்ஸ்பாட் தூய்மை பணி வெற்றிகரமாக பதிவு செய்யப்பட்டது'
      : 'Hotspot cleaning recorded successfully';
  String get uploadingHotspotData => isTamil
      ? 'ஹாட்ஸ்பாட் விவரங்கள் பதிவேற்றப்படுகின்றன...'
      : 'Uploading hotspot cleaning details & photos...';
  String get noHotspotRecords => isTamil
      ? 'பதிவு செய்யப்பட்ட ஹாட்ஸ்பாட் தூய்மை பணிகள் இல்லை'
      : 'No hotspot cleaning records found';

  // Helper method for accessing from context
  static AppStrings of(BuildContext context) {
    // Falls back gracefully
    return Localizations.of<AppStrings>(context, AppStrings) ??
        AppStrings(AppLanguage.english);
  }
}
