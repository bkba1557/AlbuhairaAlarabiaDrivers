// lib/presentation/screens/auth/verify_phone_screen.dart
import 'package:delivery_app/domain/providers/auth_provider.dart';
import 'package:delivery_app/presentation/widgets/common/custom_button.dart';
import 'package:delivery_app/presentation/widgets/common/custom_textfield.dart';
import 'package:delivery_app/presentation/widgets/common/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class VerifyPhoneScreen extends StatefulWidget {
  const VerifyPhoneScreen({Key? key}) : super(key: key);

  @override
  State<VerifyPhoneScreen> createState() => _VerifyPhoneScreenState();
}

class _VerifyPhoneScreenState extends State<VerifyPhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _verificationCodeController = TextEditingController();
  final _phoneController = TextEditingController();
  
  bool _isLoading = false;
  int _countdown = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    _loadPhoneNumber();
  }

  void _loadPhoneNumber() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _phoneController.text = authProvider.user?.phone ?? '';
  }

  void _startCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
        _startCountdown();
      } else {
        setState(() {
          _canResend = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // الرمز
              Icon(
                Icons.verified_user,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),

              // العنوان
              const Text(
                'تحقق من رقم الهاتف',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // الوصف
              const Text(
                'أدخل رمز التحقق المكون من 6 أرقام الذي تم إرساله إلى',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),

              // رقم الهاتف
              Text(
                _phoneController.text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 32),

              // حقل رمز التحقق
              CustomTextField(
                controller: _verificationCodeController,
                labelText: 'رمز التحقق',
                hintText: 'أدخل الرمز المكون من 6 أرقام',
                keyboardType: TextInputType.number,
                // prefixIcon: Icons.confirmation_number,
                maxLength: 6,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال رمز التحقق';
                  }
                  if (value.length != 6) {
                    return 'يجب أن يتكون الرمز من 6 أرقام';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // العد التنازلي
              if (!_canResend) ...[
                Text(
                  'يمكنك إعادة الإرسال بعد $_countdown ثانية',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
              ],

              // زر إعادة الإرسال
              if (_canResend)
                TextButton(
                  onPressed: _resendCode,
                  child: const Text('إعادة إرسال الرمز'),
                ),

              const SizedBox(height: 24),

              // زر التحقق
              _isLoading
                  ? const LoadingIndicator()
                  : CustomButton(
                      text: 'تحقق',
                      onPressed: _verifyCode,
                    ),

              const SizedBox(height: 16),

              // رابط العودة
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('العودة لتسجيل الدخول'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _verifyCode() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.verifyPhone(
        _phoneController.text,
        _verificationCodeController.text,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم التحقق بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        
        // الانتقال للشاشة التالية
        Navigator.pushReplacementNamed(context, '/complete-profile');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.error ?? 'فشل في التحقق'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _resendCode() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    try {
      await authProvider.resendVerification(_phoneController.text);
      
      setState(() {
        _countdown = 60;
        _canResend = false;
      });
      
      _startCountdown();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إعادة إرسال الرمز'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل في إعادة الإرسال: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _verificationCodeController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}