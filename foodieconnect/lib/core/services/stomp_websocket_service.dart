import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import 'package:foodieconnect/generated/translations.g.dart';
import 'package:fixnum/fixnum.dart';
import '../constants/app_constants.dart';
import '../../data/models/chat_message_model.dart';
import '../../protos/chat_proto.dart';

/// STOMP WebSocket service，for real time 聊天
class StompWebSocketService {
  static StompClient? _stompClient;
  static String? _currentRoomId;
  static String? _currentUserId;

  // 消流控制器
  static final StreamController<ChatMessage> _messageStreamController =
      StreamController<ChatMessage>.broadcast();
  static final StreamController<Map<String, dynamic>>
  _notificationStreamController =
      StreamController<Map<String, dynamic>>.broadcast();
  static final StreamController<Map<String, dynamic>>
  _connectionStateController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// 获取消息流
  static Stream<ChatMessage> get messageStream =>
      _messageStreamController.stream;

  /// 获取通知流
  static Stream<Map<String, dynamic>> get notificationStream =>
      _notificationStreamController.stream;

  /// 获取连接状态流
  static Stream<Map<String, dynamic>> get connectionStateStream =>
      _connectionStateController.stream;

  /// 连接STOMP WebSocket
  static Future<void> connect(String tempToken, {String? userId}) async {
    try {
      _currentUserId = userId;

      final wsUrl = '${AppConstants.wsBaseUrl}/api/v1/ws/chat';
      debugPrint('Attempting to connect STOMP WebSocket: $wsUrl');

      _stompClient = StompClient(
        config: StompConfig(
          url: wsUrl,
          onConnect: _onConnect,
          onDisconnect: _onDisconnect,
          onWebSocketError: _onWebSocketError,
          stompConnectHeaders: {
            'Authorization': 'Bearer $tempToken',
            'accept-version': '1.1,1.0',
            'heart-beat': '10000,10000',
          },
          webSocketConnectHeaders: {'Authorization': 'Bearer $tempToken'},
        ),
      );

      _stompClient!.activate();

      debugPrint('STOMP WebSocket connection started');
    } catch (e) {
      debugPrint('STOMP WebSocket connection failed: $e');

      _connectionStateController.add({
        'connected': false,
        'error': t.chat.stompConnectFailed(error: ''),
      });
      rethrow;
    }
  }

  /// 连接成功回调
  static void _onConnect(StompFrame frame) {
    debugPrint('STOMP WebSocket connected successfully');
    _connectionStateController.add({
      'connected': true,
      'message': t.chat.stompConnected,
    });

    // 如果已加入聊天室，重新订阅
    if (_currentRoomId != null) {
      subscribeToRoom(_currentRoomId!);
    }

    // 订阅个人通知
    if (_currentUserId != null) {
      // 延迟订阅，确保连接完全建立
      Future.delayed(const Duration(milliseconds: 500), () {
        if (_stompClient?.connected == true) {
          subscribeToNotifications(_currentUserId!);
        }
      });
    }
  }

  /// 连接断开回调
  static void _onDisconnect(StompFrame frame) {
    debugPrint('STOMP WebSocket disconnected');
    _connectionStateController.add({
      'connected': false,
      'message': t.chat.stompDisconnected,
    });
  }

  /// WebSocket错误回调
  static void _onWebSocketError(dynamic error) {
    debugPrint('WebSocket error: $error');
    _connectionStateController.add({
      'connected': false,
      'error': t.chat.stompConnectFailed(error: error.toString()),
    });
  }

  /// 断开STOMP连接
  static void disconnect() {
    if (_currentRoomId != null) {
      leaveRoom(_currentRoomId!);
    }

    _stompClient?.deactivate();
    _stompClient = null;
    _currentRoomId = null;
    _currentUserId = null;

    debugPrint('STOMP WebSocket disconnected');
  }

