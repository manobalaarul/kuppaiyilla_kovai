import 'package:flutter/material.dart';

import '../../features/auth/domain/entities/user_entity.dart';

/// Represents a major government operational module in the application.
class AppModuleDefinition {
  final String id;
  final List<String> matchingKeys;
  final int defaultOrder;
  final String titleEn;
  final String titleTa;
  final String route;
  final IconData icon;
  final String? inspectionModuleKey;

  const AppModuleDefinition({
    required this.id,
    required this.matchingKeys,
    required this.defaultOrder,
    required this.titleEn,
    required this.titleTa,
    required this.route,
    required this.icon,
    this.inspectionModuleKey,
  });

  /// Check whether the logged-in user has permission to view this module.
  bool canView(UserEntity? user) {
    if (user == null) return true;
    if (inspectionModuleKey != null &&
        user.canInspectModule(inspectionModuleKey!)) {
      return true;
    }
    // If no permission list is configured for this account, allow all as admin fallback
    if (user.permissions.isEmpty && user.permissionsMap.isEmpty) return true;

    for (final key in matchingKeys) {
      if (user.permissionsMap.containsKey(key)) {
        if (user.permissionsMap[key]?.canView == true) return true;
      }
      for (final p in user.permissions) {
        if ((p.menuKey == key || p.menuSlug == key) && p.canView) {
          return true;
        }
      }
    }
    return false;
  }

  /// Check whether the logged-in user has permission to create / record data in this module.
  bool canCreate(UserEntity? user) {
    if (user == null) return true;
    if (user.permissions.isEmpty && user.permissionsMap.isEmpty) return true;

    for (final key in matchingKeys) {
      if (user.permissionsMap.containsKey(key)) {
        if (user.permissionsMap[key]?.canCreate == true) return true;
      }
      for (final p in user.permissions) {
        if ((p.menuKey == key || p.menuSlug == key) && p.canCreate) {
          return true;
        }
      }
    }
    return false;
  }

  /// Get the display order for this module based on user role permissions from login response.
  int getOrder(UserEntity? user) {
    if (user == null) return defaultOrder;
    for (final key in matchingKeys) {
      for (final p in user.permissions) {
        if ((p.menuKey == key || p.menuSlug == key) && p.menuOrder != null) {
          return p.menuOrder!;
        }
      }
    }
    return defaultOrder;
  }
}

/// Central registry of government service modules with role-based permissions and dynamic ordering.
class AppModuleService {
  AppModuleService._();

  static const AppModuleDefinition doorToDoor = AppModuleDefinition(
    id: 'door_to_door',
    matchingKeys: ['door_to_door', 'operations_group'],
    defaultOrder: 1,
    titleEn: 'Door to Door Collection',
    titleTa: 'வீட்டுக்கு வீடு கழிவு சேகரிப்பு',
    route: '/door-to-door',
    icon: Icons.local_shipping_rounded,
    inspectionModuleKey: 'door_to_door',
  );

  static const AppModuleDefinition compostUnits = AppModuleDefinition(
    id: 'compost_units',
    matchingKeys: [
      'compost_units',
      'compost_management',
      'compost_operations',
      'compost',
      'community_compost_pit',
    ],
    defaultOrder: 3,
    titleEn: 'Community Compost Pit',
    titleTa: 'சமுதாய உரக்குழி & உர அலகு',
    route: '/compost-operations',
    icon: Icons.compost_rounded,
    inspectionModuleKey: 'compost_unit',
  );

  static const AppModuleDefinition mccUnits = AppModuleDefinition(
    id: 'mcc_units',
    matchingKeys: ['mcc_units', 'mcc_unit_operations', 'mcc_operations', 'mcc'],
    defaultOrder: 5,
    titleEn: 'MCC Units & Operations',
    titleTa: 'நுண் உர மையம் (MCC Operations)',
    route: '/mcc-operations',
    icon: Icons.factory_rounded,
    inspectionModuleKey: 'mcc_unit',
  );

