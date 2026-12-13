class LabTestParameter {
  final int id;
  final int labTestId;
  final String parameterName;
  final String defaultResult;
  final String unit;
  final String normalValue;
  final bool isSectionHeader;
  final int sortOrder;

  LabTestParameter({
    required this.id,
    required this.labTestId,
    required this.parameterName,
    required this.defaultResult,
    required this.unit,
    required this.normalValue,
    required this.isSectionHeader,
    required this.sortOrder,
  });

  factory LabTestParameter.fromJson(Map<String, dynamic> json) {
    return LabTestParameter(
      id: json['id'] ?? 0,
      labTestId: json['lab_test_id'] ?? 0,
      parameterName: json['parameter_name'] ?? '',
      defaultResult: json['default_result'] ?? '',
      unit: json['unit'] ?? '',
      normalValue: json['normal_value'] ?? '',
      isSectionHeader: json['is_section_header'] == 1 || json['is_section_header'] == true,
      sortOrder: json['sort_order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lab_test_id': labTestId,
      'parameter_name': parameterName,
      'default_result': defaultResult,
      'unit': unit,
      'normal_value': normalValue,
      'is_section_header': isSectionHeader,
      'sort_order': sortOrder,
    };
  }
}
