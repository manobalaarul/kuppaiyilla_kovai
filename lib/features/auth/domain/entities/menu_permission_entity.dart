import 'package:equatable/equatable.dart';

class MenuPermissionEntity extends Equatable {
  final int? menuId;
  final String? menuKey;
  final String? menuSlug;
  final String? menuName;
  final String? menuUrl;
  final String? menuIcon;
  final int? menuOrder;
  final bool canView;
  final bool canCreate;
  final bool canEdit;
  final bool canDelete;

  const MenuPermissionEntity({
    this.menuId,
    this.menuKey,
    this.menuSlug,
    this.menuName,
    this.menuUrl,
    this.menuIcon,
    this.menuOrder,
    this.canView = false,
    this.canCreate = false,
    this.canEdit = false,
    this.canDelete = false,
  });

  @override
  List<Object?> get props => [
    menuId,
    menuKey,
    menuSlug,
    menuName,
    menuUrl,
    menuIcon,
    menuOrder,
    canView,
    canCreate,
    canEdit,
    canDelete,
  ];
}

class PermissionActionEntity extends Equatable {
  final bool canView;
  final bool canCreate;
  final bool canEdit;
  final bool canDelete;

  const PermissionActionEntity({
    this.canView = false,
    this.canCreate = false,
    this.canEdit = false,
    this.canDelete = false,
  });

  @override
  List<Object?> get props => [canView, canCreate, canEdit, canDelete];
}
