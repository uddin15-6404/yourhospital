import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthUtils {
  /// Returns list of user permissions from SharedPreferences
  static Future<List<String>> getPermissions() async {
    final prefs = await SharedPreferences.getInstance();
    final permsJson = prefs.getString('user_permissions');
    if (permsJson == null || permsJson.isEmpty) return [];
    try {
      final List<dynamic> permsList = jsonDecode(permsJson);
      return permsList.cast<String>();
    } catch (e) {
      return [];
    }
  }

  /// Returns user name from SharedPreferences
  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name') ?? 'User';
  }

  /// Returns user profile picture from SharedPreferences
  static Future<String?> getProfilePic() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_profile_pic');
  }

  /// Sets user profile picture in SharedPreferences
  static Future<void> setProfilePic(String? path) async {
    final prefs = await SharedPreferences.getInstance();
    if (path == null || path.isEmpty) {
      await prefs.remove('user_profile_pic');
    } else {
      await prefs.setString('user_profile_pic', path);
    }
  }

  /// Sets user name in SharedPreferences
  static Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
  }

  /// Returns hospital uid from SharedPreferences
  static Future<String> getHospitalUid() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('hospital_uid') ?? '';
  }

  /// Returns user ID from SharedPreferences
  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  /// Returns list of user roles from SharedPreferences
  static Future<List<String>> getRoles() async {
    final prefs = await SharedPreferences.getInstance();
    final rolesJson = prefs.getString('user_roles');
    if (rolesJson == null || rolesJson.isEmpty) return [];
    try {
      final List<dynamic> rolesList = jsonDecode(rolesJson);
      return rolesList.cast<String>();
    } catch (e) {
      return [];
    }
  }

  /// Check if user has specific permission
  static Future<bool> hasPermission(String permission) async {
    final permissions = await getPermissions();
    return permissions.contains(permission);
  }

  /// Check if user is admin (has 'admin' role)
  static Future<bool> isAdmin() async {
    final roles = await getRoles();
    return roles.contains('admin');
  }

  /// Clear all auth data
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_name');
    await prefs.remove('user_username');
    await prefs.remove('user_roles');
    await prefs.remove('user_permissions');
    await prefs.remove('auth_type');
    await prefs.remove('auth_expired');
    await prefs.remove('auth_expires_at');
  }

  /// Returns expiry timestamp set by the server (RFC3339 string) or null
  static Future<DateTime?> getExpiry() async {
    final prefs = await SharedPreferences.getInstance();
    final ts = prefs.getString('auth_expires_at');
    if (ts == null || ts.isEmpty) return null;
    try {
      return DateTime.parse(ts).toLocal();
    } catch (e) {
      return null;
    }
  }

  /// Whether the server marked the hospital as expired during last login
  static Future<bool> isExpired() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('auth_expired') ?? false;
  }
}
