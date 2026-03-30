// lib/data/repositories/chat_repository.dart

import 'package:delivery_app/core/services/api_service.dart';
import 'package:delivery_app/data/models/chat_model.dart';

class ChatRepository {
  final ApiService _apiService = ApiService();

  // ✅ الحصول على جميع المحادثات
  Future<List<ChatModel>> getChats() async {
    try {
      final response = await _apiService.get('/chat');
      
      if (response['success'] == true) {
        final chats = response['chats'] as List? ?? response['data'] as List? ?? [];
        return chats.map((chat) => ChatModel.fromJson(chat)).toList();
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل المحادثات');
    } catch (e) {
      throw Exception('فشل في تحميل المحادثات: $e');
    }
  }

  // ✅ الحصول على رسائل محادثة محددة
  Future<List<MessageModel>> getMessages(String chatId, {int page = 1, int limit = 50}) async {
    try {
      final response = await _apiService.get('/chat/$chatId/messages?page=$page&limit=$limit');
      
      if (response['success'] == true) {
        final messages = response['messages'] as List? ?? response['data'] as List? ?? [];
        return messages.map((message) => MessageModel.fromJson(message)).toList();
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل الرسائل');
    } catch (e) {
      throw Exception('فشل في تحميل الرسائل: $e');
    }
  }

  // ✅ إرسال رسالة نصية
  Future<MessageModel> sendMessage(
    String chatId, 
    String receiverId, 
    String content, 
    String type,
  ) async {
    try {
      final response = await _apiService.post('/chat/$chatId/messages', body: {
        'receiverId': receiverId,
        'content': {'text': content},
        'type': type,
      });

      if (response['success'] == true) {
        final messageData = response['message'] ?? response['data'];
        return MessageModel.fromJson(messageData);
      }
      
      throw Exception(response['error'] ?? 'فشل في إرسال الرسالة');
    } catch (e) {
      throw Exception('فشل في إرسال الرسالة: $e');
    }
  }

  // ✅ إرسال رسالة وسائط (صورة، فيديو، ملف)
  Future<MessageModel> sendMediaMessage(
    String chatId,
    String receiverId,
    String mediaUrl,
    String type, {
    String? fileName,
    int? fileSize,
    int? duration,
  }) async {
    try {
      final response = await _apiService.post('/chat/$chatId/messages', body: {
        'receiverId': receiverId,
        'type': type,
        'content': {
          'mediaUrl': mediaUrl,
          'fileName': fileName,
          'fileSize': fileSize,
          'duration': duration,
        },
      });

      if (response['success'] == true) {
        final messageData = response['message'] ?? response['data'];
        return MessageModel.fromJson(messageData);
      }
      
      throw Exception(response['error'] ?? 'فشل في إرسال الوسائط');
    } catch (e) {
      throw Exception('فشل في إرسال الوسائط: $e');
    }
  }

  // ✅ بدء مكالمة
  Future<Map<String, dynamic>> startCall(String chatId, String callType) async {
    try {
      final response = await _apiService.post('/chat/$chatId/call', body: {
        'callType': callType,
      });

      if (response['success'] == true) {
        return response;
      }
      
      throw Exception(response['error'] ?? 'فشل في بدء المكالمة');
    } catch (e) {
      throw Exception('فشل في بدء المكالمة: $e');
    }
  }

  // ✅ إنشاء محادثة جديدة
  Future<ChatModel> createChat(String orderId, String orderType) async {
    try {
      final response = await _apiService.post('/chat/$orderType/$orderId', body: {});

      if (response['success'] == true) {
        final chatData = response['chat'] ?? response['data'];
        return ChatModel.fromJson(chatData);
      }
      
      throw Exception(response['error'] ?? 'فشل في إنشاء المحادثة');
    } catch (e) {
      throw Exception('فشل في إنشاء المحادثة: $e');
    }
  }

  // ✅ الحصول على تفاصيل محادثة محددة
  Future<ChatModel> getChatDetails(String chatId) async {
    try {
      final response = await _apiService.get('/chat/$chatId');

      if (response['success'] == true) {
        final chatData = response['chat'] ?? response['data'];
        return ChatModel.fromJson(chatData);
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل تفاصيل المحادثة');
    } catch (e) {
      throw Exception('فشل في تحميل تفاصيل المحادثة: $e');
    }
  }

  // ✅ تحديث حالة الرسائل كمقروءة
  Future<void> markMessagesAsRead(String chatId, List<String> messageIds) async {
    try {
      final response = await _apiService.patch('/chat/$chatId/messages/read', body: {
        'messageIds': messageIds,
      });

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في تحديث حالة الرسائل');
      }
    } catch (e) {
      throw Exception('فشل في تحديث حالة الرسائل: $e');
    }
  }

  // ✅ حذف محادثة
  Future<void> deleteChat(String chatId) async {
    try {
      final response = await _apiService.delete('/chat/$chatId');

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في حذف المحادثة');
      }
    } catch (e) {
      throw Exception('فشل في حذف المحادثة: $e');
    }
  }

  // ✅ حذف رسالة
  Future<void> deleteMessage(String chatId, String messageId) async {
    try {
      final response = await _apiService.delete('/chat/$chatId/messages/$messageId');

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في حذف الرسالة');
      }
    } catch (e) {
      throw Exception('فشل في حذف الرسالة: $e');
    }
  }

