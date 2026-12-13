class RenewChargePackageItem {
  final int id;
  final int renewChargePackageId;
  final int durationMonths;
  final int price;
  final String? levelLabel;

  RenewChargePackageItem({
    required this.id,
    required this.renewChargePackageId,
    required this.durationMonths,
    required this.price,
    this.levelLabel,
  });

  String get displayLabel {
    if (levelLabel?.isNotEmpty == true) {
      return levelLabel!;
    }
    if (durationMonths == 1) {
      return '1 month';
    }
    return '$durationMonths months';
  }

  String get displayLabelWithDuration {
    final durationText = durationMonths == 1 ? '1 month' : '$durationMonths months';
    return '$displayLabel ($durationText)';
  }

  factory RenewChargePackageItem.fromJson(Map<String, dynamic> json) {
    return RenewChargePackageItem(
      id: json['id'] as int,
      renewChargePackageId: json['renew_charge_package_id'] as int,
      durationMonths: json['duration_months'] as int,
      price: json['price'] as int,
      levelLabel: json['level_label'] as String?,
    );
  }
}

class RenewChargePackage {
  final int id;
  final String name;
  final List<RenewChargePackageItem> items;

  RenewChargePackage({
    required this.id,
    required this.name,
    this.items = const [],
  });

  factory RenewChargePackage.fromJson(Map<String, dynamic> json) {
    return RenewChargePackage(
      id: json['id'] as int,
      name: json['packet_name'] as String,
      items: (json['items'] as List<dynamic>?)
              ?.cast<Map<String, dynamic>>()
              .map(RenewChargePackageItem.fromJson)
              .toList() ??
          [],
    );
  }
}
