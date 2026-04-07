import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:fixnum/fixnum.dart';
import '../constants/app_constants.dart';
import '../../data/models/chat_message_model.dart';
import '../../protos/chat_proto.dart';

/// WebSocket服务类，使用Protobuf进行通信
class WebSocketService {
  static WebSocketChannel? _channel;
  static bool _isConnected = false;
  static final StreamController<ChatMessage> _messageStreamController =
      StreamController<ChatMessage>.broadcast();
  static final StreamController<Map<String, dynamic>>
  _notificationStreamController =
      StreamController<Map<String, dynamic>>.broadcast();
  static String? _currentRoomId;
  static String? _currentUserId;
  static String? _lastTempToken;
  static int _retryCount = 0;
  static const int _maxRetries = 3;
  static Timer? _retryTimer;

  /// 获取消息流
  static Stream<ChatMessage> get messageStream =>
      _messageStreamController.stream;

  /// 获取通知流
  static Stream<Map<String, dynamic>> get notificationStream =>
      _notificationStreamController.stream;

  /// 连接WebSocket
  static Future<bool> connect({
    String? tempToken,
    String? userId,
    String? roomId,
  }) async {
    // 每次建立新连接前断开旧连接，但保留房间ID以便重试使用
    disconnect(preserveRoomId: true);

    _lastTempToken = tempToken;
    _retryCount = 0;
    // 保存房间ID，用于观察者模式连接
    if (roomId != null) {
      _currentRoomId = roomId;
      debugPrint('Saving room ID: $_currentRoomId');
    }
    return _connectWithRetry(tempToken, userId, roomId);
  }

  /// 带有重试机制的连接方法
  static Future<bool> _connectWithRetry(
    String? tempToken,
    String? userId,
    String? roomId,
  ) async {
    try {
      // 保存用户ID
      _currentUserId = userId;
      debugPrint('Setting current user ID: $_currentUserId');

      // 确保房间ID正确保存
      if (roomId != null) {
        _currentRoomId = roomId;
        debugPrint('Saving room ID in _retryConnect: $_currentRoomId');
      }

      // 确保有房间ID
      String? effectiveRoomId = roomId ?? _currentRoomId;
      if (effectiveRoomId == null) {
        debugPrint(
          'Error: No room ID provided, cannot build correct WebSocket URL',
        );
        return false;
      }

      // 构建WebSocket URL，roomId放在路径中
      String wsUrl =
          '${AppConstants.wsBaseUrl}/api/v1/ws/chat-bin/$effectiveRoomId';
      debugPrint('Building WebSocket URL path: $wsUrl');

      // 构建查询参数
      final queryParams = <String, String>{};

      // 添加token参数（如果有）
      if (tempToken != null && tempToken.isNotEmpty) {
        queryParams['token'] = tempToken;
        debugPrint('Adding token to query parameters');
      } else {
        // 空token表示以观察者模式连接
        debugPrint(
          'Connecting with empty token, entering chat room as observer',
        );
      }

      // 添加查询参数到URL
      if (queryParams.isNotEmpty) {
        final params = queryParams.entries
            .map((e) => '${e.key}=${e.value}')
            .join('&');
        wsUrl += '?$params';
        debugPrint('Adding query parameters to URL: $params');
      }

      // 先断开现有连接（如果有）
      if (_channel != null) {
        _channel?.sink.close();
        _channel = null;
        _isConnected = false;
      }

      // 创建连接
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      // 等待连接建立
      await Future.delayed(Duration(milliseconds: 100));

      // 立即将连接状态设为true，因为WebSocketChannel.connect会立即返回
      _isConnected = true;

      _channel!.stream.listen(
        _handleProtobufMessage,
        onError: (error) {
          debugPrint('WebSocket error: $error');
          _handleConnectionError(tempToken, userId);
        },
        onDone: () {
          debugPrint('WebSocket connection closed');
          _handleConnectionClosed(tempToken, userId);
        },
      );

      debugPrint('WebSocket connected (using native binary endpoint)');
      return true;
    } catch (e) {
      debugPrint('WebSocket connection failed: $e');
      return _handleConnectionError(tempToken, userId);
    }
  }

  /// 处理连接错误
  static bool _handleConnectionError(String? tempToken, String? userId) {
    _isConnected = false;
    _channel = null;

    // 重试连接，传递当前房间ID
    return _retryConnection(tempToken, userId);
  }

  /// 处理连接关闭
  static void _handleConnectionClosed(String? tempToken, String? userId) {
    _isConnected = false;
    _channel = null;
    // 不要清除currentUserId和currentRoomId，以便重试时使用

    // 重试连接，传递当前房间ID
    _retryConnection(tempToken, userId);
  }

