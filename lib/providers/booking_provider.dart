import 'package:flutter/material.dart';
import 'dart:developer';
import '../models/booking.dart';
import '../utils/constants.dart';
import '../utils/dio_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookingProvider with ChangeNotifier {
  bool _isLoading = false;
  List<Booking> _bookings = [];
  Map<String, dynamic>? _filters;
  Map<String, dynamic>? _pagination;
  bool _disposed = false;

  BookingProvider() {
    _initToken();
  }

  Future<void> _initToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token != null) {
      DioClient.setAuthToken(token);
    }
  }

  bool get isLoading => _isLoading;
  List<Booking> get bookings => List.unmodifiable(_bookings);
  Map<String, dynamic>? get filters => _filters;
  Map<String, dynamic>? get pagination => _pagination;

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

      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (status != null && status != 'All') 'status': status.toLowerCase(),
        if (search != null && search.isNotEmpty) 'search': search,
        if (minPrice != null) 'minPrice': minPrice.toString(),
        if (maxPrice != null) 'maxPrice': maxPrice.toString(),
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
      };

      final response = await DioClient.instance.get(
        ApiConfig.BOOKINGS_ENDPOINT,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final List<dynamic> bookingsData = data['bookings'];

        _bookings =
            bookingsData.map((booking) => Booking.fromJson(booking)).toList();
        _filters = data['filters'];
        _pagination = data['pagination'];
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

  Future<void> updateBookingStatus(String bookingId, String status) async {
    try {
      final response = await DioClient.instance.patch(
        '${ApiConfig.BOOKINGS_ENDPOINT}/$bookingId/status',
        data: {'status': status.toLowerCase()},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update booking status');
      }

      final bookingIndex = _bookings.indexWhere((b) => b.id == bookingId);
      if (bookingIndex != -1) {
        final updatedBookings = List<Booking>.from(_bookings);
        updatedBookings[bookingIndex] = _bookings[bookingIndex].copyWith(
          status: status.toLowerCase(),
        );
        _bookings = updatedBookings;
        _safeNotifyListeners();
      }
    } catch (e) {
      log('Error updating booking status: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getBookingStats() async {
    if (_bookings.isEmpty) {
      return {'totalBookings': 0, 'totalRevenue': 0.0, 'totalIncome': 0.0};
    }

    return {
      'totalBookings': _bookings.length,
      'totalRevenue': _bookings.fold<double>(
        0,
        (sum, booking) => sum + (booking.payment?.totalAmount ?? 0.0),
      ),
      'totalIncome': _bookings.fold<double>(
        0,
        (sum, booking) => sum + (booking.payment?.advancePaid ?? 0.0),
      ),
    };
  }
}
