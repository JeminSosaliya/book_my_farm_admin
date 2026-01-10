import 'dart:developer';

import 'package:book_my_farm_admin/firebase.dart';
import 'package:book_my_farm_admin/screens/login_screen.dart';
import 'package:book_my_farm_admin/screens/splash_screen.dart';
import 'package:book_my_farm_admin/services/config_service.dart';
import 'package:book_my_farm_admin/services/auth_error_handler.dart';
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

String baseUrlGlobal = "";

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (message.notification != null) {
    log(
      'Handling a background message: ${message.notification!.title} - ${message.notification!.body}',
    );
    await Firebase.initializeApp();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ConfigService.getBaseUrl()
      .then((String? url) {
        if (url != null && url.isNotEmpty) {
          baseUrlGlobal = url;
          log('Base URL from Firestore: $baseUrlGlobal');
        } else {
          baseUrlGlobal = 'https://farmhouseapi-2ktx.onrender.com';
          log('Using default Base URL: $baseUrlGlobal');
        }
      })
      .catchError((dynamic error) {
        baseUrlGlobal = 'https://farmhouseapi-2ktx.onrender.com';
        log(
          'Error fetching Base URL, using default: $baseUrlGlobal. Error: $error',
        );
      });
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (BuildContext _) => AuthProvider()),
        ChangeNotifierProvider(
          create: (BuildContext _) => BannerProvider(AuthProvider()),
        ),
        ChangeNotifierProvider(create: (BuildContext _) => BookingProvider()),
        ChangeNotifierProvider(
          create: (BuildContext _) => BookingStatusProvider(BookingProvider()),
        ),
        ChangeNotifierProvider(create: (BuildContext _) => FarmProvider()),
        ChangeNotifierProvider(
          create: (BuildContext _) => NotificationProvider(),
        ),
        ChangeNotifierProvider(create: (BuildContext _) => AnalyticsProvider()),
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
        '/login': (BuildContext context) => const LoginScreen(),
        '/admin_dashboard': (BuildContext context) => const AdminDashboard(),
        '/banner_management':
            (BuildContext context) => const BannerManagementScreen(),
      },
      builder: (BuildContext context, Widget? child) {
        // Initialize AuthErrorHandler with app context
        AuthErrorHandler.initialize(context);
        return child ?? const SizedBox.shrink();
      },
    );
  }
}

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
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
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
        ],
      ),
    );
  }
}
