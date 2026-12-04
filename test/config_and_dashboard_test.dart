import 'package:flutter_test/flutter_test.dart';
import 'package:mcc_monitoring/core/network/network_info.dart';
import 'package:mcc_monitoring/features/auth/data/models/user_model.dart';
import 'package:mcc_monitoring/features/config/data/models/config_model.dart';
import 'package:mcc_monitoring/features/dashboard/data/models/dashboard_summary_model.dart';

void main() {
  group('ConfigModel Tests', () {
    final mockConfigJson = {
      "success": true,
      "data": {
        "name": "PB Twins Digitech",
        "version": "1.0.0",
        "env": "local",
        "master_districts": [
          {
            "district_code": "TN02",
            "translations": {
              "en": {"name": "Chengalpattu"},
              "ta": {"name": "செங்கல்பட்டு"},
            },
            "is_active": true,
            "created_at": "2026-09-14T23:47:12.000000Z",
          },
        ],
        "master_blocks": [
          {
            "block_code": "BLK0201",
            "district_code": "TN02",
            "translations": {
              "en": {"name": "Kattankulathur"},
              "ta": {"name": "காட்டாங்குளத்தூர்"},
            },
            "is_active": true,
            "created_at": "2026-09-14T23:47:26.000000Z",
          },
        ],
        "master_panchayats": [
          {
            "panchayat_code": "PNC020101",
            "block_code": "BLK0201",
            "district_code": "TN02",
            "translations": {
              "en": {"name": "Nandiambakkam"},
              "ta": {"name": "நந்திஅம்பாக்கம்"},
            },
            "is_active": true,
            "created_at": "2026-09-14T23:47:40.000000Z",
          },
        ],
      },
      "message": "App info fetched successfully",
    };

    test('Parses AppConfigModel and resolves localized names', () {
      final config = AppConfigModel.fromJson(mockConfigJson);

      expect(config.name, 'PB Twins Digitech');
      expect(config.version, '1.0.0');
      expect(config.districts.length, 1);
      expect(config.blocks.length, 1);
      expect(config.panchayats.length, 1);

      final district = config.districts.first;
      expect(district.districtCode, 'TN02');
      expect(district.getName('en'), 'Chengalpattu');
      expect(district.getName('ta'), 'செங்கல்பட்டு');

      final block = config.blocks.first;
      expect(block.blockCode, 'BLK0201');
      expect(block.getName('en'), 'Kattankulathur');
      expect(block.getName('ta'), 'காட்டாங்குளத்தூர்');

      final panchayat = config.panchayats.first;
      expect(panchayat.panchayatCode, 'PNC020101');
      expect(panchayat.getName('en'), 'Nandiambakkam');
      expect(panchayat.getName('ta'), 'நந்திஅம்பாக்கம்');
    });

    test('Parses status items from config JSON', () {
      final jsonWithStatus = {
        "success": true,
        "data": {
          "name": "PB Twins Digitech",
          "version": "1.0.0",
          "env": "local",
          "status": [
            {"key": "N", "value": "N - New"},
            {"key": "Y", "value": "Y - Verified"},
            {"key": "C", "value": "C - Confirmed"},
          ],
        },
      };

      final config = AppConfigModel.fromJson(jsonWithStatus);
      expect(config.statuses.length, 3);
      expect(config.statuses[0].key, 'N');
      expect(config.statuses[0].value, 'N - New');
      expect(config.statuses[1].key, 'Y');
      expect(config.statuses[1].value, 'Y - Verified');
      expect(config.statuses[2].key, 'C');
      expect(config.statuses[2].value, 'C - Confirmed');

      final serialized = config.toJson();
      expect((serialized['status'] as List).length, 3);
    });
  });

  group('DashboardSummaryModel Tests', () {
    final mockDashboardJson = {
      "success": true,
      "data": {
        "date": "Wednesday, 23 September 2026",
        "department": "Rural Development & PR Department",
        "officer": {"name": "Kattankulathur BDO", "role": "BLOCK BDO"},
        "financial": {
          "net_balance": {
            "amount": 15000,
            "currency": "₹",
            "label": "surplus this month",
          },
          "total_income": {
            "amount": 50000,
            "currency": "₹",
            "label": "this month",
          },
          "total_expense": {
            "amount": 35000,
            "currency": "₹",
            "label": "this month",
          },
          "savings_rate": {
            "amount": 30,
            "unit": "%",
            "label": "of income saved",
          },
        },
        "boundaries": {
          "active_access_level": {
            "level": "BLOCK",
            "description": "Authorized Jurisdiction",
          },
          "district_boundary": {
            "code": "TN02",
            "description": "Scoped to District #TN02",
          },
          "block_boundary": {
            "code": "BLK0201",
            "description": "Block Code: BLK0201",
          },
          "panchayat_boundary": {
            "name": "All Panchayats",
            "description": "All Rural Local Bodies",
          },
        },
        "mcc_stats": {
          "total_mcc_units": {"value": 4, "label": "Total MCC Units"},
          "active_operating_mccs": {
            "value": 3,
            "label": "Active Operating MCCs",
          },
          "wet_waste_processed": {
            "value": 12.5,
            "unit": "Tons",
            "label": "Wet Waste Processed (Tons)",
          },
          "compost_produced": {
            "value": 4.2,
            "unit": "Tons",
            "label": "Compost Produced (Tons)",
          },
        },
      },
      "message": "Dashboard data fetched successfully.",
    };

    test('Parses DashboardSummaryModel correctly', () {
      final summary = DashboardSummaryModel.fromJson(mockDashboardJson);

      expect(summary.department, 'Rural Development & PR Department');
      expect(summary.officerName, 'Kattankulathur BDO');
      expect(summary.officerRole, 'BLOCK BDO');
      expect(summary.activeAccessLevel, 'BLOCK');
      expect(summary.districtBoundaryCode, 'TN02');
      expect(summary.blockBoundaryCode, 'BLK0201');

      expect(summary.netBalance.amount, 15000);
      expect(summary.netBalance.currency, '₹');
      expect(summary.totalIncome.amount, 50000);
      expect(summary.totalExpense.amount, 35000);
      expect(summary.savingsRate.amount, 30);

      expect(summary.totalMccUnits.value, 4);
      expect(summary.activeOperatingMccs.value, 3);
      expect(summary.wetWasteProcessed.value, 12.5);
      expect(summary.compostProduced.value, 4.2);
    });
  });

  group('UserModel Role Mapping Tests', () {
    final mockProfileJson = {
      "success": true,
      "data": {
        "id": 1,
        "name": "Kattankulathur BDO",
        "email": "bdo_katt@tn.gov.in",
        "username": "bdo_kattankulathur",
        "mobile": "9876543299",
        "status": "active",
        "role_mappings": [
          {
            "mapping_id": 1,
            "user_id": 1,
            "role_key": "BLOCK_BDO",
            "district_code": "TN02",
            "block_code": "BLK0201",
            "panchayat_code": null,
            "is_active": true,
          },
        ],
      },
    };

    test('Parses UserModel with role mappings and jurisdiction', () {
      final user = UserModel.fromJson(
        mockProfileJson,
        explicitToken: 'test_token',
      );

      expect(user.id, '1');
      expect(user.username, 'bdo_kattankulathur');
      expect(user.fullName, 'Kattankulathur BDO');
      expect(user.role, 'BLOCK BDO');
      expect(user.districtCode, 'TN02');
      expect(user.blockCode, 'BLK0201');
      expect(user.email, 'bdo_katt@tn.gov.in');
      expect(user.phone, '9876543299');
      expect(user.token, 'test_token');
    });
  });

  group('NetworkInfo Tests', () {
    test('hasInternet returns a boolean without throwing exception', () async {
      final result = await NetworkInfo.hasInternet();
      expect(result, anyOf(isTrue, isFalse));
    });

    test('navigatorKey is properly initialized', () {
      expect(NetworkInfo.navigatorKey, isNotNull);
    });
  });
}
