// lib/presentation/widgets/common/custom_textfield.dart

import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/core/utils/validators.dart';
import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String labelText;
  final String? hintText;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool enabled;
  final int maxLines;
  final int? maxLength;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool autoFocus;
  final String? initialValue;
  final bool readOnly;
  final void Function()? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final bool isRequired;
  final String? errorText;
  final bool showCounter;

  const CustomTextField({
    Key? key,
    this.controller,
    required this.labelText,
    this.hintText,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.focusNode,
    this.autoFocus = false,
    this.initialValue,
    this.readOnly = false,
    this.onTap,
    this.contentPadding,
    this.isRequired = false,
    this.errorText,
    this.showCounter = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isRequired) ...[
          Row(
            children: [
              Text(
                labelText,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                '*',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          enabled: enabled,
          maxLines: maxLines,
          maxLength: maxLength,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          textInputAction: textInputAction,
          focusNode: focusNode,
          autofocus: autoFocus,
          initialValue: initialValue,
          readOnly: readOnly,
          onTap: onTap,
          style: TextStyle(
            color: enabled ? Colors.black87 : Colors.grey[600],
          ),
          decoration: InputDecoration(
            labelText: isRequired ? null : labelText,
            hintText: hintText,
            prefixIcon: prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: prefixIcon,
                  )
                : null,
            suffixIcon: suffixIcon != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: suffixIcon,
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[400]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[400]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey[100],
            contentPadding: contentPadding ?? const EdgeInsets.all(16),
            errorText: errorText,
            counterText: showCounter ? null : '',
            hintStyle: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
            ),
            labelStyle: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
            errorStyle: const TextStyle(
              color: AppColors.error,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

// حقل نص للبحث
class SearchTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final void Function(String) onChanged;
  final VoidCallback onClear;
  final VoidCallback? onSearchTap;

  const SearchTextField({
    Key? key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
    this.onSearchTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onTap: onSearchTap,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(
          Icons.search,
          color: Colors.grey[600],
        ),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: Icon(
                  Icons.clear,
                  color: Colors.grey[600],
                ),
                onPressed: onClear,
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        filled: true,
        fillColor: Colors.grey[50],
        hintStyle: TextStyle(
          color: Colors.grey[500],
          fontSize: 14,
        ),
      ),
    );
  }
}

// حقل نص للأرقام فقط
class NumberTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool isRequired;

  const NumberTextField({
    Key? key,
    required this.controller,
    required this.labelText,
    this.hintText,
    this.validator,
    this.onChanged,
    this.isRequired = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      labelText: labelText,
      hintText: hintText,
      keyboardType: TextInputType.number,
      validator: validator ?? Validators.validateNumber,
      onChanged: onChanged,
      prefixIcon: const Icon(Icons.numbers, size: 20),
      isRequired: isRequired,
    );
  }
}

// حقل نص للهاتف
class PhoneTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool isRequired;

  const PhoneTextField({
    Key? key,
    required this.controller,
    this.validator,
    this.onChanged,
    this.isRequired = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      labelText: 'رقم الجوال',
      hintText: '05XXXXXXXX',
      keyboardType: TextInputType.phone,
      validator: validator ?? Validators.validatePhone,
      onChanged: onChanged,
      prefixIcon: const Icon(Icons.phone_android, size: 20),
      isRequired: isRequired,
      maxLength: 10,
      showCounter: true,
    );
  }
}

// حقل نص للبريد الإلكتروني
class EmailTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool isRequired;

  const EmailTextField({
    Key? key,
    required this.controller,
    this.validator,
    this.onChanged,
    this.isRequired = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      labelText: 'البريد الإلكتروني',
      hintText: 'example@email.com',
      keyboardType: TextInputType.emailAddress,
      validator: validator ?? Validators.validateEmail,
      onChanged: onChanged,
      prefixIcon: const Icon(Icons.email_outlined, size: 20),
      isRequired: isRequired,
    );
  }
}

// حقل نص للملاحظات (متعدد الأسطر)
class NotesTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final void Function(String)? onChanged;
  final bool isRequired;

  const NotesTextField({
    Key? key,
    required this.controller,
    required this.labelText,
    this.hintText,
    this.onChanged,
    this.isRequired = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      labelText: labelText,
      hintText: hintText,
      maxLines: 4,
      onChanged: onChanged,
      prefixIcon: const Icon(Icons.note_outlined, size: 20),
      isRequired: isRequired,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
    );
  }
}

// حقل نص للعنوان
class AddressTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool isRequired;
  final VoidCallback? onLocationTap;

  const AddressTextField({
    Key? key,
    required this.controller,
    this.validator,
    this.onChanged,
    this.isRequired = true,
    this.onLocationTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      labelText: 'العنوان',
      hintText: 'أدخل العنوان بالتفصيل',
      validator: validator,
      onChanged: onChanged,
      prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
      suffixIcon: onLocationTap != null
          ? IconButton(
              icon: const Icon(Icons.my_location, size: 20),
              onPressed: onLocationTap,
            )
          : null,
      isRequired: isRequired,
      maxLines: 2,
    );
  }
}

// حقل نص لكلمة المرور
class PasswordTextField extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool isRequired;

  const PasswordTextField({
    Key? key,
    required this.controller,
    this.validator,
    this.onChanged,
    this.isRequired = true,
  }) : super(key: key);

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _obscureText = true;

  void _toggleVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: widget.controller,
      labelText: 'كلمة المرور',
      hintText: 'أدخل كلمة المرور',
      obscureText: _obscureText,
      validator: widget.validator ?? Validators.validatePassword,
      onChanged: widget.onChanged,
      prefixIcon: const Icon(Icons.lock_outline, size: 20),
      suffixIcon: IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: 20,
        ),
        onPressed: _toggleVisibility,
      ),
      isRequired: widget.isRequired,
    );
  }
}