  /// 重试连接
  static bool _retryConnection(String? tempToken, String? userId) {
    _retryCount++;
    if (_retryCount <= _maxRetries) {
      debugPrint(
        'WebSocket connection failed, retrying $_retryCount/$_maxRetries',
      );
      debugPrint('Room ID during retry: $_currentRoomId');

      // 延迟后重试连接，传递当前房间ID
      _retryTimer = Timer(Duration(seconds: _retryCount), () {
        _connectWithRetry(tempToken, userId, _currentRoomId);
      });

      return true; // 表示会重试连接
    } else {
      debugPrint('WebSocket connection failed, max retries reached');
      return false; // 表示重试失败
    }
  }

  /// 断开WebSocket连接
  static void disconnect({bool preserveRoomId = false}) {
    if (_currentRoomId != null) {
      leaveRoom(_currentRoomId!);
    }

    // 取消重试定时器
    _retryTimer?.cancel();
    _retryTimer = null;
    _retryCount = 0;

    _channel?.sink.close();
    _channel = null;
    _isConnected = false;

    // 只有明确不需要保留房间ID时才清空
    if (!preserveRoomId) {
      _currentRoomId = null;
    }

    _currentUserId = null;
    _lastTempToken = null;
    debugPrint('WebSocket disconnected');
  }

  /// 处理接收到的protobuf消息
  static void _handleProtobufMessage(dynamic message) {
    debugPrint('Received WebSocket message, type: ${message.runtimeType}');

    if (message is Uint8List) {
      // 处理二进制protobuf消息
      try {
        final chatResponse = ChatResponseProto.fromBuffer(message);
        if (chatResponse.success) {
          if (chatResponse.payload is ChatMessageProto) {
            final messageProto = chatResponse.payload as ChatMessageProto;
            final chatMessage = _convertProtoToModel(messageProto);
            _messageStreamController.add(chatMessage);
          } else if (chatResponse.payload is JoinRoomResponseProto) {
            final joinResponse = chatResponse.payload as JoinRoomResponseProto;
            debugPrint('Join room response: ${joinResponse.message}');
          } else if (chatResponse.payload is LeaveRoomResponseProto) {
            final leaveResponse =
                chatResponse.payload as LeaveRoomResponseProto;
            debugPrint('Leave room response: ${leaveResponse.message}');
          }
        } else {
          debugPrint('Protobuf operation failed: ${chatResponse.errorMessage}');
        }
      } catch (e) {
        debugPrint('Failed to parse protobuf message: $e');
      }
    } else if (message is String) {
      debugPrint('Received text message: $message');
      // 如果是文本消息，尝试解析为JSON
      try {
        final jsonData = json.decode(message);
        debugPrint('JSON message content: $jsonData');
      } catch (e) {
        debugPrint('Failed to parse text message: $e');
      }
    } else {
      debugPrint('Received unknown message type: $message');
    }
  }

  /// 发送消息到聊天室
  static Future<void> sendChatMessage(String roomId, String content) async {
    if (_channel == null) {
      throw Exception('WebSocket not connected');
    }

    // 使用protobuf格式
    final request = SendMessageRequestProto(
      roomId: Int64.parseInt(roomId),
      content: content,
    );

    // 包装为WebSocket消息
    final webSocketMessage = WebSocketMessageProto(
      type: 'SEND_MESSAGE',
      payload: request.toBuffer(),
    );

    // 发送二进制数据
    _channel!.sink.add(webSocketMessage.toBuffer());
    debugPrint('Sending protobuf message to chat room $roomId: $content');
  }

  /// 发送消息到聊天室（sendMessage的别名）
  static Future<void> sendMessage(String roomId, String content) async {
    return sendChatMessage(roomId, content);
  }

  /// 加入聊天室
  static Future<void> joinRoom(String roomId) async {
    if (_channel == null) {
      debugPrint('WebSocket not connected, cannot join chat room: $roomId');
      return;
    }

    _currentRoomId = roomId;

    // 使用protobuf格式
    final request = JoinRoomRequestProto(roomId: Int64.parseInt(roomId));

    final webSocketMessage = WebSocketMessageProto(
      type: 'JOIN_ROOM',
      payload: request.toBuffer(),
    );

    _channel!.sink.add(webSocketMessage.toBuffer());
    debugPrint('Joining chat room: $roomId');
  }

