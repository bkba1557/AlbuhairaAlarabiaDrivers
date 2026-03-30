// lib/presentation/screens/auth/login_screen.dart

import 'package:delivery_app/core/utils/validators.dart';
import 'package:delivery_app/domain/providers/auth_provider.dart';
import 'package:delivery_app/presentation/widgets/common/custom_button.dart';
import 'package:delivery_app/presentation/widgets/common/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _obscurePassword = true;

  // ✅ دالة تسجيل الدخول المنفصلة
  Future<void> _performLogin() async {
    try {
      if (_formKey.currentState!.validate()) {
        final authProvider = context.read<AuthProvider>();
        
        final success = await authProvider.login(
          _phoneController.text.trim(),
          _passwordController.text.trim(),
        );
        
        if (success && mounted) {
          // ✅ حفظ تذكرني إذا تم اختياره
          if (_rememberMe) {
            _saveLoginData();
          }
          
          // ✅ تنظيف الحقول بعد النجاح
          _phoneController.clear();
          _passwordController.clear();
          
          // ✅ الانتقال التلقائي للشاشة المناسبة
          _navigateAfterLogin(authProvider);
        } else if (mounted) {
          // ✅ عرض رسالة الخطأ من الـ Provider
          if (authProvider.error != null) {
            _showErrorSnackBar(authProvider.error!);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('حدث خطأ غير متوقع: $e');
      }
    }
  }

  // ✅ حفظ بيانات تسجيل الدخول
  void _saveLoginData() {
    // TODO: تنفيذ حفظ بيانات تسجيل الدخول محلياً
    print('تم حفظ بيانات تسجيل الدخول');
  }

  // ✅ التنقل التلقائي بعد تسجيل الدخول الناجح - الإصدار المبسط
  void _navigateAfterLogin(AuthProvider authProvider) {
    print('👤 [Login] نوع المستخدم: ${authProvider.user?.userType}');
    print('📞 [Login] حالة التحقق: ${authProvider.phoneVerified}');
    
    // ✅ التوجيه التلقائي المبسط بدون التحقق من الملف الشخصي
    if (authProvider.user?.userType == 'driver') {
      if (!authProvider.phoneVerified) {
        print('📞 [Login] توجيه السائق للتحقق من الهاتف');
        Navigator.pushReplacementNamed(context, '/verify-phone');
      } else {
        print('🏠 [Login] توجيه السائق للرئيسية');
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      print('🏠 [Login] توجيه العميل للرئيسية');
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  // ✅ عرض رسالة الخطأ
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ✅ دالة نسيان كلمة المرور
  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'نسيت كلمة المرور؟',
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'سيتم إرسال رمز تحقق إلى رقم جوالك لإعادة تعيين كلمة المرور.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.spaceAround,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToForgotPassword();
            },
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
  }

  // ✅ الانتقال لشاشة نسيان كلمة المرور
  void _navigateToForgotPassword() {
    Navigator.pushNamed(context, '/forgot-password');
  }

  // ✅ تبديل إظهار/إخفاء كلمة المرور
  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ زر الرجوع
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(height: 20),
                
                // ✅ العنوان والوصف
                _buildHeader(),
                const SizedBox(height: 40),

                // ✅ حقول الإدخال
                _buildLoginForm(),

                // ✅ خيارات إضافية
                _buildAdditionalOptions(),

                // ✅ زر تسجيل الدخول
                _buildLoginButton(),

                // ✅ رابط التسجيل
                _buildRegisterLink(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ بناء رأس الصفحة
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تسجيل الدخول',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'أدخل بياناتك للدخول إلى حسابك',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  // ✅ بناء نموذج تسجيل الدخول
  Widget _buildLoginForm() {
    return Column(
      children: [
        // ✅ حقل رقم الجوال
        CustomTextField(
          controller: _phoneController,
          labelText: 'رقم الجوال',
          hintText: '05XXXXXXXX',
          prefixIcon: const Icon(Icons.phone),
          keyboardType: TextInputType.phone,
          validator: Validators.validatePhone,
        ),
        const SizedBox(height: 16),

        // ✅ حقل كلمة المرور
        CustomTextField(
          controller: _passwordController,
          labelText: 'كلمة المرور',
          hintText: 'أدخل كلمة المرور',
          prefixIcon: const Icon(Icons.lock),
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility : Icons.visibility_off,
            ),
            onPressed: _togglePasswordVisibility,
          ),
          validator: Validators.validatePassword,
        ),
      ],
    );
  }

  // ✅ بناء الخيارات الإضافية
  Widget _buildAdditionalOptions() {
    return Column(
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            // ✅ خيار تذكرني
            Expanded(
              child: Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (value) {
                      setState(() {
                        _rememberMe = value ?? false;
                      });
                    },
                  ),
                  const Text(
                    'تذكرني',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),

            // ✅ رابط نسيان كلمة المرور
            TextButton(
              onPressed: _showForgotPasswordDialog,
              child: const Text(
                'نسيت كلمة المرور؟',
                style: TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ✅ بناء زر تسجيل الدخول
  Widget _buildLoginButton() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // ✅ التحقق من صحة البيانات
        final bool canSubmit = _phoneController.text.isNotEmpty && 
                             _passwordController.text.isNotEmpty &&
                             _phoneController.text.length >= 10 &&
                             _passwordController.text.length >= 6;
        
        return Column(
          children: [
            // ✅ زر تسجيل الدخول
            CustomButton(
              text: 'تسجيل الدخول',
              onPressed: authProvider.isLoading || !canSubmit ? null : _performLogin,
              isLoading: authProvider.isLoading,
            ),

            // ✅ رسالة الخطأ
            if (authProvider.error != null && authProvider.error!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        authProvider.error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      onPressed: () => authProvider.clearError(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // ✅ بناء رابط التسجيل
  Widget _buildRegisterLink() {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'ليس لديك حساب؟',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, '/register');
            },
            child: const Text(
              'سجل الآن',
              style: TextStyle(
                color: Colors.blue,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}