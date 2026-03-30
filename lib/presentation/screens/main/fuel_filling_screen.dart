import 'dart:async';
import 'package:delivery_app/domain/providers/location_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:delivery_app/core/theme/colors.dart';
import 'package:delivery_app/core/theme/text_styles.dart';
import 'package:delivery_app/data/models/location_model.dart';
import 'package:delivery_app/presentation/widgets/map/route_polyline.dart';
import 'package:delivery_app/presentation/widgets/map/location_tracker.dart';

// نموذج لمحطة أرامكو
class AramcoStation {
  final String id;
  final String name;
  final String region;
  final String city;
  final String address;
  final LocationModel location;
  final List<String> availableFuels;
  final bool isOpen24Hours;
  final double rating;

  AramcoStation({
    required this.id,
    required this.name,
    required this.region,
    required this.city,
    required this.address,
    required this.location,
    required this.availableFuels,
    this.isOpen24Hours = true,
    this.rating = 4.5,
  });

  factory AramcoStation.fromJson(Map<String, dynamic> json) {
    return AramcoStation(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      region: json['region'] ?? '',
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      location: LocationModel.fromJson(json['location'] ?? {}),
      availableFuels: List<String>.from(json['availableFuels'] ?? []),
      isOpen24Hours: json['isOpen24Hours'] ?? true,
      rating: json['rating']?.toDouble() ?? 4.5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'region': region,
      'city': city,
      'address': address,
      'location': location.toJson(),
      'availableFuels': availableFuels,
      'isOpen24Hours': isOpen24Hours,
      'rating': rating,
    };
  }

  String get fullName => '$name - $city, $region';
}

class FuelFillingScreen extends StatefulWidget {
  final String? orderId;
  final String? clientId;

  const FuelFillingScreen({Key? key, this.orderId, this.clientId})
      : super(key: key);

  @override
  State<FuelFillingScreen> createState() => _FuelFillingScreenState();
}

class _FuelFillingScreenState extends State<FuelFillingScreen> {
  // حالات الصفحة
  int _currentStep = 0;
  String? _selectedRegion;
  AramcoStation? _selectedStation;
  bool _isNavigating = false;
  bool _hasArrived = false;
  bool _isSubmitting = false;

  // بيانات التعبئة
  final Map<String, dynamic> _fuelData = {
    'fuelType': '91',
    'liters': 0.0,
    'amount': 0.0,
    'notes': '',
  };

  // قائمة المناطق
  final List<String> _regions = [
    'القصيم',
    'الرياض',
    'مكة المكرمة',
    'المدينة المنورة',
    'المنطقة الشرقية',
    'عسير',
    'جازان',
    'نجران',
    'الباحة',
    'الجوف',
    'تبوك',
    'حائل',
    'الحدود الشمالية',
  ];

  // محطات وهمية للعرض (في التطبيق الحقيقي ستأتي من API)
  final List<AramcoStation> _stations = [
    AramcoStation(
      id: '1',
      name: 'أرامكو القصيم الرئيسية',
      region: 'القصيم',
      city: 'بريدة',
      address: 'طريق الملك فهد، بريدة',
      location: LocationModel(
        lat: 26.3341,
        lng: 43.9660,
        address: 'طريق الملك فهد، بريدة',
        lastUpdated: DateTime.now(),
        coordinates: {'lat': 26.3341, 'lng': 43.9660},
      ),
      availableFuels: ['91', '95', 'ديزل'],
      isOpen24Hours: true,
      rating: 4.7,
    ),
    AramcoStation(
      id: '2',
      name: 'أرامكو بريدة الجنوبية',
      region: 'القصيم',
      city: 'بريدة',
      address: 'حي الوشم، بريدة',
      location: LocationModel(
        lat: 26.3200,
        lng: 43.9500,
        address: 'حي الوشم، بريدة',
        lastUpdated: DateTime.now(),
        coordinates: {'lat': 26.3200, 'lng': 43.9500},
      ),
      availableFuels: ['91', '95', 'ديزل'],
      isOpen24Hours: true,
      rating: 4.5,
    ),
    AramcoStation(
      id: '3',
      name: 'أرامكو عنيزة',
      region: 'القصيم',
      city: 'عنيزة',
      address: 'طريق الملك عبدالعزيز، عنيزة',
      location: LocationModel(
        lat: 26.0851,
        lng: 43.9896,
        address: 'طريق الملك عبدالعزيز، عنيزة',
        lastUpdated: DateTime.now(),
        coordinates: {'lat': 26.0851, 'lng': 43.9896},
      ),
      availableFuels: ['91', '95', 'ديزل'],
      isOpen24Hours: true,
      rating: 4.6,
    ),
    AramcoStation(
      id: '4',
      name: 'أرامكو الرياض الشمالية',
      region: 'الرياض',
      city: 'الرياض',
      address: 'طريق الملك فهد، الرياض',
      location: LocationModel(
        lat: 24.7743,
        lng: 46.7386,
        address: 'طريق الملك فهد، الرياض',
        lastUpdated: DateTime.now(),
        coordinates: {'lat': 24.7743, 'lng': 46.7386},
      ),
      availableFuels: ['91', '95', 'ديزل'],
      isOpen24Hours: true,
      rating: 4.8,
    ),
  ];

