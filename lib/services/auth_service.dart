import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';
import '../core/api/api_client.dart';

class AuthService {
  final _api = ApiClient();

  Future<String?> _getCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return '${position.latitude},${position.longitude}';
    } catch (_) {
      return null;
    }
  }

  Future<String?> _getPublicIp() async {
    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
      ));
      final response = await dio.get('https://api.ipify.org?format=json');
      final data = response.data;
      if (data is Map && data['ip'] is String && (data['ip'] as String).isNotEmpty) {
        return data['ip'] as String;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _getDeviceName() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        final browserName = webInfo.browserName.name;
        final userAgentText = (webInfo.userAgent?.isNotEmpty ?? false) ? ' - ${webInfo.userAgent}' : '';
        return '$browserName$userAgentText'.trim();
      }
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final androidInfo = await deviceInfo.androidInfo;
          return '${androidInfo.manufacturer} ${androidInfo.model}'.trim();
        case TargetPlatform.iOS:
          final iosInfo = await deviceInfo.iosInfo;
          if (iosInfo.name.isNotEmpty) {
            return iosInfo.name;
          }
          return iosInfo.utsname.machine.isNotEmpty ? iosInfo.utsname.machine : 'iOS';
        case TargetPlatform.macOS:
          final macOsInfo = await deviceInfo.macOsInfo;
          if (macOsInfo.computerName.isNotEmpty) {
            return macOsInfo.computerName;
          }
          return macOsInfo.model.isNotEmpty ? macOsInfo.model : 'macOS';
        case TargetPlatform.windows:
          final windowsInfo = await deviceInfo.windowsInfo;
          return windowsInfo.computerName.isNotEmpty ? windowsInfo.computerName : 'Windows';
        case TargetPlatform.linux:
          final linuxInfo = await deviceInfo.linuxInfo;
          if (linuxInfo.prettyName.isNotEmpty) {
            return linuxInfo.prettyName;
          }
          return linuxInfo.name.isNotEmpty ? linuxInfo.name : 'Linux';
        default:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final hospitalUid = prefs.getString('hospital_uid');
    final hospitalAddress = prefs.getString('hospital_address') ?? '';
    final deviceLocation = await _getCurrentLocation();
    final publicIp = await _getPublicIp();
    final deviceName = await _getDeviceName();
    final loginLocation = deviceLocation ?? (hospitalAddress.isNotEmpty ? hospitalAddress : 'unknown');

    if (hospitalUid == null || hospitalUid.isEmpty) {
      throw Exception('Hospital UID not found. Please complete setup first.');
    }

    final result = await _api.login(
      hospitalUid: hospitalUid,
      username: username,
      password: password,
      location: loginLocation,
      publicIp: publicIp,
      deviceName: deviceName,
    );

    if (result['token'] == null || (result['token'] as String).isEmpty) {
      throw Exception('Invalid response from server - missing or empty token.');
    }

    final token = result['token'] as String;
    final userId = result['id'] as int?;
    final userName = result['name'] as String?;
    final userUsername = result['username'] as String?;
    final profilePic = result['profile_pic'] as String?;
    final roles = result['roles'] as List<dynamic>?;
    final permissions = result['permissions'] as List<dynamic>?;
    final type = result['type'] as String?;
    final expired = result['expired'] as bool? ?? false;
    final expiresAt = result['expires_at'] as String?;

    await prefs.setString('auth_token', token);
    if (userId != null) {
      await prefs.setInt('user_id', userId);
    }
    if (type != null && type.isNotEmpty) {
      await prefs.setString('auth_type', type);
    }
    if (userName != null && userName.isNotEmpty) {
      await prefs.setString('user_name', userName);
    }
    if (userUsername != null && userUsername.isNotEmpty) {
      await prefs.setString('user_username', userUsername);
    }
    if (profilePic != null) {
      await prefs.setString('user_profile_pic', profilePic);
    } else {
      await prefs.remove('user_profile_pic');
    }
    if (roles != null) {
      await prefs.setString('user_roles', jsonEncode(roles));
    }
    if (permissions != null) {
      await prefs.setString('user_permissions', jsonEncode(permissions));
    }
    // Store expiry info returned by server (if any)
    await prefs.setBool('auth_expired', expired);
    if (expiresAt != null && expiresAt.isNotEmpty) {
      await prefs.setString('auth_expires_at', expiresAt);
    } else {
      await prefs.remove('auth_expires_at');
    }

    // If hospital is expired, clear roles and permissions to avoid showing protected UI
    if (expired) {
      await prefs.setString('user_roles', jsonEncode(<String>[]));
      await prefs.setString('user_permissions', jsonEncode(<String>[]));
    }

    return true;
  }
}
