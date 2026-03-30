// // lib/presentation/layout/main_layout.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../domain/providers/navigation_provider.dart';
// import 'app_bar.dart';
// import 'bottom_navigation.dart';
// import 'drawer.dart';

// class MainLayout extends StatelessWidget {
//   final Widget child;
//   final String title;
//   final bool showAppBar;
//   final bool showBottomNav;
//   final List<Widget>? actions;

//   const MainLayout({
//     Key? key,
//     required this.child,
//     required this.title,
//     this.showAppBar = true,
//     this.showBottomNav = true,
//     this.actions,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       // AppBar المخصص
//       appBar: showAppBar
//           ? CustomAppBar(
//               title: title,
//               actions: actions,
//             )
//           : null,

//       // القائمة الجانبية
//       drawer: showAppBar ? const CustomDrawer() : null,

//       // المحتوى الرئيسي
//       body: SafeArea(
//         child: child,
//       ),

//       // التنقل السفلي
//       bottomNavigationBar: showBottomNav
//           ? Consumer<NavigationProvider>(
//               builder: (context, navProvider, child) {
//                 return CustomBottomNavigation(
//                   currentIndex: navProvider.currentIndex,
//                   onTap: (index) => navProvider.changeTab(index),
//                 );
//               },
//             )
//           : null,
//     );
//   }
// }

// // نسخة مبسطة للشاشات بدون AppBar
// class SimpleLayout extends StatelessWidget {
//   final Widget child;
//   final Color? backgroundColor;

//   const SimpleLayout({
//     Key? key,
//     required this.child,
//     this.backgroundColor,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: backgroundColor,
//       body: SafeArea(
//         child: child,
//       ),
//     );
//   }
// }