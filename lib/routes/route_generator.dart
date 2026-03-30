// lib/core/routes/route_generator.dart
import 'package:delivery_app/core/services/auth_service.dart';
import 'package:delivery_app/core/services/location_service.dart';
import 'package:delivery_app/data/repositories/driver_repository.dart';
import 'package:delivery_app/domain/providers/location_provider.dart';
import 'package:delivery_app/presentation/screens/main/fuel_filling_screen.dart';
import 'package:delivery_app/presentation/screens/orders/order_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/auth/verify_phone_screen.dart';
import '../../presentation/screens/auth/complete_profile_screen.dart';
import '../../presentation/screens/main/home_screen.dart';
import '../../presentation/screens/main/orders_screen.dart';
import '../../presentation/screens/chat/chat_list_screen.dart';
import '../../presentation/screens/chat/chat_screen.dart';
import '../../presentation/screens/chat/call_screen.dart';
import '../../presentation/screens/settings/notification_settings.dart';
import '../../presentation/screens/settings/help_screen.dart';
import 'app_routes.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      // الشاشات العامة
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      
      case AppRoutes.verifyPhone:
        return MaterialPageRoute(builder: (_) => const VerifyPhoneScreen());
      
      case AppRoutes.completeProfile:
        return MaterialPageRoute(builder: (_) => const CompleteProfileScreen());

      // الشاشات الرئيسية
      case '/home':
        return MaterialPageRoute(builder: (_) => const DriverHomeScreen());



        case '/fuel-filling':
        // الحصول على البيانات من الـ arguments
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (context) => LocationProvider(
              locationService: LocationService(),
              driverRepository: DriverRepository(authService: AuthService()),
            ),
            child: FuelFillingScreen(
              orderId: args?['orderId'] as String?,
              clientId: args?['clientId'] as String?,
            ),
          ),
        );


      
      case AppRoutes.orders:
        return MaterialPageRoute(builder: (_) => const OrdersScreen());
      
      // case AppRoutes.profile:
      //   return MaterialPageRoute(builder: (_) => const ProfileScreen());

      // شاشات الطلبات
      case AppRoutes.orderDetails:
        if (args is Map<String, dynamic>) {
          return MaterialPageRoute(
            builder: (_) => OrderDetailsScreen(orderId: args['order']),
          );
        }
        return _errorRoute();
      
      // case AppRoutes.deliveryProof:
      //   if (args is Map<String, dynamic>) {
      //     return MaterialPageRoute(
      //       builder: (_) => DeliveryProofScreen(order: args['order']),
      //     );
      //   }
      //   return _errorRoute();


      

      // شاشات المحادثات
      case AppRoutes.chatList:
        return MaterialPageRoute(builder: (_) => const ChatListScreen());
      
      case AppRoutes.chat:
        if (args is Map<String, dynamic>) {
          return MaterialPageRoute(
            builder: (_) => ChatScreen(
              chatId: args['chatId'],
              orderId: args['orderId'],
            ),
          );
        }
        return _errorRoute();
      
      case AppRoutes.call:
        if (args is Map<String, dynamic>) {
          return MaterialPageRoute(
            builder: (_) => CallScreen(
              callId: args['callId'],
              chatId: args['chatId'],
              isIncoming: args['isIncoming'] ?? false,
            ),
          );
        }
        return _errorRoute();

      // // شاشات الإعدادات
      // case AppRoutes.vehicleSettings:
      //   return MaterialPageRoute(builder: (_) => const VehicleSettingsScreen());
      
      case AppRoutes.notificationSettings:
        return MaterialPageRoute(builder: (_) => const NotificationSettingsScreen());
      
      case AppRoutes.help:
        return MaterialPageRoute(builder: (_) => const HelpScreen());

      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('خطأ')),
        body: const Center(
          child: Text('حدث خطأ في التوجيه'),
        ),
      ),
    );
  }

  // تحقق من الصلاحيات قبل التوجيه
  static bool canAccessRoute(String routeName, String userType) {
    final protectedRoutes = [
      AppRoutes.home,
      AppRoutes.orders,
      AppRoutes.profile,
    ];

    if (protectedRoutes.contains(routeName)) {
      return userType == 'driver';
    }

    return true;
  }
}