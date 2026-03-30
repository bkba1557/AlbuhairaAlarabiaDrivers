// // lib/presentation/screens/auth/register_screen.dart
// import 'package:delivery_app/core/utils/validators.dart';
// import 'package:delivery_app/domain/providers/auth_provider.dart';
// import 'package:delivery_app/presentation/widgets/common/custom_button.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({Key? key}) : super(key: key);

//   @override
//   State<RegisterScreen> createState() => _RegisterScreenState();
// }

// class _RegisterScreenState extends State<RegisterScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _phoneController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   String _selectedUserType = 'driver';

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('إنشاء حساب جديد'),
//         leading: IconButton(
//           onPressed: () => Navigator.pop(context),
//           icon: const Icon(Icons.arrow_back),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(24),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               // نوع المستخدم
//               DropdownButtonFormField<String>(
//                 value: _selectedUserType,
//                 decoration: const InputDecoration(
//                   labelText: 'نوع الحساب',
//                   border: OutlineInputBorder(),
//                 ),
//                 items: const [
//                   DropdownMenuItem(
//                     value: 'driver',
//                     child: Text('سائق'),
//                   ),
//                   DropdownMenuItem(
//                     value: 'customer',
//                     child: Text('عميل'),
//                   ),
//                 ],
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedUserType = value!;
//                   });
//                 },
//               ),
//               const SizedBox(height: 16),

//               // الاسم
//               TextFormField(
//                 controller: _nameController,
//                 decoration: const InputDecoration(
//                   labelText: 'الاسم الكامل',
//                   prefixIcon: Icon(Icons.person),
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: Validators.validateName,
//               ),
//               const SizedBox(height: 16),

//               // رقم الجوال
//               TextFormField(
//                 controller: _phoneController,
//                 decoration: const InputDecoration(
//                   labelText: 'رقم الجوال',
//                   prefixIcon: Icon(Icons.phone),
//                   border: OutlineInputBorder(),
//                 ),
//                 keyboardType: TextInputType.phone,
//                 validator: Validators.validatePhone,
//               ),
//               const SizedBox(height: 16),

//               // البريد الإلكتروني
//               TextFormField(
//                 controller: _emailController,
//                 decoration: const InputDecoration(
//                   labelText: 'البريد الإلكتروني (اختياري)',
//                   prefixIcon: Icon(Icons.email),
//                   border: OutlineInputBorder(),
//                 ),
//                 keyboardType: TextInputType.emailAddress,
//                 validator: Validators.validateEmail,
//               ),
//               const SizedBox(height: 16),

//               // كلمة المرور
//               TextFormField(
//                 controller: _passwordController,
//                 decoration: const InputDecoration(
//                   labelText: 'كلمة المرور',
//                   prefixIcon: Icon(Icons.lock),
//                   border: OutlineInputBorder(),
//                 ),
//                 obscureText: true,
//                 validator: Validators.validatePassword,
//               ),
//               const SizedBox(height: 16),

//               // تأكيد كلمة المرور
//               TextFormField(
//                 controller: _confirmPasswordController,
//                 decoration: const InputDecoration(
//                   labelText: 'تأكيد كلمة المرور',
//                   prefixIcon: Icon(Icons.lock_outline),
//                   border: OutlineInputBorder(),
//                 ),
//                 obscureText: true,
//                 validator: (value) {
//                   if (value != _passwordController.text) {
//                     return 'كلمة المرور غير متطابقة';
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 24),

//               // زر التسجيل
//               Consumer<AuthProvider>(
//                 builder: (context, authProvider, child) {
//                   return CustomButton(
//                     text: 'إنشاء حساب',
//                     onPressed: authProvider.isLoading
//                         ? null
//                         : () async {
//                             if (_formKey.currentState!.validate()) {
//                               final userData = {
//                                 'phone': _phoneController.text,
//                                 'password': _passwordController.text,
//                                 'userType': _selectedUserType,
//                                 'name': _nameController.text,
//                                 'email': _emailController.text.isEmpty ? null : _emailController.text,
//                               };

//                               final success = await authProvider.register(userData);
                              
