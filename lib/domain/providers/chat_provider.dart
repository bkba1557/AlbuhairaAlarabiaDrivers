// lib/domain/providers/chat_provider.dart
import 'package:delivery_app/data/models/chat_model.dart';
import 'package:delivery_app/data/repositories/chat_repository.dart';
import 'package:flutter/material.dart';

class ChatProvider with ChangeNotifier {
  final List<ChatModel> _chats = [];
  final Map<String, List<MessageModel>> _messages = {};
  bool _isLoading = false;
  String? _error;

  List<ChatModel> get chats => _chats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final ChatRepository _chatRepository = ChatRepository();

  Future<void> loadChats() async {
    _isLoading = true;
    notifyListeners();

    try {
      final chats = await _chatRepository.getChats();
      _chats.clear();
      _chats.addAll(chats);
      _error = null;
    } catch (e) {
      _error = 'فشل في تحميل المحادثات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMessages(String chatId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final messages = await _chatRepository.getMessages(chatId);
      _messages[chatId] = messages;
      _error = null;
    } catch (e) {
      _error = 'فشل في تحميل الرسائل: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendMessage(
    String chatId,
    String receiverId,
    String content,
  ) async {
    try {
      await _chatRepository.sendMessage(chatId, receiverId, content, 'text');
      
      // إضافة الرسالة محلياً
      final newMessage = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        chatId: chatId,
        senderId: 'current_user', // سيتم استبدالها بالمعرف الحقيقي
        receiverId: receiverId,
        orderId: '',
        type: 'text',
        content: MessageContent(
          text: content,
          mediaUrl: '',
          duration: 0,
          fileSize: 0,
          fileName: '',
        ),
        status: 'sent',
        timestamp: DateTime.now(),
      );

      if (_messages[chatId] != null) {
        _messages[chatId]!.add(newMessage);
      } else {
        _messages[chatId] = [newMessage];
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = 'فشل في إرسال الرسالة: $e';
      notifyListeners();
      return false;
    }
  }

  List<MessageModel> getMessages(String chatId) {
    return _messages[chatId] ?? [];
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> loadUserChats() async {}

  void endCall(String callId, Duration callDuration) {}
}