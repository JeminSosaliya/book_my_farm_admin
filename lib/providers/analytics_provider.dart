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

  Future<void> fetchDashboardAnalytics() async {
    try {
      _isLoading = true;
      notifyListeners();

      final Response response = await DioClient.instance.get(
        '${ApiConfig.BASE_URL}/analytics/dashboard',
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        _dashboardData = response.data['data'];
        _error = null;
      } else {
        _error = 'Failed to fetch analytics data';
      }
    } catch (e) {
      log('Error fetching dashboard analytics: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
