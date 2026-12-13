import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/api_client.dart';

class ConsultantInvoiceApi {
  ConsultantInvoiceApi({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<Dio> _authedDio() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final dio = _api.raw;
    dio.options.headers['Authorization'] = 'Bearer $token';
    return dio;
  }

  Future<void> upsert(Map<String, dynamic> payload) async {
    final dio = await _authedDio();
    await dio.post('/v1/consultant_invoices/upsert', data: payload);
  }

  Future<void> archive({
    required String invoiceNo,
    required bool archived,
  }) async {
    final dio = await _authedDio();
    await dio.post(
      '/v1/consultant_invoices/archive',
      data: {'invoice_no': invoiceNo, 'archived': archived},
    );
  }

  Future<Map<String, dynamic>> getChanges({
    required String sinceRfc3339,
    int limit = 100,
  }) async {
    final dio = await _authedDio();
    final res = await dio.get(
      '/v1/consultant_invoices/changes',
      queryParameters: {'since': sinceRfc3339, 'limit': limit},
    );
    return (res.data as Map).cast<String, dynamic>();
  }
}

