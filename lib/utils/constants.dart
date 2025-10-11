import 'package:book_my_farm_admin/main.dart';

class ApiConfig {
  static late String _rootUrl;
  static const String _adminPath = 'admin';

  static String get BASE_URL {
    if (!baseUrlGlobal.endsWith('/')) {
      _rootUrl = "$_rootUrl/";
    }
    return "$baseUrlGlobal$_adminPath";
  }

  // API Endpoints
  static const String LOGIN_ENDPOINT = '/auth/login';
  static const String FARMS_ENDPOINT = '/farm-houses';
  static const String BOOKINGS_ENDPOINT = '/bookings';
  static const String BANNERS_ENDPOINT = '/banners';
  static const String NOTIFICATIONS_ENDPOINT = '/notifications';
  static const String FCM_TOKEN = '/users/fcm-token';

  // API Timeouts
  static const int CONNECTION_TIMEOUT = 30000; // 30 seconds
  static const int RECEIVE_TIMEOUT = 30000; // 30 seconds
}