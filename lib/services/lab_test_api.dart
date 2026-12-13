import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/api_client.dart';
import '../models/lab_test.dart';

class LabTestApi {
  LabTestApi({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<Dio> _authedDio() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final dio = _api.raw;
    dio.options.headers['Authorization'] = 'Bearer $token';
    return dio;
  }

  Future<List<LabTest>> listTests() async {
    final dio = await _authedDio();
    final res = await dio.get('/v1/lab_tests');
    
    if (res.data != null && res.data['lab_tests'] != null) {
      final List<dynamic> testsJson = res.data['lab_tests'];
      return testsJson.map((json) => LabTest.fromJson(json)).toList();
    }
    
    return [];
  }

  Future<LabTest> createTest(Map<String, dynamic> data) async {
    final dio = await _authedDio();
    final res = await dio.post('/v1/lab_tests', data: data);
    
    if (res.data != null && res.data['lab_test'] != null) {
      return LabTest.fromJson(res.data['lab_test']);
    }
    
    throw Exception('Failed to create lab test');
  }

  Future<LabTest> updateTest(int id, Map<String, dynamic> data) async {
    final dio = await _authedDio();
    final res = await dio.put('/v1/lab_tests/$id', data: data);
    
    if (res.data != null && res.data['lab_test'] != null) {
      return LabTest.fromJson(res.data['lab_test']);
    }
    
    throw Exception('Failed to update lab test');
  }

  Future<void> deleteTest(int id) async {
    final dio = await _authedDio();
    await dio.delete('/v1/lab_tests/$id');
  }
}
