import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mcc_monitoring/core/constants/app_colors.dart';
import 'package:mcc_monitoring/core/localization/app_strings.dart';
import 'package:mcc_monitoring/core/localization/language_bloc/language_bloc.dart';
import 'package:mcc_monitoring/core/theme/app_color_scheme.dart';
import 'package:mcc_monitoring/core/theme/app_theme.dart';
import 'package:mcc_monitoring/core/theme/theme_bloc/theme_bloc.dart';
import 'package:mcc_monitoring/features/dashboard/data/models/area_progress_model.dart';
import 'package:mcc_monitoring/features/vehicle_driver/data/models/vehicle_driver_model.dart';
import 'package:mcc_monitoring/features/waste_receipts/data/models/waste_receipt_model.dart';
import 'package:mcc_monitoring/features/waste_receipts/domain/entities/waste_receipt_entity.dart';

void main() {
  group('AreaProgressModel Tests', () {
    test('Calculates percent and completion correctly', () {
      final area = AreaProgressModel(
        id: 'A-1',
        areaName: 'RS Puram',
        wardNo: 'Ward 18',
        collectedKg: 250,
        targetKg: 500,
        lastUpdated: DateTime.now(),
      );

      expect(area.percent, 0.5);
      expect(area.isComplete, false);

      final completedArea = AreaProgressModel(
        id: 'A-2',
        areaName: 'Gandhipuram',
        wardNo: 'Ward 26',
        collectedKg: 600,
        targetKg: 500,
        lastUpdated: DateTime.now(),
      );

      expect(completedArea.percent, 1.0);
      expect(completedArea.isComplete, true);
    });

    test('Serializes to and from JSON', () {
      final now = DateTime.now();
      final model = AreaProgressModel(
        id: 'A-99',
        areaName: 'Peelamedu',
        wardNo: 'Ward 42',
        collectedKg: 300,
        targetKg: 400,
        lastUpdated: now,
      );

      final json = model.toJson();
      final fromJson = AreaProgressModel.fromJson(json);

      expect(fromJson.id, model.id);
      expect(fromJson.areaName, model.areaName);
      expect(fromJson.collectedKg, model.collectedKg);
      expect(fromJson.targetKg, model.targetKg);
    });
  });

  group('VehicleDriverModel Tests', () {
    test('Serializes to and from JSON', () {
      final now = DateTime.now();
      final model = VehicleDriverModel(
        id: 'VEH-01',
        vehicleType: 'Compactor',
        vehicleNumber: 'TN-38-BZ-4521',
        capacityKg: 5500,
        driverName: 'K. Murugan',
        phoneNumber: '+91 98421 12345',
        registeredAt: now,
      );

      final json = model.toJson();
      final fromJson = VehicleDriverModel.fromJson(json);

      expect(fromJson.vehicleType, 'Compactor');
      expect(fromJson.vehicleNumber, 'TN-38-BZ-4521');
      expect(fromJson.driverName, 'K. Murugan');
      expect(fromJson.capacityKg, 5500);
    });
  });

  group('WasteReceiptModel Tests', () {
    test('Maps WasteType enum correctly in JSON', () {
      final model = WasteReceiptModel(
        id: 'RCP-1',
        wasteType: WasteType.wet,
        districtName: 'Coimbatore',
        blockName: 'Kattankulathur',
        panchayatName: 'RS Puram',
        unitId: 'MCC 01',
        processingUnitId: 'PU-01',
        quantityKg: 5000,
        qualityStatus: 'Properly Segregated',
        vehicleNumber: 'TN-02-AG-1001',
        remarks: 'Morning batch',
        createdAt: DateTime.now(),
      );

      final json = model.toJson();
      expect(json['waste_type'], 'wet');

      final fromJson = WasteReceiptModel.fromJson(json);
      expect(fromJson.wasteType, WasteType.wet);
    });
  });

  group('LanguageBloc Tests', () {
    test('Toggles between English and Tamil correctly', () {
      final bloc = LanguageBloc(initialLanguage: AppLanguage.english);
      expect(bloc.state.language, AppLanguage.english);
      expect(bloc.state.strings.isTamil, false);

      bloc.add(ToggleLanguageEvent());
      expect(
        bloc.stream,
        emits(
          predicate<LanguageState>(
            (s) => s.language == AppLanguage.tamil && s.strings.isTamil,
          ),
        ),
      );
    });
  });

  group('ThemeBloc Tests', () {
    test('Toggles between Light and Dark mode', () {
      final bloc = ThemeBloc(initialMode: ThemeMode.light);
      expect(bloc.state.isDark, false);

      bloc.add(ToggleThemeEvent());
      expect(
        bloc.stream,
        emits(
          predicate<ThemeState>(
            (s) => s.isDark == true && s.themeMode == ThemeMode.dark,
          ),
        ),
      );
    });

    test(
      'Default color scheme is Sky Blue and updates AppColors.activeScheme',
      () {
        final bloc = ThemeBloc();
        expect(bloc.state.colorScheme, AppThemeColor.skyBlue);
        expect(AppColors.primary, const Color(0xFF0074D0));
        expect(AppColors.activeScheme, AppColorSchemeData.skyBlue);
      },
    );

    test('Changes color scheme and updates AppColors.activeScheme', () {
      final bloc = ThemeBloc(initialScheme: AppThemeColor.blue);
      expect(bloc.state.colorScheme, AppThemeColor.blue);
      expect(AppColors.primary, const Color(0xFF0E526E));

      bloc.add(const ChangeColorSchemeEvent(AppThemeColor.skyBlue));
      expect(
        bloc.stream,
        emits(
          predicate<ThemeState>(
            (s) =>
                s.colorScheme == AppThemeColor.skyBlue &&
                s.schemeData.primary == const Color(0xFF0074D0),
          ),
        ),
      );
    });

    test('Verifies all 5 color schemes exact hex values', () {
      // Sky Blue: Primary #0074D0, Secondary #D6EAF8, Text/Accent #0E526E
      expect(AppColorSchemeData.skyBlue.primary, const Color(0xFF0074D0));
      expect(
        AppColorSchemeData.skyBlue.secondaryBackground,
        const Color(0xFFD6EAF8),
      );
      expect(AppColorSchemeData.skyBlue.accent, const Color(0xFF0E526E));

      // Brown / Red: Primary #910101, Secondary #F2D7D5, Text/Accent #E10000
      expect(AppColorSchemeData.brownRed.primary, const Color(0xFF910101));
      expect(
        AppColorSchemeData.brownRed.secondaryBackground,
        const Color(0xFFF2D7D5),
      );
      expect(AppColorSchemeData.brownRed.accent, const Color(0xFFE10000));

      // Blue: Primary #0E526E, Secondary #C3D7E0, Text/Accent #0074D0
      expect(AppColorSchemeData.blue.primary, const Color(0xFF0E526E));
      expect(
        AppColorSchemeData.blue.secondaryBackground,
        const Color(0xFFC3D7E0),
      );
      expect(AppColorSchemeData.blue.accent, const Color(0xFF0074D0));

      // Maroon: Primary #2F1112, Secondary #BFBCBC, Text/Accent #3D5462
      expect(AppColorSchemeData.maroon.primary, const Color(0xFF2F1112));
      expect(
        AppColorSchemeData.maroon.secondaryBackground,
        const Color(0xFFBFBCBC),
      );
      expect(AppColorSchemeData.maroon.accent, const Color(0xFF3D5462));

    });

    test('Verifies scaffold background is white', () {
      expect(AppColors.background, Colors.white);
      expect(AppTheme.lightTheme().scaffoldBackgroundColor, Colors.white);
      for (final scheme in AppColorSchemeData.allSchemes) {
        expect(
          AppTheme.lightTheme(scheme).scaffoldBackgroundColor,
          Colors.white,
        );
      }
    });
  });
}
