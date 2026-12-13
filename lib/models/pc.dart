class PC {
  PC({
    required this.id,
    required this.name,
    required this.code,
    required this.commissionPercentage,
    required this.phone,
    required this.address,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String code;
  final String commissionPercentage;
  final String phone;
  final String address;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory PC.fromJson(Map<String, dynamic> json) {
    return PC(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      commissionPercentage: json['commission_percentage'] ?? '0',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      status: json['status'] ?? 'active',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'commission_percentage': commissionPercentage,
      'phone': phone,
      'address': address,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