//                               if (success && context.mounted) {
//                                 if (_selectedUserType == 'driver') {
//                                   Navigator.pushReplacementNamed(context, '/home');
//                                 } else {
//                                   Navigator.pushReplacementNamed(context, '/home');
//                                 }
//                               }
//                             }
//                           },
//                     isLoading: authProvider.isLoading,
//                   );
//                 },
//               ),

//               // رسالة الخطأ
//               Consumer<AuthProvider>(
//                 builder: (context, authProvider, child) {
//                   if (authProvider.error != null) {
//                     return Padding(
//                       padding: const EdgeInsets.only(top: 16),
//                       child: Text(
//                         authProvider.error!,
//                         style: const TextStyle(color: Colors.red),
//                         textAlign: TextAlign.center,
//                       ),
//                     );
//                   }
//                   return const SizedBox();
//                 },
//               ),

//               const SizedBox(height: 16),

//               // رابط تسجيل الدخول
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Text('لديك حساب بالفعل؟'),
//                   TextButton(
//                     onPressed: () {
//                       Navigator.pushReplacementNamed(context, '/login');
//                     },
//                     child: const Text('سجل الدخول'),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _phoneController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     _nameController.dispose();
//     _emailController.dispose();
//     super.dispose();
//   }
// }

// lib/presentation/screens/auth/register_screen.dart
import 'package:delivery_app/core/utils/validators.dart';
import 'package:delivery_app/domain/providers/auth_provider.dart';
import 'package:delivery_app/presentation/widgets/common/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String _selectedUserType = 'driver';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء حساب جديد'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // نوع المستخدم
              DropdownButtonFormField<String>(
                value: _selectedUserType,
                decoration: const InputDecoration(
                  labelText: 'نوع الحساب',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'driver',
                    child: Text('سائق'),
                  ),
                  DropdownMenuItem(
                    value: 'customer',
                    child: Text('عميل'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedUserType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // الاسم
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: Validators.validateName,
              ),
              const SizedBox(height: 16),

              // رقم الجوال
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'رقم الجوال',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: Validators.validatePhone,
              ),
              const SizedBox(height: 16),

              // البريد الإلكتروني
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني (اختياري)',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: Validators.validateEmail,
              ),
              const SizedBox(height: 16),

              // كلمة المرور
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: Validators.validatePassword,
              ),
              const SizedBox(height: 16),

              // تأكيد كلمة المرور
              TextFormField(
                controller: _confirmPasswordController,
                decoration: const InputDecoration(
                  labelText: 'تأكيد كلمة المرور',
                  prefixIcon: Icon(Icons.lock_outline),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (value) {
                  if (value != _passwordController.text) {
                    return 'كلمة المرور غير متطابقة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // ✅ ملاحظة للسائقين
              if (_selectedUserType == 'driver')
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'سيتم توجيهك لإكمال الملف الشخصي بعد التسجيل',
                          style: TextStyle(
                            color: Colors.blue[800],
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // زر التسجيل
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  return CustomButton(
                    text: 'إنشاء حساب',
                    onPressed: authProvider.isLoading
                        ? null
                        : () async {
                            if (_formKey.currentState!.validate()) {
                              final userData = {
                                'phone': _phoneController.text,
                                'password': _passwordController.text,
                                'userType': _selectedUserType,
                                'name': _nameController.text,
                                'email': _emailController.text.isEmpty ? null : _emailController.text,
                              };

                              final success = await authProvider.register(userData);
                              
                              if (success && context.mounted) {
                                // ✅ التعديل الجديد - التوجيه بناءً على نوع المستخدم واكتمال الملف
                                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                                
                                // if (authProvider.shouldCompleteProfile) {
                                //   // ✅ إذا كان سائق ويحتاج إكمال الملف
                                //   Navigator.pushReplacementNamed(context, '/complete-profile');
                                // } else {
                                //   // ✅ إذا كان عميل أو سائق ملفه مكتمل
                                //   Navigator.pushReplacementNamed(context, '/home');
                                // }
                              }
                            }
                          },
                    isLoading: authProvider.isLoading,
                  );
                },
              ),

              // رسالة الخطأ
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  if (authProvider.error != null) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        authProvider.error!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),

              const SizedBox(height: 16),

              // رابط تسجيل الدخول
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('لديك حساب بالفعل؟'),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: const Text('سجل الدخول'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}