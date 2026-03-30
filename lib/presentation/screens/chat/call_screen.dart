// lib/presentation/screens/chat/call_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/providers/chat_provider.dart';
import '../../widgets/common/custom_button.dart';

class CallScreen extends StatefulWidget {
  final String callId;
  final String chatId;
  final bool isIncoming;

  const CallScreen({
    Key? key,
    required this.callId,
    required this.chatId,
    this.isIncoming = false,
  }) : super(key: key);

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  Duration _callDuration = Duration.zero;
  CallStatus _callStatus = CallStatus.connecting;

  @override
  void initState() {
    super.initState();
    _startCallTimer();
    _initializeCall();
  }

  void _startCallTimer() {
    // مؤقت مدة المكالمة
  }

  void _initializeCall() {
    if (widget.isIncoming) {
      _callStatus = CallStatus.incoming;
    } else {
      _callStatus = CallStatus.connecting;
      // بدء المكالمة الصادرة
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // معلومات المكالمة
            _buildCallInfo(),
            const Spacer(),
            
            // صورة المتصل
            _buildCallerImage(),
            const Spacer(),
            
            // أدوات التحكم
            _buildCallControls(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildCallInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            _getCallStatusText(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _formatDuration(_callDuration),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'محمد أحمد', // سيتم استبداله بالبيانات الفعلية
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallerImage() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        image: const DecorationImage(
          image: NetworkImage('https://via.placeholder.com/200'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildCallControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // كتم الصوت
        _buildCallControlButton(
          icon: _isMuted ? Icons.mic_off : Icons.mic,
          label: _isMuted ? 'إلغاء الكتم' : 'كتم',
          color: _isMuted ? Colors.red : Colors.white,
          onPressed: _toggleMute,
        ),

        // إنهاء المكالمة
        _buildCallControlButton(
          icon: Icons.call_end,
          label: 'إنهاء',
          color: Colors.red,
          onPressed: _endCall,
          isLarge: true,
        ),

        // مكبر الصوت
        _buildCallControlButton(
          icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_off,
          label: _isSpeakerOn ? 'مكبر صوت' : 'سماعة',
          color: _isSpeakerOn ? Colors.green : Colors.white,
          onPressed: _toggleSpeaker,
        ),
      ],
    );
  }

  Widget _buildCallControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isLarge = false,
  }) {
    return Column(
      children: [
        Container(
          width: isLarge ? 70 : 60,
          height: isLarge ? 70 : 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(icon, color: color, size: isLarge ? 30 : 24),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }

  String _getCallStatusText() {
    switch (_callStatus) {
      case CallStatus.connecting:
        return 'جاري الاتصال...';
      case CallStatus.ringing:
        return 'جاري الرنين...';
      case CallStatus.inProgress:
        return 'قيد المكالمة';
      case CallStatus.incoming:
        return 'مكالمة واردة';
      case CallStatus.ended:
        return 'تم إنهاء المكالمة';
      default:
        return 'مكالمة';
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    
    if (duration.inHours > 0) {
      return '$hours:$minutes:$seconds';
    } else {
      return '$minutes:$seconds';
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    // تنفيذ كتم/إلغاء كتم الصوت
  }

  void _toggleSpeaker() {
    setState(() {
      _isSpeakerOn = !_isSpeakerOn;
    });
    // تنفيذ تبديل مكبر الصوت
  }

  void _endCall() {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.endCall(widget.callId, _callDuration);
    Navigator.pop(context);
  }

  void _answerCall() {
    setState(() {
      _callStatus = CallStatus.inProgress;
    });
    // قبول المكالمة الواردة
  }

  void _rejectCall() {
    Navigator.pop(context);
  }
}

enum CallStatus {
  connecting,
  ringing,
  inProgress,
  incoming,
  ended,
}