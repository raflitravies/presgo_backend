import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _service = ChatService();

  List<ChatRoomModel> _rooms = [];
  List<ChatMessageModel> _messages = [];
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;

  List<ChatRoomModel> get rooms => _rooms;
  List<ChatMessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;

  Future<void> loadRooms() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _rooms = await _service.getMyRooms();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMessages(int roomId) async {
    _isLoading = true;
    _messages = [];
    _errorMessage = null;
    notifyListeners();

    try {
      _messages = await _service.getMessages(roomId);
      _messages.sort((a, b) {
        final dateA = DateTime.tryParse(a.createdAt) ?? DateTime(0);
        final dateB = DateTime.tryParse(b.createdAt) ?? DateTime(0);
        return dateA.compareTo(dateB);
      });

      // Reset unreadCount di local state & kirim event read ke backend
      final roomIndex = _rooms.indexWhere((r) => r.id == roomId);
      if (roomIndex != -1) {
        _rooms[roomIndex].unreadCount = 0;
        _service.markAsRead(roomId);
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendMessage(int roomId, String content, {required int currentUserId, required String currentUserName}) async {
    // PROTEKSI SPAM: Abaikan jika sedang proses mengirim
    if (_isSending || content.trim().isEmpty) return false;

    _isSending = true;
    _errorMessage = null;

    // OPTIMISTIC UPDATE: Tambahkan pesan sementara ke UI sebelum API selesai
    final now = DateTime.now().toIso8601String();
    final tempMessage = ChatMessageModel(
      id: -DateTime.now().millisecondsSinceEpoch, // Id sementara
      roomId: roomId,
      senderId: currentUserId,
      senderName: currentUserName,
      content: content.trim(),
      createdAt: now,
    );

    _messages.add(tempMessage);
    _updateRoomLastMessage(roomId, content.trim(), now);
    notifyListeners();

    try {
      final realMessage = await _service.sendMessage(roomId, content.trim());

      // Ganti pesan sementara dengan pesan resmi dari backend
      final tempIndex = _messages.indexWhere((m) => m.id == tempMessage.id);
      if (tempIndex != -1) {
        _messages[tempIndex] = realMessage;
      }

      _isSending = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Hapus pesan sementara jika gagal kirim
      _messages.removeWhere((m) => m.id == tempMessage.id);
      _errorMessage = e.toString();
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> editMessage(int messageId, String newContent) async {
    try {
      final updated = await _service.editMessage(messageId, newContent);
      final idx = _messages.indexWhere((m) => m.id == messageId);
      if (idx != -1) {
        _messages[idx] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> unsendMessage(int messageId) async {
    try {
      final deleted = await _service.unsendMessage(messageId);
      final idx = _messages.indexWhere((m) => m.id == messageId);
      if (idx != -1) {
        _messages[idx] = deleted;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  void _updateRoomLastMessage(int roomId, String content, String time) {
    final roomIndex = _rooms.indexWhere((r) => r.id == roomId);
    if (roomIndex != -1) {
      final currentRoom = _rooms[roomIndex];
      _rooms[roomIndex] = ChatRoomModel(
        id: currentRoom.id,
        type: currentRoom.type,
        name: currentRoom.name,
        offeringId: currentRoom.offeringId,
        lastMessage: content,
        lastMessageAt: time,
        unreadCount: 0,
        memberCount: currentRoom.memberCount,
      );

      final updatedRoom = _rooms.removeAt(roomIndex);
      _rooms.insert(0, updatedRoom);
    }
  }

  void clearMessages() {
    _messages = [];
    notifyListeners();
  }
}