import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/banner_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/booking_status_provider.dart';
import '../providers/farm_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/analytics_provider.dart';

/// Centralized authentication error handler
/// Detects auth errors and performs complete logout with navigation
class AuthErrorHandler {
  static bool _isLoggingOut = false;
  static BuildContext? _appContext;

  /// Initialize the handler with app context
  static void initialize(BuildContext context) {
    _appContext = context;
  }

  /// Check if response indicates an authentication error
  static bool isAuthError(int? statusCode, dynamic responseData) {
    // Check HTTP 401 status
    if (statusCode == 401) {
      log('🚨 Auth error detected: HTTP 401 Unauthorized');
      return true;
    }

    // Check response body for auth error messages
    if (responseData != null && responseData is Map<String, dynamic>) {
      final bool? success = responseData['success'];
      final String? error = responseData['error']?.toString().toLowerCase();
      final String? details = responseData['details']?.toString().toLowerCase();
      final String? message = responseData['message']?.toString().toLowerCase();

      // Check if success is false AND contains auth-related error messages
      if (success == false) {
        final List<String> authErrorPhrases = [
          'please authenticate',
          'jwt expired',
          'token expired',
          'jwt malformed',
          'invalid token',
          'authentication failed',
          'unauthorized',
          'not authenticated',
          'session expired',
          'token invalid',
          'Access denied. No token provided.',
        ];

        for (final phrase in authErrorPhrases) {
          if (error?.contains(phrase) == true ||
              details?.contains(phrase) == true ||
              message?.contains(phrase) == true) {
            log('🚨 Auth error detected in response: $phrase');
            return true;
          }
        }
      }
    }

    return false;
  }

  /// Handle authentication error by clearing all data and navigating to login
  static Future<void> handleAuthError([BuildContext? context]) async {
    // Prevent duplicate logout runs
    if (_isLoggingOut) {
      log('⚠️ Logout already in progress, skipping duplicate call');
      return;
    }

    _isLoggingOut = true;
    log('🔐 Starting centralized logout process...');

    try {
      final BuildContext? ctx = context ?? _appContext;
      
      if (ctx == null) {
        log('❌ No context available for logout');
        _isLoggingOut = false;
        return;
      }

      // Step 1: Clear all provider states
      try {
        // Clear AuthProvider (includes SharedPreferences clearing)
        final authProvider = ctx.read<AuthProvider>();
        await authProvider.logout();
        log('✅ AuthProvider cleared');
      } catch (e) {
        log('⚠️ Error clearing AuthProvider: $e');
      }

      // Step 2: Reset all other providers to initial state
      try {
        ctx.read<BannerProvider>().resetState();
        log('✅ BannerProvider reset');
      } catch (e) {
        log('⚠️ Error resetting BannerProvider: $e');
      }

      try {
        ctx.read<BookingProvider>().resetState();
        log('✅ BookingProvider reset');
      } catch (e) {
        log('⚠️ Error resetting BookingProvider: $e');
      }

      try {
        ctx.read<BookingStatusProvider>().resetState();
        log('✅ BookingStatusProvider reset');
      } catch (e) {
        log('⚠️ Error resetting BookingStatusProvider: $e');
      }

      try {
        ctx.read<FarmProvider>().resetState();
        log('✅ FarmProvider reset');
      } catch (e) {
        log('⚠️ Error resetting FarmProvider: $e');
      }

      try {
        ctx.read<NotificationProvider>().resetState();
        log('✅ NotificationProvider reset');
      } catch (e) {
        log('⚠️ Error resetting NotificationProvider: $e');
      }

      try {
        ctx.read<AnalyticsProvider>().resetState();
        log('✅ AnalyticsProvider reset');
      } catch (e) {
        log('⚠️ Error resetting AnalyticsProvider: $e');
      }

      // Step 3: Navigate to login screen and clear navigation stack
      if (ctx.mounted) {
        Navigator.of(ctx).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
        log('✅ Navigated to login screen');

        // Show user-friendly message
        Future.delayed(const Duration(milliseconds: 500), () {
          if (ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              const SnackBar(
                content: Text('Session expired. Please login again.'),
                backgroundColor: Colors.orange,
                duration: Duration(seconds: 3),
              ),
            );
          }
        });
      }

      log('✅ Centralized logout completed successfully');
    } catch (e, stackTrace) {
      log('❌ Error during logout process: $e');
      log('Stack trace: $stackTrace');
    } finally {
      // Reset flag after a short delay to allow for any pending operations
      Future.delayed(const Duration(seconds: 2), () {
        _isLoggingOut = false;
      });
    }
  }

  /// Reset the logout flag (useful for testing)
  static void resetLogoutFlag() {
    _isLoggingOut = false;
  }
}

