// lib/presentation/screens/auth/complete_profile_screen.dart

// ignore_for_file: use_build_context_synchronously

import 'package:antdesign_icons/antdesign_icons.dart';
import 'package:delivery_app/domain/providers/auth_provider.dart';
import 'package:delivery_app/presentation/widgets/common/custom_textfield.dart';
import 'package:delivery_app/presentation/widgets/common/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:ionicons/ionicons.dart';
import 'package:provider/provider.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({Key? key}) : super(key: key);

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _contactPositionController = TextEditingController();
  final _vehicleTypeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehicleYearController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _vehicleColorController = TextEditingController();
  
  bool _isLoading = false;
  int _currentStep = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إكمال الملف الشخصي'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: _nextStep,
          onStepCancel: _previousStep,
          onStepTapped: (step) => setState(() => _currentStep = step),
          controlsBuilder: _buildControls,
          steps: [
            _buildPersonalInfoStep(),
            _buildCompanyInfoStep(),
            _buildVehicleInfoStep(),
          ],
        ),
      ),
    );
  }

  Step _buildPersonalInfoStep() {
    return Step(
      title: const Text('المعلومات الشخصية'),
      content: Form(
        key: _formKey,
        child: Column(
          children: [
            CustomTextField(
              controller: _contactPersonController,
              labelText: 'اسم المسؤول *',
              hintText: 'أدخل اسم المسؤول الكامل',
              prefixIcon: Icon(MaterialIcons.person),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى إدخال اسم المسؤول';
                }
                if (value.length < 3) {
                  return 'الاسم يجب أن يكون至少 3 أحرف';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _contactPhoneController,
              labelText: 'هاتف الاتصال *',
              hintText: '05xxxxxxxx',
              keyboardType: TextInputType.phone,
              prefixIcon: Icon(MaterialIcons.phone),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى إدخال هاتف الاتصال';
                }
                if (!RegExp(r'^05\d{8}$').hasMatch(value)) {
                  return 'رقم الهاتف غير صالح (يجب أن يبدأ بـ 05 ويحتوي 10 أرقام)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _contactPositionController,
              labelText: 'المسمى الوظيفي',
              hintText: 'مدير، مندوب، إلخ',
              prefixIcon: Icon(MaterialIcons.work),
            ),
          ],
        ),
      ),
    );
  }

  Step _buildCompanyInfoStep() {
    return Step(
      title: const Text('معلومات الشركة'),
      content: Column(
        children: [
          CustomTextField(
            controller: _companyNameController,
            labelText: 'اسم الشركة',
            hintText: 'أدخل اسم الشركة',
            prefixIcon: Icon(MaterialIcons.business),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _emailController,
            labelText: 'البريد الإلكتروني',
            hintText: 'example@company.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icon(MaterialIcons.email),
            validator: (value) {
              if (value != null && value.isNotEmpty) {
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                  return 'البريد الإلكتروني غير صالح';
                }
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Step _buildVehicleInfoStep() {
    return Step(
      title: const Text('معلومات المركبة'),
      content: Column(
        children: [
          CustomTextField(
            controller: _vehicleTypeController,
            labelText: 'نوع المركبة *',
            hintText: 'سيارة، شاحنة، إلخ',
            prefixIcon: Icon(AntDesign.car),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى إدخال نوع المركبة';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _vehicleModelController,
            labelText: 'موديل المركبة *',
            hintText: 'كامري، كورولا، إلخ',
            prefixIcon: Icon(MaterialIcons.model_training),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى إدخال موديل المركبة';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: CustomTextField(
                  controller: _vehicleYearController,
                  labelText: 'سنة الصنع',
                  hintText: '2023',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icon(AntDesign.file_markdown),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: CustomTextField(
                  controller: _licensePlateController,
                  labelText: 'رقم اللوحة *',
                  hintText: 'ج 12345',
                  prefixIcon: Icon(AntDesign.file1),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال رقم اللوحة';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _vehicleColorController,
            labelText: 'لون المركبة',
            hintText: 'أبيض، أسود، إلخ',
            prefixIcon: Icon(AntDesign.car),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BuildContext context, ControlsDetails details) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: details.onStepCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.green,
                  side: const BorderSide(color: Colors.green),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('السابق'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            child: _isLoading
                ? const LoadingIndicator()
                : ElevatedButton(
                    onPressed: details.onStepContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(_currentStep == 2 ? 'إنهاء' : 'التالي'),
                  ),
          ),
        ],
      ),
    );
  }

  void _nextStep() {
    // التحقق من صحة البيانات في كل خطوة
    if (_currentStep == 0) {
      if (!_formKey.currentState!.validate()) {
        return;
      }
    }
    
    if (_currentStep == 2) {
      // التحقق من صحة بيانات المركبة في الخطوة الأخيرة
      if (_vehicleTypeController.text.isEmpty || 
          _vehicleModelController.text.isEmpty || 
          _licensePlateController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يرجى ملء جميع الحقول الإلزامية في معلومات المركبة'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    } else {
      _completeProfile();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  Future<void> _completeProfile() async {
    if (!_validateAllSteps()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      final profileData = {
        'companyName': _companyNameController.text,
        'email': _emailController.text,
        'contactPerson': _contactPersonController.text,
        'contactPhone': _contactPhoneController.text,
        'contactPosition': _contactPositionController.text,
        'vehicleInfo': {
          'type': _vehicleTypeController.text,
          'model': _vehicleModelController.text,
          'year': _vehicleYearController.text.isNotEmpty ? int.tryParse(_vehicleYearController.text) : null,
          'licensePlate': _licensePlateController.text,
          'color': _vehicleColorController.text,
        },
      };

      // final success = await authProvider.completeProfile(profileData);
      
      // if (success) {
      //   _showSuccessDialog();
      // } else {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     SnackBar(
      //       content: Text(authProvider.error ?? 'فشل في إكمال الملف الشخصي'),
      //       backgroundColor: Colors.red,
      //     ),
      //   );
      // }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ غير متوقع: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  bool _validateAllSteps() {
    // التحقق من الخطوة 1 (المعلومات الشخصية)
    if (_contactPersonController.text.isEmpty || _contactPhoneController.text.isEmpty) {
      setState(() => _currentStep = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إكمال المعلومات الشخصية أولاً'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // التحقق من الخطوة 3 (معلومات المركبة)
    if (_vehicleTypeController.text.isEmpty || 
        _vehicleModelController.text.isEmpty || 
        _licensePlateController.text.isEmpty) {
      setState(() => _currentStep = 2);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إكمال معلومات المركبة أولاً'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    return true;
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('تم بنجاح'),
        content: const Text('تم إكمال الملف الشخصي بنجاح. يمكنك الآن استخدام التطبيق بشكل كامل.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/home');
            },
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _emailController.dispose();
    _contactPersonController.dispose();
    _contactPhoneController.dispose();
    _contactPositionController.dispose();
    _vehicleTypeController.dispose();
    _vehicleModelController.dispose();
    _vehicleYearController.dispose();
    _licensePlateController.dispose();
    _vehicleColorController.dispose();
    super.dispose();
  }
}