  static const AppModuleDefinition pitManagement = AppModuleDefinition(
    id: 'pit_management',
    matchingKeys: ['pit_management', 'pit_master', 'pit'],
    defaultOrder: 10,
    titleEn: 'MCC Pit Master',
    titleTa: 'MCC குழி மேலாண்மை (Pit Master)',
    route: '/pit-master',
    icon: Icons.grid_view_rounded,
  );

  static const AppModuleDefinition vermicompostUnits = AppModuleDefinition(
    id: 'vermicompost_units',
    matchingKeys: [
      'vermicompost_units',
      'vermicompost_reports',
      'vermicompost_operations',
      'vermicompost',
    ],
    defaultOrder: 4,
    titleEn: 'Vermicompost Units',
    titleTa: 'மண்புழு உர மையம் (Vermicompost)',
    route: '/vermicompost-unit-operations',
    icon: Icons.compost_rounded,
    inspectionModuleKey: 'vermicompost_unit',
  );

  static const AppModuleDefinition vermicompostPitMaster = AppModuleDefinition(
    id: 'vermicompost_pit_master',
    matchingKeys: ['vermicompost_pit_master', 'vermicompost_pit'],
    defaultOrder: 11,
    titleEn: 'Vermicompost Pit Master',
    titleTa: 'மண்புழு உரக் குழி (Pit Master)',
    route: '/pit-master',
    icon: Icons.grid_view_rounded,
  );

  static const AppModuleDefinition pwmuUnits = AppModuleDefinition(
    id: 'pwmu_units',
    matchingKeys: ['pwmu_units', 'pwmu_sales', 'pwmu_operations', 'pwmu'],
    defaultOrder: 6,
    titleEn: 'PWMU Plastic Units',
    titleTa: 'பிளாஸ்டிக் கழிவு மேலாண்மை (PWMU)',
    route: '/pwmu-operations',
    icon: Icons.precision_manufacturing_rounded,
    inspectionModuleKey: 'pwmu_unit',
  );

  static const AppModuleDefinition hotspots = AppModuleDefinition(
    id: 'hotspots',
    matchingKeys: ['hotspots', 'cleaning_details', 'hotspot_cleaning'],
    defaultOrder: 7,
    titleEn: 'Hotspot Cleaning Details',
    titleTa: 'ஹாட்ஸ்பாட் தூய்மை பணி விவரங்கள்',
    route: '/hotspot-cleaning',
    icon: Icons.cleaning_services_rounded,
    inspectionModuleKey: 'hotspot',
  );

  static const AppModuleDefinition csc = AppModuleDefinition(
    id: 'csc',
    matchingKeys: ['csc', 'master_csc'],
    defaultOrder: 8,
    titleEn: 'CSC Operations',
    titleTa: 'சமுதாய சுகாதார வளாகம் (CSC Operations)',
    route: '/csc',
    icon: Icons.assignment_turned_in_rounded,
    inspectionModuleKey: 'csc',
  );

  static const AppModuleDefinition scshUnits = AppModuleDefinition(
    id: 'scsh_units',
    matchingKeys: ['scsh_units', 'segregation_shed', 'shed'],
    defaultOrder: 2,
    titleEn: 'Segregation Shed Units',
    titleTa: 'கழிவு பிரித்தல் கொட்டகை (SCSH)',
    route: '/segregation-shed-operations',
    icon: Icons.warehouse_rounded,
    inspectionModuleKey: 'segregation_shed',
  );

  static const AppModuleDefinition dumpsites = AppModuleDefinition(
    id: 'dumpsites',
    matchingKeys: ['dumpsites', 'dumpsite_cleanings', 'dumpsite'],
    defaultOrder: 9,
    titleEn: 'Dump Site Cleanings',
    titleTa: 'குப்பை கொட்டும் இட பணி',
    route: '/dumpsite-cleanings',
    icon: Icons.delete_sweep_rounded,
    inspectionModuleKey: 'dumpsite',
  );

  static const AppModuleDefinition attendance = AppModuleDefinition(
    id: 'attendance',
    matchingKeys: ['attendance', 'attendance_url', 'workers_attendance'],
    defaultOrder: 12,
    titleEn: 'Daily Attendance',
    titleTa: 'தினசரி வருகைப் பதிவு',
    route: '/attendance',
    icon: Icons.how_to_reg_rounded,
  );

