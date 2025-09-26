import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:developer';
import '../models/user.dart';
import '../utils/constants.dart';
import '../utils/dio_client.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoading = false;
  User? _user;
  String? _token;
  Map<String, dynamic>? _userData;

  bool get isLoading => _isLoading;

  bool get isAuthenticated => _token != null;

  User? get user => _user;

  String? get token => _token;

  Map<String, dynamic>? get userData => _userData;

  // Initialize shared preferences
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // Method to load saved auth state
  Future<void> loadAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_tokenKey);
    final savedUserJson = prefs.getString(_userKey);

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
    final prefs = await SharedPreferences.getInstance();
    if (_token != null && _userData != null) {
      await prefs.setString(_tokenKey, _token!);
      await prefs.setString(_userKey, json.encode(_userData));
    }
  }

  // Method to clear auth state
  Future<void> _clearAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<void> login(String email, String password,BuildContext context) async {
    log('Login called with email: $email');
    try {
      _isLoading = true;
      notifyListeners();

      log('Attempting login for email: $email');
      final response = await DioClient.instance.post(
        ApiConfig.LOGIN_ENDPOINT,
        data: {'username': email, 'password': password},
      );

      log('Login API Response: ${response.data}');
      final data = response.data;

      if (data != null && data != "Not Found\n" ) {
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

        _isLoading = false;
        notifyListeners();
      }else{
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Login failed, Please try again later."), backgroundColor: Colors.red),
        );
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login failed, Please try again later."), backgroundColor: Colors.red),
      );
      _isLoading = false;
      notifyListeners();
      log('Error in login: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _clearAuthState();
    _token = null;
    _userData = null;
    _user = null;
    DioClient.setAuthToken('');

    _isLoading = false;
    notifyListeners();
  }

  Future<void> resetPassword(String email) async {
    try {
      _isLoading = true;
      notifyListeners();

      await DioClient.instance.post(
        '/auth/reset-password',
        data: {'email': email},
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
