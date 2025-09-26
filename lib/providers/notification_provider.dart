import 'package:flutter/material.dart';
import '../models/notification.dart';
import '../utils/dio_client.dart';
import '../utils/constants.dart';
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
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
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
      final response = await DioClient.instance.get(
        '${ApiConfig.BASE_URL}${ApiConfig.NOTIFICATIONS_ENDPOINT}',
        queryParameters: {'page': _currentPage, 'limit': _itemsPerPage},
      );

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        final data = response.data['data'];
        final List<dynamic> notificationsData = data['notifications'];
        final pagination = data['pagination'];

        _totalPages = pagination['pages'];

        final newNotifications =
            notificationsData.map((notif) {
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
      // TODO: Implement API call to mark notification as read
      final index = _notifications.indexWhere((n) => n.id == id);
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
      // TODO: Implement API call to mark all notifications as read
      _notifications =
          _notifications.map((notification) {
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
      // TODO: Implement API call to delete notification
      _notifications.removeWhere((n) => n.id == id);
      notifyListeners();
    } catch (e) {
      log('Error deleting notification: $e');
    }
  }
}
