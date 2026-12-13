class LabCollectionKit {
  final int id;
  final String pcode;
  final String name;
  final String color;
  final int charge;
  final String status;
  final int? createdBy;
  final int? updatedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  LabCollectionKit({
    required this.id,
    required this.pcode,
    required this.name,
    required this.color,
    required this.charge,
    required this.status,
    this.createdBy,
    this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LabCollectionKit.fromJson(Map<String, dynamic> json) {
    return LabCollectionKit(
      id: json['id'] ?? 0,
      pcode: json['pcode'] ?? '',
      name: json['name'] ?? '',
      color: json['color'] ?? '',
      charge: json['charge'] ?? 0,
      status: json['status'] ?? 'active',
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pcode': pcode,
      'name': name,
      'color': color,
      'charge': charge,
      'status': status,
      'created_by': createdBy,
      'updated_by': updatedBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
