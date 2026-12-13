class InvoiceTemplate {
  final int id;
  final String name;
  final String type;
  final String? backgroundPath;
  final String pageSize;
  final String? updatedAt;

  InvoiceTemplate({
    required this.id,
    required this.name,
    required this.type,
    this.backgroundPath,
    required this.pageSize,
    this.updatedAt,
  });

  factory InvoiceTemplate.fromJson(Map<String, dynamic> json) {
    return InvoiceTemplate(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      backgroundPath: json['background_path'] as String?,
      pageSize: json['page_size'] as String? ?? 'A4',
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'background_path': backgroundPath,
      'page_size': pageSize,
      'updated_at': updatedAt,
    };
  }
}
