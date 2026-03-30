// lib/domain/providers/navigation_provider.dart
import 'package:flutter/foundation.dart';

class NavigationProvider with ChangeNotifier {
  int _currentIndex = 0;
  String _currentRoute = '/home';
  List<String> _routeHistory = [];

  int get currentIndex => _currentIndex;
  String get currentRoute => _currentRoute;
  List<String> get routeHistory => _routeHistory;

  void changeTab(int index) {
    _currentIndex = index;
    _updateRouteForTab(index);
    notifyListeners();
  }

  void navigateTo(String route, {bool addToHistory = true}) {
    if (addToHistory) {
      _routeHistory.add(_currentRoute);
    }
    
    _currentRoute = route;
    _updateTabForRoute(route);
    notifyListeners();
  }

  void goBack() {
    if (_routeHistory.isNotEmpty) {
      _currentRoute = _routeHistory.removeLast();
      _updateTabForRoute(_currentRoute);
      notifyListeners();
    }
  }

  void _updateRouteForTab(int index) {
    switch (index) {
      case 0:
        _currentRoute = '/home';
        break;
      case 1:
        _currentRoute = '/orders';
        break;
      case 2:
        _currentRoute = '/active-orders';
        break;
      case 3:
        _currentRoute = '/earnings';
        break;
      case 4:
        _currentRoute = '/profile';
        break;
    }
  }

  void _updateTabForRoute(String route) {
    switch (route) {
      case '/home':
        _currentIndex = 0;
        break;
      case '/orders':
        _currentIndex = 1;
        break;
      case '/active-orders':
        _currentIndex = 2;
        break;
      case '/earnings':
        _currentIndex = 3;
        break;
      case '/profile':
        _currentIndex = 4;
        break;
      default:
        _currentIndex = -1; // للشاشات غير الرئيسية
    }
  }

  void clearHistory() {
    _routeHistory.clear();
  }

  bool get canGoBack => _routeHistory.isNotEmpty;
}