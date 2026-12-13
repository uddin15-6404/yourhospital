import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/api_config.dart';
import '../models/payment_history_item.dart';
import '../models/payment_method.dart';
import '../models/renew_charge_package.dart';

class RenewApi {
  RenewApi({String baseUrl = ApiConfig.baseUrl}) : _baseUrl = baseUrl;

  final String _baseUrl;

  Future<Dio> _createDio() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    if (token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
    return dio;
  }

  Future<List<PaymentMethod>> getPaymentMethods() async {
    final dio = await _createDio();
    final response = await dio.get('/v1/payment_methods');
    final data = response.data as Map<String, dynamic>;
    final items = (data['data'] as List<dynamic>).cast<Map<String, dynamic>>();
    return items.map(PaymentMethod.fromJson).toList();
  }

  Future<List<PaymentHistoryItem>> getPaymentHistory() async {
    final dio = await _createDio();
    final response = await dio.get('/v1/payment_history');
    final data = response.data as Map<String, dynamic>;
    final items = (data['data'] as List<dynamic>).cast<Map<String, dynamic>>();
    return items.map(PaymentHistoryItem.fromJson).toList();
  }

  Future<RenewChargePackage> getRenewChargePackage() async {
    final dio = await _createDio();
    final response = await dio.post('/v1/renew_charge_package');
    final data = response.data as Map<String, dynamic>;
    return RenewChargePackage.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<int> submitPayment({
    required int paymentMethodId,
    required int amount,
    int? renewalDurationMonths,
    String? payerName,
    String? transactionId,
  }) async {
    final dio = await _createDio();
    final response = await dio.post(
      '/v1/payments',
      data: {
        'payment_method_id': paymentMethodId,
        'amount': amount,
        ...?renewalDurationMonths == null
            ? null
            : {'renewal_duration_months': renewalDurationMonths},
        if (payerName?.isNotEmpty ?? false) 'payer_name': payerName,
        if (transactionId?.isNotEmpty ?? false) 'transaction_id': transactionId,
      },
    );
    final data = response.data as Map<String, dynamic>;
    return (data['data'] as Map<String, dynamic>)['id'] as int;
  }
}
