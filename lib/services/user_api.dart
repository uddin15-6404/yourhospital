import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api/api_client.dart';
import '../models/user.dart';

class UserApi {
  UserApi({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<Dio> _authedDio() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final dio = _api.raw;
    dio.options.headers['Authorization'] = 'Bearer $token';
    return dio;
  }

  Future<List<User>> getUsers() async {
    final dio = await _authedDio();
    try {
      final response = await dio.get('/v1/users');
      if (response.data is List) {
        return (response.data as List)
            .map((json) => User.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('error')) {
          throw Exception(data['error'].toString());
        }
      }
      throw Exception('Failed to fetch users: ${e.message}');
    }
  }

  Future<User> saveUser(User user) async {
    final dio = await _authedDio();
    try {
      final response = await dio.post('/v1/users', data: user.toJson());
      return User.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('error')) {
          throw Exception(data['error'].toString());
        }
      }
      throw Exception('Failed to save user: ${e.message}');
    }
  }

  Future<User> getProfile() async {
    final dio = await _authedDio();
    try {
      final response = await dio.get('/v1/users/profile');
      return User.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('error')) {
          throw Exception(data['error'].toString());
        }
      }
      throw Exception('Failed to fetch profile: ${e.message}');
    }
  }

  Future<User> updateProfile({
    required String name,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
    String? currentPassword,
    String? newPassword,
  }) async {
    final dio = await _authedDio();
    try {
      final data = FormData();
      data.fields.add(MapEntry('name', name));

      if (fileBytes != null && fileName != null) {
        data.files.add(
          MapEntry(
            'profile_pic',
            MultipartFile.fromBytes(fileBytes, filename: fileName),
          ),
        );
      } else if (filePath != null && filePath.isNotEmpty) {
        data.files.add(
          MapEntry(
            'profile_pic',
            await MultipartFile.fromFile(filePath, filename: fileName ?? filePath.split('/').last),
          ),
        );
      }
      if (currentPassword != null && currentPassword.isNotEmpty) {
        data.fields.add(MapEntry('current_password', currentPassword));
      }
      if (newPassword != null && newPassword.isNotEmpty) {
        data.fields.add(MapEntry('new_password', newPassword));
      }

      final response = await dio.post('/v1/users/profile', data: data);
      return User.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      // Provide more detailed error information for debugging and UI feedback
      final status = e.response?.statusCode;
      final data = e.response?.data;
      // If backend returned structured error, forward it
      if (data is Map && data.containsKey('error')) {
        throw Exception(data['error'].toString());
      }
      final respSummary = 'status=${status ?? 'unknown'} body=${data ?? 'empty'}';
      final msg = e.message ?? 'no message';
      throw Exception('Failed to update profile: $respSummary msg=$msg');
    }
  }

  Future<User> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final dio = await _authedDio();
    try {
      final response = await dio.post('/v1/users/profile', data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      });
      return User.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('error')) {
          throw Exception(data['error'].toString());
        }
      }
      throw Exception('Failed to update password: ${e.message}');
    }
  }

  Future<List<Role>> getRoles() async {
    final dio = await _authedDio();
    try {
      final response = await dio.get('/v1/roles');
      if (response.data is List) {
        return (response.data as List)
            .map((json) => Role.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('error')) {
          throw Exception(data['error'].toString());
        }
      }
      throw Exception('Failed to fetch roles: ${e.message}');
    }
  }

  Future<Role> saveRole(Role role) async {
    final dio = await _authedDio();
    try {
      final response = await dio.post('/v1/roles', data: role.toJson());
      return Role.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('error')) {
          throw Exception(data['error'].toString());
        }
      }
      throw Exception('Failed to save role: ${e.message}');
    }
  }

  Future<List<Permission>> getPermissions() async {
    final dio = await _authedDio();
    try {
      final response = await dio.get('/v1/permissions');
      if (response.data is List) {
        return (response.data as List)
            .map((json) => Permission.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('error')) {
          throw Exception(data['error'].toString());
        }
      }
      throw Exception('Failed to fetch permissions: ${e.message}');
    }
  }
}
