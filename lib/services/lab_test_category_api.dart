import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/api_client.dart';
import '../models/lab_test_category.dart';

class LabTestCategoryApi {
  LabTestCategoryApi({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<Dio> _authedDio() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final dio = _api.raw;
    dio.options.headers['Authorization'] = 'Bearer $token';
    return dio;
  }

  Future<List<LabTestCategory>> listCategories() async {
    final dio = await _authedDio();
    final res = await dio.get('/v1/lab_test_categories');
    
    if (res.data != null && res.data['lab_test_categories'] != null) {
      final List<dynamic> categoriesJson = res.data['lab_test_categories'];
      return categoriesJson.map((json) => LabTestCategory.fromJson(json)).toList();
    }
    
    return [];
  }

  Future<LabTestCategory> createCategory(Map<String, dynamic> data) async {
    final dio = await _authedDio();
    final res = await dio.post('/v1/lab_test_categories', data: data);
    
    if (res.data != null && res.data['lab_test_category'] != null) {
      return LabTestCategory.fromJson(res.data['lab_test_category']);
    }
    
    throw Exception('Failed to create category');
  }

  Future<LabTestCategory> updateCategory(int id, Map<String, dynamic> data) async {
    final dio = await _authedDio();
    final res = await dio.put('/v1/lab_test_categories/$id', data: data);
    
    if (res.data != null && res.data['lab_test_category'] != null) {
      return LabTestCategory.fromJson(res.data['lab_test_category']);
    }
    
    throw Exception('Failed to update category');
  }

  Future<void> deleteCategory(int id) async {
    final dio = await _authedDio();
    await dio.delete('/v1/lab_test_categories/$id');
  }
}
