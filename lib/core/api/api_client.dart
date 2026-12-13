import 'package:dio/dio.dart';

import 'api_config.dart';

class ApiClientException implements Exception {
  final String message;
  final bool isConnectionError;
  ApiClientException(this.message, {this.isConnectionError = false});

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({String baseUrl = ApiConfig.baseUrl})
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ));

  final Dio _dio;

  Dio get raw => _dio;

  Future<Map<String, dynamic>> login({
    required String hospitalUid,
    required String username,
    required String password,
    String? location,
    String? publicIp,
    String? deviceName,
  }) async {
    try {
      final response = await _dio.post(
        '/v1/login',
        data: {
          'hospital_uid': hospitalUid,
          'username': username,
          'password': password,
          'location': location ?? '',
          'public_ip': publicIp ?? '',
          'device_name': deviceName ?? '',
        },
      );

      final responseData = response.data as Map<String, dynamic>;

      if (responseData['status'] == 'success') {
        return responseData['data'] as Map<String, dynamic>;
      } else {
        final message = responseData['message']?.toString() ?? 'Login failed';
        final details = responseData['details']?.toString() ?? '';
        throw ApiClientException('$message${details.isNotEmpty ? ': $details' : ''}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw ApiClientException(
          'Unable to connect to the server. Please check your internet connection or try again later.',
          isConnectionError: true,
        );
      }
      if (e.response != null) {
        final data = e.response?.data as Map<String, dynamic>?;
        if (data != null) {
          if (data['status'] == 'error') {
            final message = data['message']?.toString() ?? 'Server error';
            final details = data['details']?.toString() ?? '';
            throw ApiClientException('$message${details.isNotEmpty ? ': $details' : ''}');
          }
          if (data.containsKey('error')) {
            throw ApiClientException(data['error'].toString());
          }
        }
        throw ApiClientException('Server error. Please try again later.');
      }
      throw ApiClientException('Something went wrong. Please try again.');
    } catch (_) {
      throw ApiClientException('Something went wrong. Please try again.');
    }
  }

  Future<Map<String, dynamic>> verifyHospital(String uid, String password) async {
    try {
      final response = await _dio.post(
        '/v1/hospital_verification',
        data: {'hospital_uid': uid, 'password': password},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw ApiClientException(
          'Unable to connect to the server. Please check your internet connection or try again later.',
          isConnectionError: true,
        );
      }
      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map && data.containsKey('error')) {
          throw ApiClientException(data['error'].toString());
        }
        throw ApiClientException('Server error. Please try again later.');
      }
      throw ApiClientException('Something went wrong. Please try again.');
    } catch (_) {
      throw ApiClientException('Something went wrong. Please try again.');
    }
  }
}
