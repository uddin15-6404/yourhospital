import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/api_client.dart';
import '../db/database.dart';
import '../models/invoice_template.dart';

class InvoiceTemplateSyncService {
  InvoiceTemplateSyncService._();

  static final InvoiceTemplateSyncService instance = InvoiceTemplateSyncService._();

  final ApiClient _apiClient = ApiClient();
  final Dio _dio = Dio();
  Timer? _timer;
  bool _running = false;

  void start({Duration interval = const Duration(minutes: 5)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => syncTemplates());
    // fire immediately
    unawaited(syncTemplates());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> syncTemplates() async {
    if (_running) return;
    _running = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) return;

      final response = await _apiClient.raw.get(
        '/v1/invoice_templates',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        final templates = data.map((json) => InvoiceTemplate.fromJson(json)).toList();

        for (final template in templates) {
          // Check for old path to delete later
          final existing = await DatabaseHelper.instance.getInvoiceTemplateByType(template.type);
          final oldPath = existing?['background_path'] as String?;

          // Save metadata to local DB
          await DatabaseHelper.instance.saveInvoiceTemplate(template.toJson());

          if (template.backgroundPath != null && template.backgroundPath!.isNotEmpty) {
            await _downloadIfMissing(template.backgroundPath!);
            
            // If path changed, delete the old file
            if (oldPath != null && oldPath.isNotEmpty && oldPath != template.backgroundPath) {
              await _deleteLocalFile(oldPath);
            }
          }
        }
      }
    } catch (e) {
      // ignore errors during background sync
    } finally {
      _running = false;
    }
  }

  Future<void> _deleteLocalFile(String remotePath) async {
    try {
      final file = await getLocalFile(remotePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // ignore deletion errors
    }
  }

  Future<void> _downloadIfMissing(String remotePath) async {
    try {
      final localFile = await getLocalFile(remotePath);
      if (await localFile.exists()) {
        return; // Already exists locally
      }

      // Ensure directory exists
      await localFile.parent.create(recursive: true);

      // Construct full URL
      // We assume the server serves static files from the root or /uploads
      final baseUrl = _apiClient.raw.options.baseUrl;
      final url = p.join(baseUrl, remotePath).replaceAll('\\', '/');
      if (!url.startsWith('http')) {
        // Handle case where baseUrl might be missing protocol or something
      }

      await _dio.download(url, localFile.path);
    } catch (e) {
      // ignore download errors
    }
  }

  Future<File> getLocalFile(String remotePath) async {
    final appDir = await getApplicationSupportDirectory(); // More secure, hidden folder
    final localPath = p.join(appDir.path, remotePath);
    return File(localPath);
  }

  Future<String?> getLocalPath(String? remotePath) async {
    if (remotePath == null || remotePath.isEmpty) return null;
    final file = await getLocalFile(remotePath);
    if (await file.exists()) {
      return file.path;
    }
    return null;
  }
}
