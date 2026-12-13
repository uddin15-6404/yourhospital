import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../core/api/api_config.dart';
import '../models/chat_message.dart';
import 'auth_utils.dart';

class MessagingService {
  MessagingService._();
  static final MessagingService instance = MessagingService._();

  WebSocketChannel? _channel;
  final _messageController = StreamController<ChatMessage>.broadcast();
  final _presenceController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<ChatMessage> get messages => _messageController.stream;
  Stream<Map<String, dynamic>> get presenceUpdates =>
      _presenceController.stream;

  Timer? _reconnectTimer;
  int? _currentUserId;
  final _dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));

  Future<void> start({String baseUrl = ApiConfig.baseUrl}) async {
    _dio.options.baseUrl = baseUrl;
    _currentUserId = await AuthUtils.getUserId();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final hospitalUid = prefs.getString('hospital_uid');

    if (token == null || hospitalUid == null) return;

    await _connect(baseUrl, token, hospitalUid);
  }

  Future<void> _connect(
    String baseUrl,
    String token,
    String hospitalUid,
  ) async {
    _reconnectTimer?.cancel();

    // Ensure we use the correct path registered in the backend (/v1/ws)
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final wsUrl = '${base.replaceFirst('http', 'ws')}/v1/ws';

    try {
      debugPrint('Connecting to WebSocket: $wsUrl');
      _channel = IOWebSocketChannel.connect(
        Uri.parse(wsUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'X-Hospital-UID': hospitalUid,
        },
      );

      _channel!.stream.listen(
        (data) {
          _handleMessage(data);
        },
        onDone: () {
          debugPrint('WebSocket connection closed.');
          _scheduleReconnect(baseUrl, token, hospitalUid);
        },
        onError: (e) {
          debugPrint('WebSocket error: $e');
          _scheduleReconnect(baseUrl, token, hospitalUid);
        },
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint('WebSocket connection failed: $e');
      _scheduleReconnect(baseUrl, token, hospitalUid);
    }
  }

  void _handleMessage(dynamic data) {
    try {
      final json = jsonDecode(data as String);
      final type = json['type'] as String?;

      if (type == 'chat_message') {
        final message = ChatMessage.fromJson(json, _currentUserId ?? 0);
        _messageController.add(message);

        if (!message.isMe && message.id != null) {
          updateMessageStatus(message.id!, 'delivered');
        }
      } else if (type == 'presence_update') {
        _presenceController.add(json);
      }
    } catch (e) {
      // Ignore invalid messages
    }
  }

  void _scheduleReconnect(String baseUrl, String token, String hospitalUid) {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      _connect(baseUrl, token, hospitalUid);
    });
  }

  void sendMessage({
    required int chatId,
    required String content,
    String type = 'text',
    String? mediaPath,
  }) {
    if (_channel == null || _currentUserId == null) return;

    final message = {
      'type': 'chat_message',
      'chat_id': chatId,
      'message': content,
      'message_type': type,
      'media_path': mediaPath,
    };

    _channel!.sink.add(jsonEncode(message));
  }

  void updateMessageStatus(int messageId, String status) {
    if (_channel == null) return;
    _channel!.sink.add(
      jsonEncode({
        'type': 'message_status',
        'message_id': messageId,
        'status': status,
      }),
    );
  }

  void createChat({
    required String chatType,
    required List<int> participants,
    String? name,
    String? description,
    String? avatar,
  }) {
    if (_channel == null) return;
    _channel!.sink.add(
      jsonEncode({
        'type': 'create_chat',
        'chat_type': chatType,
        'participants': participants,
        'name': name,
        'description': description,
        'avatar': avatar,
      }),
    );
  }

  Future<List<ChatMessage>> getHistory({
    int? chatId,
    int? receiverId,
    int limit = 50,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) return [];

    try {
      final response = await _dio.get(
        '/v1/messages/history',
        queryParameters: {
          'chat_id': chatId,
          'receiver_id': receiverId,
          'limit': limit,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.data is List) {
        return (response.data as List)
            .map((json) => ChatMessage.fromJson(json, _currentUserId ?? 0))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<int?> getOrCreatePrivateChat(int receiverId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) return null;

    try {
      final response = await _dio.post(
        '/v1/chats/private',
        data: {'receiver_id': receiverId},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.data != null && response.data['id'] != null) {
        return (response.data['id'] as num).toInt();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  void stop() {
    _reconnectTimer?.cancel();
    _channel?.sink.close();
  }
}