  /// 发送消息到聊天室
  static void sendMessage(String roomId, String content) {
    if (_stompClient?.connected == true) {
      // 使用protobuf格式
      final sendMessageRequest = SendMessageRequestProto(
        roomId: Int64.parseInt(roomId),
        content: content,
      );

      final webSocketMessage = WebSocketMessageProto(
        type: 'SEND_MESSAGE',
        payload: sendMessageRequest.toBuffer(),
      );

      // 将protobuf二进制数据转换为字符串发送
      final binaryData = webSocketMessage.toBuffer();
      final base64Data = String.fromCharCodes(binaryData);

      _stompClient!.send(
        destination: '/app/chat-room.sendMessage',
        body: base64Data,
        headers: {'content-type': 'application/x-protobuf'},
      );

      debugPrint('Sending protobuf message to chat room $roomId: $content');
    } else {
      debugPrint('STOMP not connected, cannot send message');
      throw Exception(t.chat.stompNotConnected);
    }
  }

  /// 加入聊天室
  static void joinRoom(String roomId) {
    if (_stompClient?.connected == true) {
      _currentRoomId = roomId;

      // 使用protobuf格式
      final joinRoomRequest = JoinRoomRequestProto(
        roomId: Int64.parseInt(roomId),
      );

      final webSocketMessage = WebSocketMessageProto(
        type: 'JOIN_ROOM',
        payload: joinRoomRequest.toBuffer(),
      );

      // 将protobuf二进制数据转换为字符串发送
      final binaryData = webSocketMessage.toBuffer();
      final base64Data = String.fromCharCodes(binaryData);

      _stompClient!.send(
        destination: '/app/chat-room.join',
        body: base64Data,
        headers: {'content-type': 'application/x-protobuf'},
      );

      debugPrint('Joining chat room: $roomId (using protobuf)');
    } else {
      debugPrint('STOMP not connected, cannot join chat room');
      throw Exception(t.chat.stompNotConnected);
    }
  }

  /// 离开聊天室
  static void leaveRoom(String roomId) {
    if (_stompClient?.connected == true) {
      // 使用protobuf格式
      final leaveRoomRequest = LeaveRoomRequestProto(
        roomId: Int64.parseInt(roomId),
      );

      final webSocketMessage = WebSocketMessageProto(
        type: 'LEAVE_ROOM',
        payload: leaveRoomRequest.toBuffer(),
      );

      // 将protobuf二进制数据转换为字符串发送
      final binaryData = webSocketMessage.toBuffer();
      final base64Data = String.fromCharCodes(binaryData);

      _stompClient!.send(
        destination: '/app/chat-room.leave',
        body: base64Data,
        headers: {'content-type': 'application/x-protobuf'},
      );

      debugPrint('Leaving chat room: $roomId (using protobuf)');
    }

    if (_currentRoomId == roomId) {
      _currentRoomId = null;
    }
  }