  /// 离开聊天室
  static Future<void> leaveRoom(String roomId) async {
    if (_channel == null) {
      debugPrint('WebSocket not connected, cannot leave chat room: $roomId');
      return;
    }

    // 使用protobuf格式
    final request = LeaveRoomRequestProto(roomId: Int64.parseInt(roomId));

    final webSocketMessage = WebSocketMessageProto(
      type: 'LEAVE_ROOM',
      payload: request.toBuffer(),
    );

    _channel!.sink.add(webSocketMessage.toBuffer());

    if (_currentRoomId == roomId) {
      _currentRoomId = null;
    }
    debugPrint('Leaving chat room: $roomId');
  }

  /// 订阅聊天室消息
  static void subscribeToRoom(String roomId) {
    if (_channel == null) return;

    // 使用protobuf格式
    final webSocketMessage = WebSocketMessageProto(
      type: 'SUBSCRIBE',
      payload: Uint8List.fromList(utf8.encode('/topic/chat-room/$roomId')),
    );

    _channel!.sink.add(webSocketMessage.toBuffer());
    debugPrint('Subscribing to chat room messages: $roomId');
  }

  /// 取消订阅聊天室消息
  static void unsubscribeFromRoom(String roomId) {
    if (_channel == null) return;

    final webSocketMessage = WebSocketMessageProto(
      type: 'UNSUBSCRIBE',
      payload: Uint8List.fromList(utf8.encode('/topic/chat-room/$roomId')),
    );

    _channel!.sink.add(webSocketMessage.toBuffer());
    debugPrint('Unsubscribing from chat room messages: $roomId');
  }

  /// 订阅个人通知
  static Future<void> subscribeToNotifications(String userId) async {
    if (_channel == null) {
      debugPrint(
        'WebSocket not connected, cannot subscribe to personal notifications',
      );
      return;
    }

    _currentUserId = userId;

    final webSocketMessage = WebSocketMessageProto(
      type: 'SUBSCRIBE',
      payload: Uint8List.fromList(
        utf8.encode('/user/$userId/queue/notifications'),
      ),
    );

    _channel!.sink.add(webSocketMessage.toBuffer());
    debugPrint('Subscribing to personal notifications: $userId');
  }

  /// 取消订阅个人通知
  static void unsubscribeFromNotifications() {
    if (_channel == null || _currentUserId == null) return;

    final webSocketMessage = WebSocketMessageProto(
      type: 'UNSUBSCRIBE',
      payload: Uint8List.fromList(
        utf8.encode('/user/$_currentUserId/queue/notifications'),
      ),
    );

    _channel!.sink.add(webSocketMessage.toBuffer());
    _currentUserId = null;
    debugPrint('Unsubscribing from personal notifications');
  }

  /// 将protobuf消息转换为模型
  static ChatMessage _convertProtoToModel(ChatMessageProto proto) {
    // 获取当前用户ID进行比较
    final currentUserId = _currentUserId;
    final senderId = proto.senderId.toString();
    final isSentByUser = currentUserId != null && senderId == currentUserId;

    debugPrint(
      '消息转换: senderId=$senderId, currentUserId=$currentUserId, isSentByUser=$isSentByUser',
    );

    return ChatMessage(
      id: proto.id.toString(),
      roomId: proto.roomId.toString(),
      senderId: senderId,
      content: proto.content,
      messageType: _messageTypeToString(proto.messageType),
      senderName: proto.senderName,
      senderAvatar: proto.senderAvatar,
      createdAt: DateTime.parse(proto.timestamp),
      updatedAt: DateTime.parse(proto.timestamp),
      isSentByUser: isSentByUser,
    );
  }

  /// 将MessageType枚举转换为字符串
  static String _messageTypeToString(MessageType type) {
    switch (type) {
      case MessageType.TEXT:
        return 'TEXT';
      case MessageType.IMAGE:
        return 'IMAGE';
      case MessageType.SYSTEM:
        return 'SYSTEM';
      default:
        return 'TEXT';
    }
  }

  /// 检查连接状态
  /// 注意：对于观察者模式，我们允许连接状态显示为已连接，即使连接可能已经关闭
  /// 因为服务器可能会自动处理观察者模式的连接，即使WebSocket连接显示关闭，仍然可以收到消息
  static bool get isConnected {
    // 对于观察者模式（空token），我们假设连接是活跃的，除非明确知道它已关闭
    // 这是因为服务器可能会自动处理观察者模式的连接
    return _channel != null;
  }

  /// 获取当前聊天室ID
  static String? get currentRoomId => _currentRoomId;

  /// 获取当前用户ID
  static String? get currentUserId => _currentUserId;
}
