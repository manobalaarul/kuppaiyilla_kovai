import '../../domain/entities/menu_permission_entity.dart';

class MenuPermissionModel extends MenuPermissionEntity {
  const MenuPermissionModel({
    super.menuId,
    super.menuKey,
    super.menuSlug,
    super.menuName,
    super.menuUrl,
    super.menuIcon,
    super.menuOrder,
    super.canView = false,
    super.canCreate = false,
    super.canEdit = false,
    super.canDelete = false,
  });

  factory MenuPermissionModel.fromJson(Map<String, dynamic> json) {
    return MenuPermissionModel(
      menuId: json['menu_id'] is int
          ? json['menu_id'] as int
          : int.tryParse(json['menu_id']?.toString() ?? ''),
      menuKey: json['menu_key'] as String?,
      menuSlug: json['menu_slug'] as String?,
      menuName: json['menu_name'] as String?,
      menuUrl: json['menu_url'] as String?,
      menuIcon: json['menu_icon'] as String?,
      menuOrder: json['menu_order'] is int
          ? json['menu_order'] as int
          : int.tryParse(json['menu_order']?.toString() ?? ''),
      canView: json['can_view'] == true,
      canCreate: json['can_create'] == true,
      canEdit: json['can_edit'] == true,
      canDelete: json['can_delete'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'menu_id': menuId,
      'menu_key': menuKey,
      'menu_slug': menuSlug,
      'menu_name': menuName,
      'menu_url': menuUrl,
      'menu_icon': menuIcon,
      'menu_order': menuOrder,
      'can_view': canView,
      'can_create': canCreate,
      'can_edit': canEdit,
      'can_delete': canDelete,
    };
  }

  factory MenuPermissionModel.fromEntity(MenuPermissionEntity entity) {
    return MenuPermissionModel(
      menuId: entity.menuId,
      menuKey: entity.menuKey,
      menuSlug: entity.menuSlug,
      menuName: entity.menuName,
      menuUrl: entity.menuUrl,
      menuIcon: entity.menuIcon,
      menuOrder: entity.menuOrder,
      canView: entity.canView,
      canCreate: entity.canCreate,
      canEdit: entity.canEdit,
      canDelete: entity.canDelete,
    );
  }
}

class PermissionActionModel extends PermissionActionEntity {
  const PermissionActionModel({
    super.canView = false,
    super.canCreate = false,
    super.canEdit = false,
    super.canDelete = false,
  });

  factory PermissionActionModel.fromJson(Map<String, dynamic> json) {
    return PermissionActionModel(
      canView: json['can_view'] == true,
      canCreate: json['can_create'] == true,
      canEdit: json['can_edit'] == true,
      canDelete: json['can_delete'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'can_view': canView,
      'can_create': canCreate,
      'can_edit': canEdit,
      'can_delete': canDelete,
    };
  }

  factory PermissionActionModel.fromEntity(PermissionActionEntity entity) {
    return PermissionActionModel(
      canView: entity.canView,
      canCreate: entity.canCreate,
      canEdit: entity.canEdit,
      canDelete: entity.canDelete,
    );
  }
}
