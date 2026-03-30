// lib/presentation/screens/chat/chat_screen.dart
import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/data/models/chat_model.dart';
import 'package:delivery_app/domain/providers/chat_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key, required chatId, required orderId}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _chatId;
  String? _customerId;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  void _initializeChat() {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    _chatId = args['chatId'];
    _customerId = args['customerId'];
    
    if (_chatId != null) {
      final chatProvider = context.read<ChatProvider>();
      chatProvider.loadMessages(_chatId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المحادثة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone),
            onPressed: () => _makeCall(),
          ),
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () => _makeVideoCall(),
          ),
        ],
      ),
      body: Column(
        children: [
          // قائمة الرسائل
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chatProvider, child) {
                final messages = _chatId != null ? chatProvider.getMessages(_chatId!) : [];
                
                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[messages.length - 1 - index];
                    return _buildMessageBubble(message);
                  },
                );
              },
            ),
          ),
          
          // حقل إرسال الرسالة
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel message) {
    final isMe = message.senderId == 'current_user'; // سيتم استبدالها بالمعرف الحقيقي
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe)
            const CircleAvatar(
              radius: 16,
              backgroundImage: AssetImage('assets/images/user_default.png'),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isMe ? AppColors.primary : Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                message.content.text,
                style: TextStyle(
                  color: isMe ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (isMe)
            const CircleAvatar(
              radius: 16,
              backgroundImage: AssetImage('assets/images/driver_default.png'),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // زر إرفاق ملف
          IconButton(
            icon: const Icon(Icons.attach_file),
            onPressed: () => _attachFile(),
          ),
          
          // حقل النص
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                hintText: 'اكتب رسالة...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          
          // زر إرسال
          IconButton(
            icon: const Icon(Icons.send),
            color: AppColors.primary,
            onPressed: () => _sendMessage(),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    
    if (_chatId != null && _customerId != null) {
      final chatProvider = context.read<ChatProvider>();
      chatProvider.sendMessage(
        _chatId!,
        _customerId!,
        _messageController.text.trim(),
      );
      
      _messageController.clear();
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _attachFile() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('معرض الصور'),
              onTap: () {
                Navigator.pop(context);
                // TODO: اختيار صورة من المعرض
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('الكاميرا'),
              onTap: () {
                Navigator.pop(context);
                // TODO: فتح الكاميرا
              },
            ),
            ListTile(
              leading: const Icon(Icons.audiotrack),
              title: const Text('تسجيل صوتي'),
              onTap: () {
                Navigator.pop(context);
                // TODO: تسجيل صوتي
              },
            ),
          ],
        ),
      ),
    );
  }

  void _makeCall() {
    // TODO: بدء مكالمة صوتية
  }

  void _makeVideoCall() {
    // TODO: بدء مكالمة فيديو
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}