class PaymentHistoryItem {
  final int id;
  final String paymentMethod;
  final int amount;
  final int? renewalDurationMonths;
  final String transactionId;
  final int status;
  final String? verificationNote;
  final String createdAt;
  final String updatedAt;

  PaymentHistoryItem({
    required this.id,
    required this.paymentMethod,
    required this.amount,
    this.renewalDurationMonths,
    required this.transactionId,
    required this.status,
    this.verificationNote,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentHistoryItem.fromJson(Map<String, dynamic> json) {
    return PaymentHistoryItem(
      id: json['id'] as int,
      paymentMethod: json['payment_method'] as String,
      amount: json['amount'] as int,
      renewalDurationMonths: json['renewal_duration_months'] as int?,
      transactionId: json['transaction_id'] as String? ?? '',
      status: json['status'] as int,
      verificationNote: json['verification_note'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }
}
