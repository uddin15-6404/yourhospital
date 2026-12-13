import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/api_client.dart';
import '../models/lab_collection_kit.dart';

class LabCollectionKitApi {
  LabCollectionKitApi({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<Dio> _authedDio() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final dio = _api.raw;
    dio.options.headers['Authorization'] = 'Bearer $token';
    return dio;
  }

  Future<List<LabCollectionKit>> listKits() async {
    final dio = await _authedDio();
    final res = await dio.get('/v1/lab_collection_kits');
    
    if (res.data != null && res.data['lab_collection_kits'] != null) {
      final List<dynamic> kitsJson = res.data['lab_collection_kits'];
      return kitsJson.map((json) => LabCollectionKit.fromJson(json)).toList();
    }
    
    return [];
  }

  Future<LabCollectionKit> createKit(Map<String, dynamic> data) async {
    final dio = await _authedDio();
    final res = await dio.post('/v1/lab_collection_kits', data: data);
    
    if (res.data != null && res.data['lab_collection_kit'] != null) {
      return LabCollectionKit.fromJson(res.data['lab_collection_kit']);
    }
    
    throw Exception('Failed to create collection kit');
  }

  Future<LabCollectionKit> updateKit(int id, Map<String, dynamic> data) async {
    final dio = await _authedDio();
    final res = await dio.put('/v1/lab_collection_kits/$id', data: data);
    
    if (res.data != null && res.data['lab_collection_kit'] != null) {
      return LabCollectionKit.fromJson(res.data['lab_collection_kit']);
    }
    
    throw Exception('Failed to update collection kit');
  }

  Future<void> deleteKit(int id) async {
    final dio = await _authedDio();
    await dio.delete('/v1/lab_collection_kits/$id');
  }
}
