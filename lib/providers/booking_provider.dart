import 'package:book_my_farm_admin/models/booking.dart';
import 'package:book_my_farm_admin/utils/constants.dart';
import 'package:book_my_farm_admin/utils/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';

class BookingProvider with ChangeNotifier {
  bool _isLoading = false;
  List<Booking> _bookings = [];
  Map<String, dynamic>? _filters;
  bool _disposed = false;

  BookingProvider() {
    _initToken();
  }

  Future<void> _initToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');
    if (token != null) {
      DioClient.setAuthToken(token);
    }
  }

  List<Booking> get bookings => List.unmodifiable(_bookings);

  Map<String, dynamic>? get filters => _filters;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> fetchBookings({
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
    double? minPrice,
    double? maxPrice,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (_isLoading) return;

    try {
      _isLoading = true;
      _safeNotifyListeners();

      final Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (status != null && status != 'All') 'status': status.toLowerCase(),
        if (search != null && search.isNotEmpty) 'search': search,
        if (minPrice != null) 'minPrice': minPrice.toString(),
        if (maxPrice != null) 'maxPrice': maxPrice.toString(),
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
      };

      final Response response = await DioClient.instance.get(
        ApiConfig.BOOKINGS_ENDPOINT,
        queryParameters: queryParams,
      );
      log("Fetch Bookings Url: ${ApiConfig.BOOKINGS_ENDPOINT}");
      log("Fetch Bookings Query Params: $queryParams");
      log("Fetch Bookings Response: ${response.data}");
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final List<dynamic> bookingsData = data['bookings'];

        _bookings =
            bookingsData
                .map((dynamic booking) => Booking.fromJson(booking))
                .toList();
        _filters = data['filters'];
      } else {
        throw Exception('Failed to fetch bookings');
      }
    } catch (e) {
      log('Error fetching bookings: $e');
      rethrow;
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  /// Reset provider state on logout
  void resetState() {
    _bookings = [];
    _filters = null;
    _isLoading = false;
    _safeNotifyListeners();
  }
}
