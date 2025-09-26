import 'package:book_my_farm_admin/firebase.dart';
import 'package:book_my_farm_admin/screens/login_screen.dart';
import 'package:book_my_farm_admin/screens/splash_screen.dart';
import 'package:book_my_farm_admin/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/farms/farms_screen.dart';
import 'screens/bookings/bookings_screen.dart';
import 'screens/banner/banner_management_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/farm_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/banner_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/booking_status_provider.dart';
import 'providers/analytics_provider.dart';
import 'services/connectivity_service.dart';
import 'services/permission_service.dart';
import 'dart:developer';

// Handle background messages
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Handling a background message: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ApiConfig.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BannerProvider(AuthProvider())),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(
          create: (_) => BookingStatusProvider(BookingProvider()),
        ),
        ChangeNotifierProvider(create: (_) => FarmProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book My Farm Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/admin_dashboard': (context) => const AdminDashboard(),
        '/banner_management': (context) => const BannerManagementScreen(),
      },
    );
  }
}

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen> {
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _initializeApp();
//   }
//
//   Future<void> _initializeApp() async {
//     try {
//       // Check internet connectivity
//       bool hasInternet = await ConnectivityService.checkInternetConnection();
//       if (!hasInternet) {
//         if (mounted) {
//           ConnectivityService.showNoInternetDialog(context);
//           return;
//         }
//       }
//       // Request permissions
//       if (mounted) {
//         await PermissionService.requestPermissions(context);
//       }
//
//       // Initialize other services (Firebase, etc.)
//       // TODO: Add your initialization code here
//
//       // Navigate to login or home screen
//       if (mounted) {
//         Navigator.pushReplacementNamed(context, '/login');
//       }
//     } catch (e) {
//       log('Error initializing app: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Error initializing app: $e')));
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Add your splash screen logo or branding here
//             const FlutterLogo(size: 100),
//             const SizedBox(height: 24),
//             if (_isLoading)
//               const CircularProgressIndicator()
//             else
//               ElevatedButton(
//                 onPressed: _initializeApp,
//                 child: const Text('Retry'),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const FarmsScreen(),
    const BookingsScreen(),
    // const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.agriculture_outlined),
            selectedIcon: Icon(Icons.agriculture),
            label: 'Farms',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Bookings',
          ),
          // NavigationDestination(
          //   icon: Icon(Icons.settings_outlined),
          //   selectedIcon: Icon(Icons.settings),
          //   label: 'Settings',
          // ),
        ],
      ),
    );
  }
}