  // ✅ إنهاء المكالمة
  Future<void> endCall(String chatId, String callId, int duration) async {
    try {
      final response = await _apiService.post('/chat/$chatId/call/$callId/end', body: {
        'duration': duration,
      });

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في إنهاء المكالمة');
      }
    } catch (e) {
      throw Exception('فشل في إنهاء المكالمة: $e');
    }
  }

  // ✅ الحصول على معلومات المكالمة
  Future<Map<String, dynamic>> getCallInfo(String callId) async {
    try {
      final response = await _apiService.get('/webrtc/call/$callId');

      if (response['success'] == true) {
        return response['call'] ?? response['data'] ?? response;
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل معلومات المكالمة');
    } catch (e) {
      throw Exception('فشل في تحميل معلومات المكالمة: $e');
    }
  }

  // ✅ إرسال إشارة WebRTC
  Future<void> sendWebRTCSignal(Map<String, dynamic> signalData) async {
    try {
      final response = await _apiService.post('/webrtc/signal', body: signalData);

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'فشل في إرسال إشارة WebRTC');
      }
    } catch (e) {
      throw Exception('فشل في إرسال إشارة WebRTC: $e');
    }
  }

  // ✅ الحصول على عدد الرسائل غير المقروءة
  Future<int> getUnreadCount() async {
    try {
      final response = await _apiService.get('/chat/unread-count');

      if (response['success'] == true) {
        return response['unreadCount'] ?? response['data']?['unreadCount'] ?? 0;
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل عدد الرسائل غير المقروءة');
    } catch (e) {
      throw Exception('فشل في تحميل عدد الرسائل غير المقروءة: $e');
    }
  }

  // ✅ البحث في المحادثات
  Future<List<ChatModel>> searchChats(String query) async {
    try {
      final response = await _apiService.get('/chat/search?q=$query');

      if (response['success'] == true) {
        final chats = response['chats'] as List? ?? response['data'] as List? ?? [];
        return chats.map((chat) => ChatModel.fromJson(chat)).toList();
      }
      
      throw Exception(response['error'] ?? 'فشل في البحث في المحادثات');
    } catch (e) {
      throw Exception('فشل في البحث في المحادثات: $e');
    }
  }

  // ✅ الحصول على المحادثات النشطة فقط
  Future<List<ChatModel>> getActiveChats() async {
    try {
      final response = await _apiService.get('/chat?active=true');

      if (response['success'] == true) {
        final chats = response['chats'] as List? ?? response['data'] as List? ?? [];
        return chats.map((chat) => ChatModel.fromJson(chat)).toList();
      }
      
      throw Exception(response['error'] ?? 'فشل في تحميل المحادثات النشطة');
    } catch (e) {
      throw Exception('فشل في تحميل المحادثات النشطة: $e');
    }
  }
}