import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/chat_model.dart';

class ChatService {
  final ApiClient _api = ApiClient();

  Future<List<ChatRoomModel>> getMyRooms() async {
    final response = await _api.get('/chat/rooms');
    return (response['data'] as List)
        .map((r) => ChatRoomModel.fromJson(r))
        .toList();
  }

  Future<ChatRoomModel?> getRoomDetail(int roomId) async {
    try {
      final response = await _api.get('/chat/rooms/$roomId');
      if (response['data'] != null) {
        return ChatRoomModel.fromJson(response['data']);
      }
    } catch (e) {
      debugPrint('Error fetch room detail ($roomId): $e');
    }
    return null;
  }

  Future<List<ChatMessageModel>> getMessages(int roomId) async {
    final response = await _api.get('/chat/rooms/$roomId/messages');
    return (response['data'] as List)
        .map((m) => ChatMessageModel.fromJson(m))
        .toList();
  }

  Future<ChatMessageModel> sendMessage(int roomId, String content) async {
    final response = await _api.post(
      '/chat/rooms/$roomId/messages',
      {'content': content},
    );
    return ChatMessageModel.fromJson(response['data']);
  }

  Future<void> markAsRead(int roomId) async {
    try {
      await _api.post('/chat/rooms/$roomId/read', {});
    } catch (e) {
      debugPrint('Error mark as read ($roomId): $e');
    }
  }

  Future<ChatMessageModel> editMessage(int messageId, String newContent) async {
    final response = await _api.put('/chat/messages/$messageId', {
      'content': newContent,
    });
    return ChatMessageModel.fromJson(response['data']);
  }

  Future<ChatMessageModel> unsendMessage(int messageId) async {
    final response = await _api.delete('/chat/messages/$messageId');
    return ChatMessageModel.fromJson(response['data']);
  }
}