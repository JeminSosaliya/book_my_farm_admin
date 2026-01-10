import 'package:book_my_farm_admin/models/user.dart';
import 'package:book_my_farm_admin/utils/constants.dart';
import 'package:book_my_farm_admin/utils/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:developer';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  Map<String, dynamic>? _userData;

  bool get isAuthenticated => _token != null;

  String? get token => _token;

  // Initialize shared preferences
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // Method to load saved auth state
  Future<void> loadAuthState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? savedToken = prefs.getString(_tokenKey);
    final String? savedUserJson = prefs.getString(_userKey);

    if (savedToken != null && savedUserJson != null) {
      _token = savedToken;
      _userData = json.decode(savedUserJson);
      _user = User.fromJson(_userData!);
      DioClient.setAuthToken(savedToken);
      notifyListeners();
    }
  }

  // Method to save auth state
  Future<void> _saveAuthState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (_token != null && _userData != null) {
      await prefs.setString(_tokenKey, _token!);
      await prefs.setString(_userKey, json.encode(_userData));
    }
  }

  // Method to clear auth state
  Future<void> _clearAuthState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<void> login(
    String email,
    String password,
    BuildContext context,
  ) async {
    log('Login called with email: $email');
    try {
      notifyListeners();
      log('Attempting login for email: $email');
      final response = await DioClient.instance.post(
        ApiConfig.LOGIN_ENDPOINT,
        data: {'username': email, 'password': password},
      );
      log('Login API Response: ${response.data}');
      final dynamic data = response.data;
      if (data != null && data != "Not Found\n") {
        log('Login successful, processing data $data');
        _token = data['data']['token'];
        _userData = data['data']['admin'];
        // Create User object from userData
        _user = User.fromJson(_userData!);
        log('Logged in user: ${_user!.toJson()}');
        // Set token for API calls
        DioClient.setAuthToken(_token!);
        // Save auth state to SharedPreferences
        await _saveAuthState();
        notifyListeners();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Login failed, Please try again later."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Login failed, Please try again later."),
          backgroundColor: Colors.red,
        ),
      );
      notifyListeners();
      log('Error in login: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      log('🔐 AuthProvider logout called');
      notifyListeners();
      
      // Clear SharedPreferences
      await _clearAuthState();
      
      // Reset all in-memory state
      _token = null;
      _userData = null;
      _user = null;
      
      // Clear auth token from DioClient
      DioClient.setAuthToken('');
      
      log('✅ AuthProvider logout completed');
      notifyListeners();
    } catch (e) {
      log('❌ Error during AuthProvider logout: $e');
      // Still reset local state even if clearing fails
      _token = null;
      _userData = null;
      _user = null;
      DioClient.setAuthToken('');
      notifyListeners();
    }
  }

  Future<String?> getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    log('AuthService.getToken called. _prefs=$prefs');
    return prefs.getString(_tokenKey);
  }

  Future<void> updateFcmToken() async {
    final String? token = await getToken();
    if (token == null) throw Exception('Authentication token not found');
    log("Sending FCM token: $token");
    try {
      notifyListeners();
      final Response response = await DioClient.instance.put(
        ApiConfig.FCM_TOKEN,
        data: {'fcmToken': token},
      );
      log('FCM token API Response: ${response.data}');
    } catch (e) {
      notifyListeners();
      log('Error in login: $e');
      rethrow;
    }
  }
}
