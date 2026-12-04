import 'package:flutter_test/flutter_test.dart';
import 'package:mcc_monitoring/features/auth/data/models/login_response_model.dart';
import 'package:mcc_monitoring/features/auth/data/models/user_model.dart';

void main() {
  group('Login Response Parsing Tests', () {
    final mockLoginResponse = {
      "success": true,
      "data": {
        "token": "32|wVeGoD6D2TzXkqN69M7RgsSOaDcN9gj6XAjBlFwC96696225",
        "user": {
          "id": 3,
          "name": "BALAKRISHNAN",
          "email": "balakrish0008@gmail.com",
          "email_verified_at": null,
          "created_at": "2026-09-20T22:45:05.000000Z",
          "updated_at": "2026-09-28T04:28:30.000000Z",
          "username": "krish_0008",
          "mobile": "6380949968",
          "is_mobile_verified": false,
          "mobile_verified_at": null,
          "otp_expires_at": null,
          "status": "active",
          "failed_login_attempts": 0,
          "locked_until": null,
          "current_session_id": null,
          "last_login_at": "2026-11-16T12:59:38.000000Z",
          "last_seen": null,
          "last_login_ip": "164.100.217.126",
          "role_mappings": [],
          "role": {
            "role_key": null,
            "role_name": null,
            "access_tier": null,
            "district_code": null,
            "district_name": null,
            "block_code": null,
            "block_name": null,
            "panchayat_code": null,
            "panchayat_name": null,
            "mcc_unit_id": null,
          },
          "permissions": [
            {
              "menu_id": 45,
              "menu_key": "door_to_door",
              "menu_slug": "door_to_door",
              "menu_name": "Door to Door Collection",
              "menu_url": "/door-to-door",
              "menu_icon": "fa-solid fa-house-chimney-window",
              "menu_order": 1,
              "can_view": true,
              "can_create": true,
              "can_edit": true,
              "can_delete": true,
            },
            {
              "menu_id": 3,
              "menu_key": "csc",
              "menu_slug": "csc",
              "menu_name": "CSC Operations",
              "menu_url": "/csc",
              "menu_icon": "fa-solid fa-restroom",
              "menu_order": 4,
              "can_view": true,
              "can_create": true,
              "can_edit": true,
              "can_delete": true,
            },
          ],
          "permissions_map": {
            "door_to_door": {
              "can_view": true,
              "can_create": true,
              "can_edit": true,
              "can_delete": true,
            },
            "csc": {
              "can_view": true,
              "can_create": true,
              "can_edit": true,
              "can_delete": true,
            },
          },
          "permission_keys": [
            "door_to_door.view",
            "door_to_door.create",
            "door_to_door.edit",
            "door_to_door.delete",
            "csc.view",
            "csc.create",
            "csc.edit",
            "csc.delete",
          ],
        },
        "role": {
          "role_key": null,
          "role_name": null,
          "access_tier": null,
          "district_code": null,
          "district_name": null,
          "block_code": null,
          "block_name": null,
          "panchayat_code": null,
          "panchayat_name": null,
          "mcc_unit_id": null,
        },
        "permissions": [
          {
            "menu_id": 45,
            "menu_key": "door_to_door",
            "menu_slug": "door_to_door",
            "menu_name": "Door to Door Collection",
            "menu_url": "/door-to-door",
            "menu_icon": "fa-solid fa-house-chimney-window",
            "menu_order": 1,
            "can_view": true,
            "can_create": true,
            "can_edit": true,
            "can_delete": true,
          },
        ],
        "permissions_map": {
          "door_to_door": {
            "can_view": true,
            "can_create": true,
            "can_edit": true,
            "can_delete": true,
          },
        },
        "permission_keys": [
          "door_to_door.view",
          "door_to_door.create",
          "door_to_door.edit",
          "door_to_door.delete",
        ],
      },
      "message": "User logged in successfully.",
    };

    test('Parses LoginResponseModel from API response', () {
      final loginResponse = LoginResponseModel.fromJson(mockLoginResponse);

      expect(loginResponse.success, true);
      expect(loginResponse.message, "User logged in successfully.");
      expect(
        loginResponse.token,
        "32|wVeGoD6D2TzXkqN69M7RgsSOaDcN9gj6XAjBlFwC96696225",
      );
      expect(loginResponse.role, isNotNull);
      expect(loginResponse.permissions.isNotEmpty, true);
      expect(loginResponse.permissionsMap.containsKey('door_to_door'), true);
      expect(
        loginResponse.permissionKeys.contains('door_to_door.view'),
        true,
      );

      final user = loginResponse.user;
      expect(user.id, '3');
      expect(user.username, 'krish_0008');
      expect(user.fullName, 'BALAKRISHNAN');
      expect(user.email, 'balakrish0008@gmail.com');
      expect(user.phone, '6380949968');
      expect(user.status, 'active');
      expect(
        user.token,
        '32|wVeGoD6D2TzXkqN69M7RgsSOaDcN9gj6XAjBlFwC96696225',
      );
      expect(user.roleModel, isNotNull);
      expect(user.permissions.isNotEmpty, true);
      expect(user.hasPermission('door_to_door.view'), true);
      expect(user.canView('door_to_door'), true);
      expect(user.canCreate('door_to_door'), true);
    });

    test('UserModel serialization and deserialization roundtrip', () {
      final user = UserModel.fromJson(mockLoginResponse);
      final json = user.toJson();
      final roundtripUser = UserModel.fromJson(json);

      expect(roundtripUser.id, user.id);
      expect(roundtripUser.username, user.username);
      expect(roundtripUser.fullName, user.fullName);
      expect(roundtripUser.phone, user.phone);
      expect(roundtripUser.email, user.email);
      expect(roundtripUser.token, user.token);
      expect(roundtripUser.hasPermission('door_to_door.view'), true);
      expect(roundtripUser.canView('door_to_door'), true);
      expect(roundtripUser.roleModel, isNotNull);
    });
  });
}
