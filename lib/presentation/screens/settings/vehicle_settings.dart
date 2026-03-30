// // lib/presentation/screens/settings/vehicle_settings.dart
// import 'package:delivery_app/core/theme/colors.dart';
// import 'package:delivery_app/core/theme/text_styles.dart';
// import 'package:delivery_app/data/models/driver_model.dart';
// import 'package:delivery_app/domain/providers/driver_provider.dart';
// import 'package:delivery_app/presentation/widgets/common/custom_button.dart';
// import 'package:delivery_app/presentation/widgets/common/custom_textfield.dart';
// import 'package:delivery_app/presentation/widgets/common/loading_indicator.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:provider/provider.dart';

// class VehicleSettingsScreen extends StatefulWidget {
//   const VehicleSettingsScreen({Key? key}) : super(key: key);

//   @override
//   State<VehicleSettingsScreen> createState() => _VehicleSettingsScreenState();
// }

// class _VehicleSettingsScreenState extends State<VehicleSettingsScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _typeController = TextEditingController();
//   final _modelController = TextEditingController();
//   final _yearController = TextEditingController();
//   final _licensePlateController = TextEditingController();
//   final _colorController = TextEditingController();

//   bool _isLoading = false;
//   bool _hasChanges = false;
//   String? _insuranceFile;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadVehicleData();
//     });
//   }

//   void _loadVehicleData() {
//     final driverProvider = Provider.of<DriverProvider>(context, listen: false);
//     final vehicle = driverProvider.driver?.completeProfile?.vehicleInfo;

//     if (vehicle != null) {
//       _typeController.text = vehicle.type ?? '';
//       _modelController.text = vehicle.model ?? '';
//       _yearController.text = vehicle.year?.toString() ?? '';
//       _licensePlateController.text = vehicle.licensePlate ?? '';
//       _colorController.text = vehicle.color ?? '';
//       _insuranceFile = vehicle.insurance?.file;
//     }
//   }

