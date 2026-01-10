import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../utils/dio_client.dart';
import '../utils/constants.dart';
import 'dart:developer';

class AnalyticsProvider with ChangeNotifier {
  bool _isLoading = false;
  Map<String, dynamic> _dashboardData = {};
  String? _error;

  bool get isLoading => _isLoading;

  Map<String, dynamic> get dashboardData => _dashboardData;

  String? get error => _error;

  Future<String?> fetchDashboardAnalytics() async {
    try {
      _isLoading = true;
      notifyListeners();

      final Response response = await DioClient.instance.get(
        '${ApiConfig.BASE_URL}/analytics/dashboard',
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        _dashboardData = response.data['data'];
        _error = null;
        return "Success";
      } else {
        if (response.data.containsKey("error") &&
            response.data["error"].toString().toLowerCase().contains(
              "please authenticate",
            )) {
          return "Please authenticate";
        } else {
          log('Failed to fetch analytics data: ${response.data['message']}');
          _error = 'Failed to fetch analytics data';
          return "Failed";
        }
      }
    } catch (e) {
      log('Error fetching dashboard analytics: $e');
      _error = e.toString();
      return "Error";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset provider state on logout
  void resetState() {
    _dashboardData = {};
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
