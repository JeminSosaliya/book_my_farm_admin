import 'dart:async';
import 'package:book_my_farm_admin/models/booking.dart';
import 'package:book_my_farm_admin/providers/booking_provider.dart';
import 'package:flutter/material.dart';

class BookingStatusProvider with ChangeNotifier {
  final BookingProvider _bookingProvider;
  Timer? _statusUpdateTimer;
  List<Booking> _todayBookings = [];

  List<Booking> get todayBookings => _todayBookings;

  BookingStatusProvider(this._bookingProvider) {
    _updateBookingStatuses();
    _statusUpdateTimer = Timer.periodic(const Duration(minutes: 1), (Timer _) {
      _updateBookingStatuses();
    });
  }

  bool _isBookedToday(DateTime bookingDate) {
    final DateTime now = DateTime.now();
    return bookingDate.year == now.year &&
        bookingDate.month == now.month &&
        bookingDate.day == now.day;
  }

  Future<void> _updateBookingStatuses() async {
    try {
      await _bookingProvider.fetchBookings();
      final List<Booking> allBookings = _bookingProvider.bookings;
      _todayBookings =
          allBookings
              .where(
                (Booking booking) => _isBookedToday(booking.bookingDatetime),
              )
              .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating booking statuses: $e');
    }
  }

  Future<void> refreshStatuses() async {
    await _updateBookingStatuses();
  }

  /// Reset provider state on logout
  void resetState() {
    _statusUpdateTimer?.cancel();
    _todayBookings = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _statusUpdateTimer?.cancel();
    super.dispose();
  }
}
