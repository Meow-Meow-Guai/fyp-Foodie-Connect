import '../../data/models/chat_message_model.dart';
import '../../features/chat/chat_repository.dart';

class ChatService {
  static final ChatRepository _repository = ChatRepository();

  /// check 聊天室 auth and get temp token
  /// return 聊天室信息和 temp token
  static Future<Map<String, dynamic>> verifyChatRoom(
    String restaurantId,
    String verificationCode,
  ) async {
    return await _repository.verifyChatRoom(restaurantId, verificationCode);
  }

  /// read only mode (no send message)
  /// return 聊天室信息 and temp token
  static Future<Map<String, dynamic>> joinAsObserver(
    String restaurantId,
  ) async {
    return await _repository.joinAsObserver(restaurantId);
  }

  /// get 聊天室信息
  static Future<Map<String, dynamic>> getRestaurantChatRoom(
    String restaurantId,
  ) async {
    return await _repository.getRestaurantChatRoom(restaurantId);
  }

  /// get 聊天室消息 list
  static Future<List<ChatMessage>> getRoomMessages(
    String roomId, {
    int page = 0,
    int size = 50,
    String? currentUserId,
  }) async {
    return await _repository.getRoomMessages(
      roomId,
      page: page,
      size: size,
      currentUserId: currentUserId,
    );
  }

  /// send 聊天室消息（HTTP，主要用于备份/ when WebSocket cant use）
  static Future<ChatMessage> sendRoomMessage(
    String roomId,
    String content,
  ) async {
    return await _repository.sendRoomMessage(roomId, content);
  }

  /// leave 聊天室
  static Future<void> leaveRoom(String roomId) async {
    await _repository.leaveRoom(roomId);
  }

  /// get 聊天室信息
  static Future<Map<String, dynamic>> getChatRoomInfo(String roomId) async {
    return await _repository.getChatRoomInfo(roomId);
  }

  /// get 聊天室 member
  static Future<List<Map<String, dynamic>>> getChatRoomMembers(
    String roomId,
  ) async {
    return await _repository.getChatRoomMembers(roomId);
  }
}
