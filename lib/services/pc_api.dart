import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/api_client.dart';
import '../models/pc.dart';

class PCApi {
  PCApi({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<Dio> _authedDio() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final dio = _api.raw;
    dio.options.headers['Authorization'] = 'Bearer $token';
    return dio;
  }

  Future<List<PC>> listPCs() async {
    final dio = await _authedDio();
    final res = await dio.get('/v1/pcs/list');
    
    if (res.data != null && res.data['pcs'] != null) {
      final List<dynamic> pcsJson = res.data['pcs'];
      return pcsJson.map((json) => PC.fromJson(json)).toList();
    }
    
    return [];
  }

  Future<PC> createPC(Map<String, dynamic> pcData) async {
    final dio = await _authedDio();
    final res = await dio.post('/v1/pcs/create', data: pcData);
    
    if (res.data != null && res.data['pc'] != null) {
      return PC.fromJson(res.data['pc']);
    }
    
    throw Exception('Failed to create PC');
  }
}
