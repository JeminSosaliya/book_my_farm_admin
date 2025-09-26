import 'package:cloud_firestore/cloud_firestore.dart';

class ApiConfig {
  // Base URLs
  // static const String PRODUCTION_BASE_URL =
  //     'https://farmhouseapi-1.onrender.com/admin';
  //
  // // Current active URL - Change this to switch between environments
  // static const String BASE_URL = PRODUCTION_BASE_URL;
  static late String _rootUrl;
  static const String _adminPath = 'admin';

  static Future<void> init() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('configs')
          .doc('api')
          .get();

      if (snapshot.exists && snapshot.data() != null) {
        _rootUrl = snapshot['admin_base_url'];
      } else {
        throw Exception("Firestore config missing: base_url not found");
      }
    } catch (e) {
      print("❌ Error fetching BASE_URL from Firestore: $e");
      rethrow;
    }
  }

  static String get BASE_URL {
    if (!_rootUrl.endsWith('/')) {
      _rootUrl = "$_rootUrl/";
    }
    return "$_rootUrl$_adminPath";
  }

  // API Endpoints
  static const String LOGIN_ENDPOINT = '/auth/login';
  static const String FARMS_ENDPOINT = '/farm-houses';
  static const String BOOKINGS_ENDPOINT = '/bookings';
  static const String BANNERS_ENDPOINT = '/banners';
  static const String NOTIFICATIONS_ENDPOINT = '/notifications';

  // API Timeouts
  static const int CONNECTION_TIMEOUT = 30000; // 30 seconds
  static const int RECEIVE_TIMEOUT = 30000; // 30 seconds
}

class AppConstants {
  // Shared Preferences Keys
  static const String AUTH_TOKEN_KEY = 'auth_token';
  static const String USER_DATA_KEY = 'user_data';

  // Asset Paths
  static const String LOGO_PATH = 'assets/images/logo.png';
  static const String DEFAULT_FARM_IMAGE = 'assets/images/default_farm.png';

  // Pagination
  static const int ITEMS_PER_PAGE = 10;

  // Date Formats
  static const String DATE_FORMAT = 'yyyy-MM-dd';
  static const String TIME_FORMAT = 'HH:mm';
  static const String DATETIME_FORMAT = 'yyyy-MM-dd HH:mm';
}

class ValidationConstants {
  static const int MIN_PASSWORD_LENGTH = 6;
  static const int MAX_FARM_IMAGES = 10;
  static const double MAX_IMAGE_SIZE = 2 * 1024 * 1024; // 2MB
  static const double MAX_VIDEO_SIZE = 10 * 1024 * 1024; // 10MB
}

// class ApiConstants {
//   static const String publicBaseUrl = 'https://farmhouseapi.onrender.com';

//   // Public API endpoints that don't require authentication
//   static const String getFarms = '$publicBaseUrl/farm-houses';
// }
