class PaymentMethod {
  final int id;
  final String name;
  final String code;
  final String? walletNumber;
  final String? shortDetails;
  final String? details;
  final String? qrCode;

  PaymentMethod({
    required this.id,
    required this.name,
    required this.code,
    this.walletNumber,
    this.shortDetails,
    this.details,
    this.qrCode,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'] as int,
      name: json['name'] as String,
      code: json['code'] as String,
      walletNumber: json['wallet_number'] as String?,
      shortDetails: json['short_details'] as String?,
      details: json['details'] as String?,
      qrCode: json['qr_code'] as String?,
    );
  }
}
