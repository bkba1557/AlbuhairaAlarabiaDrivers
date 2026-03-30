// lib/presentation/screens/chat/chat_list_screen.dart
import 'package:delivery_app/data/models/chat_model.dart';
import 'package:delivery_app/domain/providers/chat_provider.dart';
import 'package:delivery_app/presentation/widgets/common/empty_state.dart';
import 'package:delivery_app/presentation/widgets/common/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    await chatProvider.loadUserChats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المحادثات'),
      ),
      body: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          if (chatProvider.isLoading) {
            return  LoadingIndicator();
          }

          if (chatProvider.chats.isEmpty) {
            return EmptyState(
              message: 'لا توجد محادثات',
              icon: Icons.chat,
            );
          }

          return RefreshIndicator(
            onRefresh: _loadChats,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: chatProvider.chats.length,
              itemBuilder: (context, index) {
                final chat = chatProvider.chats[index];
                return _buildChatItem(chat);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildChatItem(ChatModel chat) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(chat.customerId.profile),
          radius: 25,
        ),
        title: Text(
          chat.customerId.name,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chat.lastMessage != null)
              Text(
                _getMessagePreview(chat.lastMessage!),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
            const SizedBox(height: 4),
            Text(
              'طلب #${chat.orderId}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _formatTime(chat.updatedAt),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            if (chat.unreadCount.customer > 0)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  chat.unreadCount.customer > 9
                      ? '9+'
                      : chat.unreadCount.customer.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        onTap: () {
          Navigator.pushNamed(
            context,
            '/chat',
            arguments: {
              'chatId': chat.id,
              'orderId': chat.orderId,
            },
          );
        },
      ),
    );
  }

  String _getMessagePreview(dynamic lastMessage) {
    if (lastMessage is Map) {
      final type = lastMessage['type'] ?? 'text';
      final content = lastMessage['content'] ?? {};
      
      switch (type) {
        case 'text':
          return content['text'] ?? '';
        case 'image':
          return '📷 صورة';
        case 'voice':
          return '🎤 رسالة صوتية';
        case 'video':
          return '🎥 فيديو';
        case 'file':
          return '📄 ملف';
        case 'call':
          return '📞 مكالمة';
        default:
          return 'رسالة';
      }
    }
    return 'رسالة جديدة';
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} د';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} س';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ي';
    } else {
      return '${date.day}/${date.month}';
    }
  }
}

extension on String {
  String get name => name;
  
  String get profile => profile;
}