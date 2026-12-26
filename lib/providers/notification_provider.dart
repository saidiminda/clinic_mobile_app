// lib/providers/notification_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class NotificationProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Map<String, dynamic>> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load notifications
  Future<void> loadNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notifications = await _api.getNotifications();
      _updateUnreadCount();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void _updateUnreadCount() {
    _unreadCount = _notifications.where((n) => n['is_read'] != true).length;
  }

  // Mark as read
  Future<void> markAsRead(int id) async {
    try {
      final index = _notifications.indexWhere((n) => n['id'] == id);
      if (index >= 0) {
        _notifications[index]['is_read'] = true;
        _updateUnreadCount();
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
    }
  }

  // Mark all as read
  Future<void> markAllAsRead() async {
    try {
      for (var n in _notifications) {
        n['is_read'] = true;
      }
      _unreadCount = 0;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  // Clear
  void clear() {
    _notifications = [];
    _unreadCount = 0;
    notifyListeners();
  }
}
