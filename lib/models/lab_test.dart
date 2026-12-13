import 'lab_test_parameter.dart';

class LabTest {
  final int id;
  final String code;
  final int departmentId;
  final int? categoryId;
  final String name;
  final int charge;
  final bool isActive;
  final int? createdBy;
  final int? updatedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Joined fields
  final String? categoryName;
  final String? departmentName;

  // Relationships
  final List<LabTestParameter> parameters;

  LabTest({
    required this.id,
    required this.code,
    required this.departmentId,
    this.categoryId,
    required this.name,
    required this.charge,
    this.isActive = true,
    this.createdBy,
    this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    this.categoryName,
    this.departmentName,
    this.parameters = const [],
  });

  factory LabTest.fromJson(Map<String, dynamic> json) {
    var paramsJson = json['parameters'] as List?;
    List<LabTestParameter> params = paramsJson != null
        ? paramsJson.map((p) => LabTestParameter.fromJson(p)).toList()
        : [];

    return LabTest(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      departmentId: json['department_id'] ?? 0,
      categoryId: json['category_id'],
      name: json['name'] ?? '',
      charge: json['charge'] ?? 0,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
      categoryName: json['category_name'],
      departmentName: json['department_name'],
      parameters: params,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'department_id': departmentId,
      'category_id': categoryId,
      'name': name,
      'charge': charge,
      'is_active': isActive ? 1 : 0,
      'created_by': createdBy,
      'updated_by': updatedBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'parameters': parameters.map((p) => p.toJson()).toList(),
    };
  }
}
