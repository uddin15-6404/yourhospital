import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../core/api/api_config.dart';
import 'patient_sync_service.dart';

class PatientRealtimeService {
  PatientRealtimeService._();

  static final PatientRealtimeService instance = PatientRealtimeService._();

  WebSocketChannel? _channel;
  StreamSubscription? _sub;
  Timer? _reconnectTimer;

  /// Connects to server websocket and listens for `patients_changed` events.
  Future<void> start({
    String baseUrl = ApiConfig.baseUrl,
  }) async {
    await stop();
    await _connect(baseUrl: baseUrl);
  }

  Future<void> stop() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await _sub?.cancel();
    _sub = null;
    await _channel?.sink.close();
    _channel = null;
  }

  Future<void> _connect({required String baseUrl}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    if (token.isEmpty) return;

    final wsUrl = _toWsUrl(baseUrl, '/v1/ws');
    final channel = IOWebSocketChannel.connect(
      Uri.parse(wsUrl),
      headers: {'Authorization': 'Bearer $token'},
    );
    _channel = channel;

    _sub = channel.stream.listen(
      (msg) {
        try {
          final data = jsonDecode(msg.toString());
          if (data is Map) {
            final type = data['type']?.toString();
            if (type == 'patients_changed' ||
                type == 'consultant_invoices_changed') {
              // Someone updated on another device → pull immediately.
              unawaited(PatientSyncService.instance.syncOnce());
            }
          }
        } catch (_) {
          // ignore invalid payload
        }
      },
      onError: (_) => _scheduleReconnect(baseUrl),
      onDone: () => _scheduleReconnect(baseUrl),
      cancelOnError: true,
    );
  }

  void _scheduleReconnect(String baseUrl) {
    if (_reconnectTimer != null) return;
    _reconnectTimer = Timer(const Duration(seconds: 5), () async {
      _reconnectTimer = null;
      await _connect(baseUrl: baseUrl);
    });
  }

  static String _toWsUrl(String baseUrl, String path) {
    var url = baseUrl.trim();
    if (url.endsWith('/')) url = url.substring(0, url.length - 1);
    if (url.startsWith('https://')) {
      return 'wss://${url.substring('https://'.length)}$path';
    }
    if (url.startsWith('http://')) {
      return 'ws://${url.substring('http://'.length)}$path';
    }
    // assume http
    return 'ws://$url$path';
  }
}
