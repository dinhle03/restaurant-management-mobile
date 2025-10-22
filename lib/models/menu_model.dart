class MenuModel {
  final int menuId;
  final String menuName;
  final String menuCategoryName;
  final String? detail;

  MenuModel({
    required this.menuId,
    required this.menuName,
    required this.menuCategoryName,
    this.detail,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json) => MenuModel(
    menuId: json['menuId'],
    menuName: json['menuName'],
    menuCategoryName: json['menuCategoryName'],
    detail: json['detail'],
  );

  Map<String, dynamic> toJson() => {
    'menuId': menuId,
    'menuName': menuName,
    'menuCategoryName': menuCategoryName,
    'detail': detail,
  };
}