  /// 订阅聊天室消息
  static void subscribeToRoom(String roomId) {
    if (_stompClient?.connected == true) {
      _currentRoomId = roomId;

      _stompClient!.subscribe(
        destination: '/topic/chat-room/$roomId',
        callback: (StompFrame frame) {
          if (frame.binaryBody != null) {
            try {
              // 解析protobuf二进制数据
              final chatResponse = ChatResponseProto.fromBuffer(
                frame.binaryBody!,
              );
              debugPrint('Received protobuf chat room message: success=${chatResponse.success}');

              if (chatResponse.success) {
                if (chatResponse.payload is ChatMessageProto) {
                  final messageProto = chatResponse.payload as ChatMessageProto;
                  final chatMessage = messageProto.toModel(
                    currentUserId: _currentUserId,
                  );
                  _messageStreamController.add(chatMessage);
                  debugPrint('Processing chat message: ${chatMessage.content}');
                } else if (chatResponse.payload is JoinRoomResponseProto) {
                  final joinResponse =
                      chatResponse.payload as JoinRoomResponseProto;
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
              debugPrint('Failed to parse protobuf chat room message: $e');
            }
          } else if (frame.body != null) {
            debugPrint('Received text message, but server should only send protobuf: ${frame.body}');
          }
        },
      );

      debugPrint("Subscribed to chat room $roomId messages (using protobuf)");
    } else {
      debugPrint('STOMP not connected, cannot subscribe to chat room messages');
    }
  }

  /// 取消订阅聊天室消息
  static void unsubscribeFromRoom(String roomId) {
    if (_stompClient?.connected == true) {
      // 注意：stomp_dart_client可能不支持直接取消订阅
      // 这里我们只清除本地状态，实际取消订阅会在断开连接时自动处理
      debugPrint("Unsubscribing from chat room $roomId messages");
    }

    if (_currentRoomId == roomId) {
      _currentRoomId = null;
    }
  }

  /// 订阅个人通知
  static void subscribeToNotifications(String userId) {
    if (_stompClient?.connected == true) {
      _currentUserId = userId;

      _stompClient!.subscribe(
        destination: '/user/queue/notifications',
        callback: (StompFrame frame) {
          if (frame.binaryBody != null) {
            try {
              // 解析protobuf二进制数据
              final chatResponse = ChatResponseProto.fromBuffer(
                frame.binaryBody!,
              );
              debugPrint('Received protobuf personal notification: success=${chatResponse.success}');

              if (chatResponse.success) {
                if (chatResponse.payload is ChatMessageProto) {
                  final messageProto = chatResponse.payload as ChatMessageProto;
                  final chatMessage = messageProto.toModel(
                    currentUserId: _currentUserId,
                  );
                  _messageStreamController.add(chatMessage);
                  debugPrint('Processing notification message: ${chatMessage.content}');
                } else {
                  // 其他类型的通知
                  final notificationData = {
                    'type': 'protobuf_notification',
                    'success': chatResponse.success,
                    'payload': chatResponse.payload?.runtimeType.toString(),
                  };
                  _notificationStreamController.add(notificationData);
                }
              } else {
                debugPrint('Protobuf notification operation failed: ${chatResponse.errorMessage}');
                _notificationStreamController.add({
                  'type': 'error',
                  'message': chatResponse.errorMessage,
                });
              }
            } catch (e) {
              debugPrint('Failed to parse protobuf personal notification: $e');
              _connectionStateController.add({
                'connected': false,
                'error': t.chat.msgParseFailed,
              });
            }
          } else if (frame.body != null) {
            debugPrint('Received text notification, but server should only send protobuf: ${frame.body}');
          }
        },
      );

      debugPrint('Subscribed to personal notifications (using protobuf)');
    } else {
      debugPrint('STOMP not connected, cannot subscribe to personal notifications');
      // 尝试重新连接并订阅
      debugPrint('Attempting to reconnect and subscribe to personal notifications');
      _retrySubscribeToNotifications(userId);
    }
  }

  /// 重试订阅个人通知
  static void _retrySubscribeToNotifications(String userId) {
    int retryCount = 0;
    const maxRetries = 3;

    Timer.periodic(const Duration(seconds: 2), (timer) {
      if (retryCount >= maxRetries || _stompClient?.connected == true) {
        timer.cancel();

        if (_stompClient?.connected == true) {
          subscribeToNotifications(userId);
        } else {
          debugPrint('Failed to retry subscribe to notifications, max retries reached');
        }
        return;
      }

      retryCount++;
      debugPrint('Retrying subscribe to notifications ($retryCount/$maxRetries)');
    });
  }

  /// 取消订阅个人通知
  static void unsubscribeFromNotifications() {
    if (_stompClient?.connected == true) {
      // 注意：stomp_dart_client可能不支持直接取消订阅
      // 这里我们只清除本地状态，实际取消订阅会在断开连接时自动处理
      debugPrint('Unsubscribing from personal notifications');
    }

    _currentUserId = null;
  }

  /// 检查连接状态
  static bool get isConnected => _stompClient?.connected == true;

  /// 获取当前聊天室ID
  static String? get currentRoomId => _currentRoomId;

  /// 获取当前用户ID
  static String? get currentUserId => _currentUserId;

  /// 释放资源
  static void dispose() {
    disconnect();
    _messageStreamController.close();
    _notificationStreamController.close();
    _connectionStateController.close();
  }
}
