import 'dart:async';
import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../providers/booking_provider.dart';

class BookingStatusProvider with ChangeNotifier {
  final BookingProvider _bookingProvider;
  Timer? _statusUpdateTimer;

  List<Booking> _todayBookings = [];
  List<Booking> _upcomingBookings = [];
  List<Booking> _pastBookings = [];
  List<Booking> _cancelledBookings = [];

  List<Booking> get todayBookings => _todayBookings;
  List<Booking> get upcomingBookings => _upcomingBookings;
  List<Booking> get pastBookings => _pastBookings;
  List<Booking> get cancelledBookings => _cancelledBookings;

  BookingStatusProvider(this._bookingProvider) {
    // Initialize with current status
    _updateBookingStatuses();

    // Set up periodic updates (every minute)
    _statusUpdateTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _updateBookingStatuses();
    });
  }

  bool _isBookedToday(DateTime bookingDate) {
    final now = DateTime.now();
    return bookingDate.year == now.year &&
        bookingDate.month == now.month &&
        bookingDate.day == now.day;
  }

  Future<void> _updateBookingStatuses() async {
    try {
      await _bookingProvider.fetchBookings();
      final allBookings = _bookingProvider.bookings;

      // Update today's bookings (booked today)
      _todayBookings =
          allBookings
              .where((booking) => _isBookedToday(booking.bookingDatetime))
              .toList();

      // Update upcoming bookings
      _upcomingBookings =
          allBookings.where((booking) => booking.isUpcoming()).toList();

      // Update past bookings
      _pastBookings = allBookings.where((booking) => booking.isPast()).toList();

      // Update cancelled bookings
      _cancelledBookings =
          allBookings
              .where((booking) => booking.status.toLowerCase() == 'cancelled')
              .toList();

      notifyListeners();
    } catch (e) {
      debugPrint('Error updating booking statuses: $e');
    }
  }

  Future<void> refreshStatuses() async {
    await _updateBookingStatuses();
  }

  @override
  void dispose() {
    _statusUpdateTimer?.cancel();
    super.dispose();
  }
}
