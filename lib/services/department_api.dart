import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/api_client.dart';
import '../models/department.dart';

class DepartmentApi {
  DepartmentApi({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<Dio> _authedDio() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final dio = _api.raw;
    dio.options.headers['Authorization'] = 'Bearer $token';
    return dio;
  }

  Future<List<Department>> listDepartments() async {
    final dio = await _authedDio();
    final res = await dio.get('/v1/departments');
    
    if (res.data != null && res.data['departments'] != null) {
      final List<dynamic> deptsJson = res.data['departments'];
      return deptsJson.map((json) => Department.fromJson(json)).toList();
    }
    
    return [];
  }
}