  /// All known modules in default priority order.
  static const List<AppModuleDefinition> allModules = [
    doorToDoor,
    scshUnits,
    compostUnits,
    vermicompostUnits,
    mccUnits,
    pwmuUnits,
    hotspots,
    csc,
    dumpsites,
    pitManagement,
    vermicompostPitMaster,
    attendance,
  ];

  static const Set<String> doorToDoorOnlyRoleKeys = {
    'THOOIMAI_PANIYALAR',
    'ADDITIONAL_THOOIMAI_KAVALAR',
    'REGULAR_THOOIMAI_KAVALAR',
  };

  /// Returns true when the logged-in user's role_key belongs to the
  /// 3 Door-to-Door-only roles (no inspections, no other modules).
  static bool isDoorToDoorOnlyRole(UserEntity? user) {
    return _hasAnyRoleKey(user, doorToDoorOnlyRoleKeys);
  }

  /// Returns true when the logged-in user's role_key is PANCHAYAT_MOTIVATOR.
  static bool isPanchayatMotivatorRole(UserEntity? user) {
    return _hasAnyRoleKey(user, const {'PANCHAYAT_MOTIVATOR'});
  }

  /// Only the 3 D2D-only roles and PANCHAYAT_MOTIVATOR see D2D Collection & Report.
  /// Other roles see only Inspections & Inspection Reports across all modules.
  static bool canAccessDoorToDoorCollection(UserEntity? user) {
    return isDoorToDoorOnlyRole(user) || isPanchayatMotivatorRole(user);
  }

  static bool _hasAnyRoleKey(UserEntity? user, Set<String> roleKeys) {
    if (user == null) return false;
    final primaryKey = user.roleModel?.roleKey?.trim().toUpperCase();
    if (primaryKey != null && roleKeys.contains(primaryKey)) {
      return true;
    }
    for (final mapping in user.roleMappings) {
      if (mapping is Map) {
        final mappedKey = mapping['role_key']?.toString().trim().toUpperCase();
        if (mappedKey != null && roleKeys.contains(mappedKey)) {
          return true;
        }
      }
    }
    return false;
  }

  /// Get permitted modules for the current user, ordered by the configured module sequence.
  static List<AppModuleDefinition> getPermittedModules(UserEntity? user) {
    if (isDoorToDoorOnlyRole(user)) {
      return const [doorToDoor];
    }

    final permitted = allModules
        .where((m) => canView(m.id, user))
        .toList();

    permitted.sort((a, b) => a.defaultOrder.compareTo(b.defaultOrder));

    return permitted;
  }

  /// Check whether a module is permitted for viewing.
  static bool canView(String moduleId, UserEntity? user) {
    if (isDoorToDoorOnlyRole(user)) {
      return moduleId == 'door_to_door';
    }
    if (moduleId == 'door_to_door') {
      return true;
    }
    final module = allModules.firstWhere(
      (m) => m.id == moduleId,
      orElse: () => allModules.first,
    );
    return module.canView(user);
  }

  /// Check whether a module is permitted for creation.
  static bool canCreate(String moduleId, UserEntity? user) {
    if (isDoorToDoorOnlyRole(user)) {
      return moduleId == 'door_to_door';
    }
    if (moduleId == 'door_to_door') {
      return canAccessDoorToDoorCollection(user);
    }
    final module = allModules.firstWhere(
      (m) => m.id == moduleId,
      orElse: () => allModules.first,
    );
    return module.canCreate(user);
  }

  /// Check whether the user can perform inspections for a module.
  static bool canInspect(String moduleId, UserEntity? user) {
    if (isDoorToDoorOnlyRole(user)) return false;
    if (user == null) return true;
    final module = allModules.firstWhere(
      (m) => m.id == moduleId,
      orElse: () => allModules.first,
    );
    final modKey = module.inspectionModuleKey;
    if (user.canInspect) {
      if (modKey != null && user.inspectionModules.isNotEmpty) {
        return user.inspectionModules[modKey] == true;
      }
      return true;
    }
    // Fallback for legacy cached sessions without can_inspect / inspection_modules
    if (user.inspectionModules.isEmpty) {
      return module.canCreate(user);
    }
    return false;
  }
}
