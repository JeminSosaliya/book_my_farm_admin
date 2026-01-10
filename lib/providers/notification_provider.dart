import 'package:book_my_farm_admin/models/notification.dart';
import 'package:book_my_farm_admin/utils/constants.dart';
import 'package:book_my_farm_admin/utils/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:developer';

class NotificationProvider with ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  static const int _itemsPerPage = 10;

  List<NotificationModel> get notifications => _notifications;

  bool get isLoading => _isLoading;

  String? get error => _error;

  int get unreadCount =>
      _notifications.where((NotificationModel n) => !n.isRead).length;

  bool get hasMorePages => _currentPage < _totalPages;

  Future<void> fetchNotifications({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _notifications = [];
    }
    if (_isLoading || (!refresh && _currentPage > _totalPages)) return;
    _isLoading = true;
    notifyListeners();
    try {
      final Response response = await DioClient.instance.get(
        '${ApiConfig.BASE_URL}${ApiConfig.NOTIFICATIONS_ENDPOINT}',
        queryParameters: {'page': _currentPage, 'limit': _itemsPerPage},
      );

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        final dynamic data = response.data['data'];
        final List<dynamic> notificationsData = data['notifications'];
        final dynamic pagination = data['pagination'];

        _totalPages = pagination['pages'];

        final List<NotificationModel> newNotifications =
            notificationsData.map((dynamic notif) {
              return NotificationModel(
                id: notif['_id'],
                title: notif['title'],
                message: notif['message'],
                timestamp: DateTime.parse(notif['createdAt']),
                type: notif['type'].toString().toLowerCase(),
                isRead: notif['isRead'],
                data: notif['data'],
              );
            }).toList();
        if (refresh) {
          _notifications = newNotifications;
        } else {
          _notifications.addAll(newNotifications);
        }
        _currentPage++;
        _error = null;
      } else {
        _error = 'Failed to fetch notifications';
      }
    } catch (e) {
      log('Error fetching notifications: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      final int index = _notifications.indexWhere(
        (NotificationModel n) => n.id == id,
      );
      if (index != -1) {
        _notifications[index] = NotificationModel(
          id: _notifications[index].id,
          title: _notifications[index].title,
          message: _notifications[index].message,
          timestamp: _notifications[index].timestamp,
          type: _notifications[index].type,
          isRead: true,
          data: _notifications[index].data,
        );
        notifyListeners();
      }
    } catch (e) {
      log('Error marking notification as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      _notifications =
          _notifications.map((NotificationModel notification) {
            return NotificationModel(
              id: notification.id,
              title: notification.title,
              message: notification.message,
              timestamp: notification.timestamp,
              type: notification.type,
              isRead: true,
              data: notification.data,
            );
          }).toList();
      notifyListeners();
    } catch (e) {
      log('Error marking all notifications as read: $e');
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      _notifications.removeWhere((NotificationModel n) => n.id == id);
      notifyListeners();
    } catch (e) {
      log('Error deleting notification: $e');
    }
  }

  /// Reset provider state on logout
  void resetState() {
    _notifications = [];
    _isLoading = false;
    _error = null;
    _currentPage = 1;
    _totalPages = 1;
    notifyListeners();
  }
}