//   void _onFieldChanged() {
//     if (!_hasChanges) {
//       setState(() {
//         _hasChanges = true;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('إعدادات المركبة'),
//         backgroundColor: AppColors.primary,
//         foregroundColor: Colors.white,
//         actions: [
//           if (_hasChanges)
//             IconButton(
//               icon: const Icon(Icons.save),
//               onPressed: _saveVehicleInfo,
//               tooltip: 'حفظ التغييرات',
//             ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: LoadingIndicator())
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16),
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   children: [
//                     // معلومات المركبة الأساسية
//                     _buildVehicleInfoSection(),
//                     const SizedBox(height: 24),
                    
//                     // وثائق التأمين
//                     _buildInsuranceSection(),
//                     const SizedBox(height: 24),
                    
//                     // زر الحفظ
//                     _buildSaveButton(),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   Widget _buildVehicleInfoSection() {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'معلومات المركبة',
//               style: TextStyles.heading3,
//             ),
//             const SizedBox(height: 16),
            
//             // نوع المركبة
//             CustomTextField(
//               controller: _typeController,
//               labelText: 'نوع المركبة *',
//               hintText: 'مثال: سيارة دفع رباعي، شاحنة صغيرة',
//               // prefixIcon: Icons.directions_car_outlined,
//               onChanged: (_) => _onFieldChanged(),
//               validator: (value) {
//                 if (value == null || value.isEmpty) {
//                   return 'يرجى إدخال نوع المركبة';
//                 }
//                 return null;
//               },
//             ),
//             const SizedBox(height: 16),
            
//             // الموديل
//             CustomTextField(
//               controller: _modelController,
//               labelText: 'الموديل *',
//               hintText: 'مثال: كيا سورينتو 2023',
//               // prefixIcon: Icons.model_training_outlined,
//               onChanged: (_) => _onFieldChanged(),
//               validator: (value) {
//                 if (value == null || value.isEmpty) {
//                   return 'يرجى إدخال موديل المركبة';
//                 }
//                 return null;
//               },
//             ),
//             const SizedBox(height: 16),
            
//             Row(
//               children: [
//                 // سنة الصنع
//                 Expanded(
//                   child: CustomTextField(
//                     controller: _yearController,
//                     labelText: 'سنة الصنع',
//                     hintText: '2023',
//                     keyboardType: TextInputType.number,
//                     // prefixIcon: Icons.calendar_today_outlined,
//                     onChanged: (_) => _onFieldChanged(),
//                     validator: (value) {
//                       if (value != null && value.isNotEmpty) {
//                         final year = int.tryParse(value);
//                         if (year == null || year < 1990 || year > DateTime.now().year + 1) {
//                           return 'سنة غير صالحة';
//                         }
//                       }
//                       return null;
//                     },
//                   ),
//                 ),
//                 const SizedBox(width: 16),
                
//                 // اللون
//                 Expanded(
//                   child: CustomTextField(
//                     controller: _colorController,
//                     labelText: 'اللون',
//                     hintText: 'أبيض، أسود، إلخ',
//                     // prefixIcon: Icons.color_lens_outlined,
//                     onChanged: (_) => _onFieldChanged(),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
            
//             // رقم اللوحة
//             CustomTextField(
//               controller: _licensePlateController,
//               labelText: 'رقم اللوحة *',
//               hintText: 'أ ب ج 1234',
//               // prefixIcon: Icons.confirmation_number_outlined,
//               onChanged: (_) => _onFieldChanged(),
//               validator: (value) {
//                 if (value == null || value.isEmpty) {
//                   return 'يرجى إدخال رقم اللوحة';
//                 }
//                 return null;
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInsuranceSection() {
//     final driverProvider = Provider.of<DriverProvider>(context);
//     final insurance = driverProvider.driver?.completeProfile?.vehicleInfo?.insurance;

//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'وثيقة التأمين',
//               style: TextStyles.heading3,
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'رفع وثيقة التأمين سارية المفعول',
//               style: TextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
//             ),
//             const SizedBox(height: 16),
            
//             // عرض وثيقة التأمين الحالية
//             _buildCurrentInsuranceCard(insurance),
//             const SizedBox(height: 16),
            
//             // زر رفع وثيقة جديدة
//             CustomButton(
//               text: 'رفع وثيقة التأمين',
//               onPressed: _uploadInsuranceDocument,
//               backgroundColor: AppColors.primary,
//               textColor: Colors.white,
//               // icon: Icons.upload_file,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildCurrentInsuranceCard(VehicleInsurance? insurance) {
//     final hasInsurance = insurance != null && 
//                         insurance.file != null && 
//                         insurance.file!.isNotEmpty;

//     if (!hasInsurance) {
//       return Card(
//         color: AppColors.warning.withOpacity(0.1),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             children: [
//               Icon(Icons.warning_amber_outlined, color: AppColors.warning),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'لم يتم رفع وثيقة التأمين بعد',
//                       style: TextStyles.bodyMedium.copyWith(color: AppColors.warning),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       'يرجى رفع وثيقة التأمين سارية المفعول',
//                       style: TextStyles.caption.copyWith(color: AppColors.textSecondary),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return Card(
//       color: (insurance?.verified ?? false) 
//           ? AppColors.success.withOpacity(0.1)
//           : AppColors.warning.withOpacity(0.1),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(
//                   (insurance?.verified ?? false) ? Icons.verified : Icons.pending,
//                   color: (insurance?.verified ?? false) ? AppColors.success : AppColors.warning,
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   (insurance?.verified ?? false) ? 'موثق' : 'قيد المراجعة',
//                   style: TextStyles.bodyMedium.copyWith(
//                     color: (insurance?.verified ?? false) ? AppColors.success : AppColors.warning,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
            
//             if (insurance?.expiryDate != null)
//               Text(
//                 'تاريخ الانتهاء: ${_formatDate(insurance!.expiryDate!)}',
//                 style: TextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
//               ),
            
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(
//                   child: CustomButton(
//                     text: 'عرض الوثيقة',
//                     onPressed: () => _viewInsuranceDocument(insurance!.file!),
//                     backgroundColor: AppColors.primary,
//                     textColor: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 IconButton(
//                   icon: const Icon(Icons.delete_outline, color: Colors.red),
//                   onPressed: _deleteInsuranceDocument,
//                   tooltip: 'حذف الوثيقة',
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSaveButton() {
//     if (!_hasChanges) return const SizedBox();
    
//     return CustomButton(
//       text: 'حفظ التغييرات',
//       onPressed: _saveVehicleInfo,
//       backgroundColor: AppColors.success,
//       textColor: Colors.white,
//       isLoading: _isLoading,
//       // icon: Icons.save,
//     );
//   }

//   Future<void> _saveVehicleInfo() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);

//     try {
//       final driverProvider = Provider.of<DriverProvider>(context, listen: false);

//       final vehicleInfo = {
//         'type': _typeController.text,
//         'model': _modelController.text,
//         'year': _yearController.text.isNotEmpty ? int.tryParse(_yearController.text) : null,
//         'licensePlate': _licensePlateController.text,
//         'color': _colorController.text,
//         if (_insuranceFile != null) 'insuranceFile': _insuranceFile,
//       };

//       final success = await driverProvider.updateVehicleInfo(vehicleInfo);

//       if (success) {
//         setState(() => _hasChanges = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم حفظ معلومات المركبة بنجاح'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(driverProvider.error ?? 'فشل في حفظ المعلومات'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('حدث خطأ: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _uploadInsuranceDocument() async {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) => SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ListTile(
//               leading: const Icon(Icons.photo_library),
//               title: const Text('اختر من المعرض'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickInsuranceFromGallery();
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.camera_alt),
//               title: const Text('التقاط صورة'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _takeInsurancePhoto();
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _pickInsuranceFromGallery() async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final XFile? image = await picker.pickImage(
//         source: ImageSource.gallery,
//         maxWidth: 1920,
//         maxHeight: 1080,
//         imageQuality: 80,
//       );

//       if (image != null) {
//         setState(() {
//           _insuranceFile = image.path;
//           _hasChanges = true;
//         });
        
//         // TODO: رفع الصورة إلى السيرفر
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم اختيار صورة التأمين'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('فشل في اختيار الصورة: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   Future<void> _takeInsurancePhoto() async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final XFile? image = await picker.pickImage(
//         source: ImageSource.camera,
//         maxWidth: 1920,
//         maxHeight: 1080,
//         imageQuality: 80,
//       );

//       if (image != null) {
//         setState(() {
//           _insuranceFile = image.path;
//           _hasChanges = true;
//         });
        
//         // TODO: رفع الصورة إلى السيرفر
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم التقاط صورة التأمين'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('فشل في التقاط الصورة: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   void _viewInsuranceDocument(String fileUrl) {
//     // TODO: تنفيذ عرض الوثيقة
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('وثيقة التأمين'),
//         content: Image.network(fileUrl),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('إغلاق'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _deleteInsuranceDocument() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('حذف وثيقة التأمين'),
//         content: const Text('هل أنت متأكد من حذف وثيقة التأمين؟'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('إلغاء'),
//           ),
//           TextButton(
//             onPressed: () {
//               setState(() {
//                 _insuranceFile = null;
//                 _hasChanges = true;
//               });
//               Navigator.pop(context);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('تم حذف وثيقة التأمين'),
//                   backgroundColor: Colors.green,
//                 ),
//               );
//             },
//             child: const Text('حذف', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDate(DateTime date) {
//     return '${date.day}/${date.month}/${date.year}';
//   }

//   @override
//   void dispose() {
//     _typeController.dispose();
//     _modelController.dispose();
//     _yearController.dispose();
//     _licensePlateController.dispose();
//     _colorController.dispose();
//     super.dispose();
//   }
// }