  final TextEditingController _litersController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  late LocationProvider _locationProvider;
  StreamSubscription? _locationSubscription;
  List<LocationModel> _routePoints = [];

  @override
  void initState() {
    super.initState();
    // تحديد المنطقة الافتراضية
    _selectedRegion = 'القصيم';
    // تحميل المحطات الخاصة بالمنطقة المختارة
    _loadStationsForRegion(_selectedRegion!);
    // تهيئة بيانات الموقع
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLocation();
    });
  }

  Future<void> _initializeLocation() async {
    _locationProvider = Provider.of<LocationProvider>(context, listen: false);

    // التحقق من خدمات الموقع
    final hasLocation = await _locationProvider.initializeFullLocationService();

    if (hasLocation) {
      // بدء تتبع الموقع إذا لم يكن يعمل
      if (!_locationProvider.isTracking) {
        await _locationProvider.startLocationTracking();
      }

      // الاستماع لتحديثات الموقع
      _locationSubscription =
          Stream.periodic(const Duration(seconds: 10)).listen((_) async {
        if (_locationProvider.currentLocation != null &&
            _selectedStation != null &&
            !_hasArrived) {
          await _checkArrivalStatus();
        }
      });
    }
  }

  Future<void> _checkArrivalStatus() async {
    if (_locationProvider.currentLocation == null || _selectedStation == null)
      return;

    final distance = _locationProvider.currentLocation!.distanceTo(
      _selectedStation!.location,
    );

    // إذا كان السائق على بعد 100 متر أو أقل، يعتبر أنه وصل
    if (distance <= 0.1 && !_hasArrived) {
      // 100 متر = 0.1 كم
      setState(() {
        _hasArrived = true;
        _currentStep = 2;
      });

      // إشعار الوصول
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              const Text('🎉 وصلت إلى محطة الوقود! يمكنك الآن تعبئة البيانات'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  void _loadStationsForRegion(String region) {
    // في التطبيق الحقيقي، سيتم جلب البيانات من API
    // هنا نستخدم البيانات الوهمية
    setState(() {
      _selectedRegion = region;
      _selectedStation = _stations.firstWhere(
        (station) => station.region == region,
        orElse: () => _stations.first,
      );
    });
  }

  void _selectStation(AramcoStation station) {
    setState(() {
      _selectedStation = station;
      _currentStep = 1;
    });

    // توليد نقاط طريق وهمية
    _generateRoutePoints();
  }

  void _generateRoutePoints() {
    if (_locationProvider.currentLocation == null || _selectedStation == null)
      return;

    // إنشاء نقاط طريق وهمية بين الموقع الحالي والمحطة
    _routePoints = [
      _locationProvider.currentLocation!,
      LocationModel(
        lat: (_locationProvider.currentLocation!.lat +
                _selectedStation!.location.lat) /
            2,
        lng: (_locationProvider.currentLocation!.lng +
                _selectedStation!.location.lng) /
            2,
        address: 'منتصف الطريق',
        lastUpdated: DateTime.now(),
        coordinates: {
          'lat': (_locationProvider.currentLocation!.lat +
                  _selectedStation!.location.lat) /
              2,
          'lng': (_locationProvider.currentLocation!.lng +
                  _selectedStation!.location.lng) /
              2,
        },
      ),
      _selectedStation!.location,
    ];
  }

  Future<void> _startNavigation() async {
    setState(() {
      _isNavigating = true;
    });

    // في التطبيق الحقيقي، سيتم فتح تطبيق خرائط خارجي
    // أو استخدام خرائط Google مباشرة

    // لمحاكاة التنقل
    await Future.delayed(const Duration(seconds: 2));

    // توليد نقاط الطريق
    _generateRoutePoints();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🚗 بدء التوجيه نحو محطة الوقود'),
        backgroundColor: AppColors.info,
      ),
    );
  }

  Future<void> _submitFuelData() async {
    if (_fuelData['liters'] <= 0 || _fuelData['fuelType'].isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ يرجى إدخال بيانات التعبئة الصحيحة'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // محاكاة إرسال البيانات للسيرفر
      await Future.delayed(const Duration(seconds: 2));

      // إنشاء كائن البيانات للإرسال
      final submissionData = {
        'orderId': widget.orderId,
        'clientId': widget.clientId,
        'station': _selectedStation?.toJson(),
        'fuelData': _fuelData,
        'driverLocation': _locationProvider.currentLocation?.toJson(),
        'arrivalTime': DateTime.now().toIso8601String(),
        'submissionTime': DateTime.now().toIso8601String(),
      };

      // في التطبيق الحقيقي، سيتم إرسال البيانات للسيرفر
      print('📤 إرسال بيانات التعبئة: $submissionData');

      // إشعار النجاح
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ تم إرسال بيانات التعبئة بنجاح'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 3),
        ),
      );

      // الانتقال للخطوة التالية أو العودة
      await Future.delayed(const Duration(seconds: 2));

      // إغلاق الشاشة مع نتيجة
      Navigator.of(context).pop({
        'success': true,
        'data': submissionData,
        'message': 'تم تعبئة الوقود بنجاح',
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ فشل في إرسال البيانات: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildRegionSelection();
      case 1:
        return _buildNavigationScreen();
      case 2:
        return _buildFuelDataForm();
      default:
        return _buildRegionSelection();
    }
  }

  Widget _buildRegionSelection() {
    final filteredStations =
        _stations.where((s) => s.region == _selectedRegion).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // العنوان
          Text(
            'توجيه للتعبئة من أرامكو',
            style: TextStyles.heading1.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Text(
            'اختر المنطقة والمحطة المناسبة للتوجيه',
            style:
                TextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),

          // اختيار المنطقة
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المنطقة',
                    style: TextStyles.heading3,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedRegion,
                    decoration: InputDecoration(
                      labelText: 'اختر المنطقة',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    items: _regions.map((region) {
                      return DropdownMenuItem(
                        value: region,
                        child: Text(region),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        _loadStationsForRegion(value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // قائمة المحطات
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'فروع أرامكو في $_selectedRegion',
                        style: TextStyles.heading3,
                      ),
                      Chip(
                        label: Text('${filteredStations.length} محطة'),
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...filteredStations.map((station) {
                    return _buildStationCard(station);
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationCard(AramcoStation station) {
    final isSelected = _selectedStation?.id == station.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isSelected ? AppColors.primary.withOpacity(0.05) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.primary : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _selectStation(station),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      station.name,
                      style: TextStyles.bodySmall,
                    ),
                  ),
                  if (station.isOpen24Hours)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.success),
                      ),
                      child: Text(
                        '24 ساعة',
                        style: TextStyles.caption
                            .copyWith(color: AppColors.success),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      station.address,
                      style: TextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.local_gas_station,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    station.availableFuels.join('، '),
                    style: TextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Icon(Icons.star, size: 16, color: AppColors.warning),
                      const SizedBox(width: 2),
                      Text(
                        station.rating.toString(),
                        style: TextStyles.bodySmall
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              if (isSelected)
                Column(
                  children: [
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => _selectStation(station),
                      icon: const Icon(Icons.directions),
                      label: const Text('بدء الذهاب إلى هذه المحطة'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationScreen() {
    return Column(
      children: [
        // شريط حالة التتبع
        const LocationTracker(autoStart: true),

        // الخريطة مع المسار
        Expanded(
          child: Stack(
            children: [
              if (_selectedStation != null)
                RoutePolylineWidget(
                  routePoints: _routePoints,
                  currentLocation: _locationProvider.currentLocation,
                  destination: _selectedStation!.location,
                  polylineColor: AppColors.primary,
                  showMarkers: true,
                )
              else
                const Center(
                  child: CircularProgressIndicator(),
                ),

              // معلومات المحطة
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.local_gas_station,
                                color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _selectedStation?.name ?? 'محطة أرامكو',
                                // style: TextStyles.heading4,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _selectedStation?.address ?? 'جاري تحميل العنوان...',
                          style: TextStyles.bodySmall
                              .copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        if (_locationProvider.currentLocation != null &&
                            _selectedStation != null)
                          Row(
                            children: [
                              const Icon(Icons.directions, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'المسافة: ${_locationProvider.currentLocation!.getFormattedDistanceTo(_selectedStation!.location)}',
                                style: TextStyles.bodyMedium
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // زر بدء التنقل
              if (!_isNavigating)
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: ElevatedButton.icon(
                    onPressed: _startNavigation,
                    icon: const Icon(Icons.navigation),
                    label: const Text('بدء التنقل'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

              // زر تأكيد الوصول
              if (_isNavigating && !_hasArrived)
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _hasArrived = true;
                        _currentStep = 2;
                      });
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text('تأكيد الوصول إلى المحطة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFuelDataForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // تأكيد الوصول
          Card(
            color: AppColors.success.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.success, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تم الوصول إلى المحطة',
                          style: TextStyles.bodyLarge
                              .copyWith(color: AppColors.success),
                        ),
                        Text(
                          _selectedStation?.fullName ?? '',
                          style: TextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // نموذج بيانات التعبئة
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'بيانات التعبئة',
                    style: TextStyles.heading3,
                  ),
                  const SizedBox(height: 20),

                  // نوع الوقود
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'نوع الوقود',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    initialValue: _fuelData['fuelType'],
                    onChanged: (value) => _fuelData['fuelType'] = value,
                  ),

                  const SizedBox(height: 16),

                  // عدد اللترات
                  TextFormField(
                    controller: _litersController,
                    decoration: InputDecoration(
                      labelText: 'عدد اللترات',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      suffixText: 'لتر',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      _fuelData['liters'] = double.tryParse(value) ?? 0.0;
                      _fuelData['amount'] =
                          _fuelData['liters'] * 2.18; // سعر وهمي
                    },
                  ),

                  const SizedBox(height: 16),

                  // المبلغ المقدر
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: AppColors.primary.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'المبلغ المقدر',
                          style: TextStyles.bodyMedium
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${_fuelData['amount'].toStringAsFixed(2)} ريال',
                          style: TextStyles.bodySmall
                              .copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ملاحظات
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'ملاحظات (اختياري)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    maxLines: 3,
                    onChanged: (value) => _fuelData['notes'] = value,
                  ),

                  const SizedBox(height: 24),

                  // صورة الفاتورة (اختياري)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'صورة الفاتورة (اختياري)',
                          style: TextStyles.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            // إضافة رفع صورة الفاتورة
                          },
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('إضافة صورة الفاتورة'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[100],
                            foregroundColor: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // زر تأكيد الإرسال
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submitFuelData,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSubmitting
                ? const CircularProgressIndicator(color: Colors.white)
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.send),
                      const SizedBox(width: 8),
                      const Text('تأكيد وإرسال البيانات للإدارة'),
                    ],
                  ),
          ),

          const SizedBox(height: 8),

          // زر العودة
          TextButton(
            onPressed: () {
              setState(() {
                _currentStep = 1;
                _hasArrived = false;
              });
            },
            child: const Text('العودة للخريطة'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _litersController.dispose();
    _notesController.dispose();
    _locationSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentStep == 0
              ? 'اختر المحطة'
              : _currentStep == 1
                  ? 'التوجيه للمحطة'
                  : 'تعبئة البيانات',
        ),
        centerTitle: true,
        actions: [
          // مؤشر الموقع
          Consumer<LocationProvider>(
            builder: (context, locationProvider, child) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: LocationIndicator(
                  location: locationProvider.currentLocation,
                  isTracking: locationProvider.isTracking,
                ),
              );
            },
          ),
        ],
      ),
      body: _buildStepContent(),
      // مؤشر التقدم
      bottomNavigationBar: _currentStep < 2
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: LinearProgressIndicator(
                value: (_currentStep + 1) / 3,
                backgroundColor: Colors.grey[200],
                color: AppColors.primary,
              ),
            )
          : null,
    );
  }
}

// خدمات قاعدة البيانات - يجب إنشاء ملف جديد لدمج قاعدة البيانات
class FuelService {
  // دالة لإرسال بيانات التعبئة للسيرفر
  static Future<Map<String, dynamic>> submitFuelData(
      Map<String, dynamic> data) async {
    try {
      // في التطبيق الحقيقي، سيتم استخدام HTTP Client
      await Future.delayed(const Duration(seconds: 2));

      return {
        'success': true,
        'message': 'تم إرسال بيانات التعبئة بنجاح',
        'data': data,
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw Exception('فشل في إرسال البيانات: $e');
    }
  }

  // دالة لتحديث حالة الطلب
  static Future<Map<String, dynamic>> updateOrderStatus({
    required String orderId,
    required String status,
    required Map<String, dynamic> fuelData,
  }) async {
    try {
      // محاكاة اتصال API
      await Future.delayed(const Duration(seconds: 1));

      return {
        'success': true,
        'orderId': orderId,
        'status': status,
        'fuelData': fuelData,
        'updatedAt': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw Exception('فشل في تحديث حالة الطلب: $e');
    }
  }

  // دالة لإشعار الإدارة
  static Future<Map<String, dynamic>> notifyAdmin({
    required Map<String, dynamic> fuelData,
    required String driverId,
    required String clientId,
  }) async {
    try {
      // محاكاة إرسال إشعار
      await Future.delayed(const Duration(seconds: 1));

      return {
        'success': true,
        'notification': {
          'title': 'طلب تعبئة وقود جديد',
          'body':
              'تم تعبئة ${fuelData['liters']} لتر من وقود ${fuelData['fuelType']}',
          'data': fuelData,
          'driverId': driverId,
          'clientId': clientId,
          'timestamp': DateTime.now().toIso8601String(),
        },
      };
    } catch (e) {
      throw Exception('فشل في إرسال الإشعار: $e');
    }
  }
}
