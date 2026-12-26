// lib/providers/queue_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class QueueProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Map<String, dynamic>> _queue = [];
  List<Map<String, dynamic>> _waitingPatients = [];
  List<Map<String, dynamic>> _calledPatients = [];
  List<Map<String, dynamic>> _inConsultation = [];
  bool _isLoading = false;
  String? _error;
  final int _selectedDoctorId = 0;

  List<Map<String, dynamic>> get queue => _queue;
  List<Map<String, dynamic>> get waitingPatients => _waitingPatients;
  List<Map<String, dynamic>> get calledPatients => _calledPatients;
  List<Map<String, dynamic>> get inConsultation => _inConsultation;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load queue
  Future<void> loadQueue({int? doctorId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _queue = await _api.getQueue(doctorId: doctorId);
      _categorizeQueue();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void _categorizeQueue() {
    _waitingPatients = _queue
        .where((a) => a['status'] == 'waiting' || a['status'] == 'checked_in')
        .toList();
    _calledPatients = _queue.where((a) => a['status'] == 'called').toList();
    _inConsultation =
        _queue.where((a) => a['status'] == 'in_consultation').toList();
  }

  // Call next patient
  Future<Map<String, dynamic>> callNext(int doctorId) async {
    try {
      final result = await _api.callNextPatient(doctorId);
      if (result['success'] == true) {
        await loadQueue(doctorId: doctorId);
      }
      return result;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Call specific patient
  Future<Map<String, dynamic>> callPatient(int appointmentId) async {
    try {
      final result = await _api.callPatient(appointmentId);
      if (result['success'] == true) {
        await loadQueue();
      }
      return result;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Start consultation
  Future<Map<String, dynamic>> startConsultation(int appointmentId) async {
    try {
      final result = await _api.startConsultation(appointmentId);
      if (result['success'] == true) {
        await loadQueue();
      }
      return result;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Complete consultation
  Future<Map<String, dynamic>> completeConsultation({
    required int appointmentId,
    required String diagnosis,
    String? notes,
  }) async {
    try {
      final result = await _api.completeConsultation(
        appointmentId: appointmentId,
        diagnosis: diagnosis,
        notes: notes,
      );
      if (result['success'] == true) {
        await loadQueue();
      }
      return result;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Send to pharmacy
  Future<Map<String, dynamic>> sendToPharmacy(int appointmentId) async {
    try {
      final result = await _api.sendToPharmacy(appointmentId);
      if (result['success'] == true) {
        await loadQueue();
      }
      return result;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Send to lab
  Future<Map<String, dynamic>> sendToLab({
    required int appointmentId,
    required String testType,
    String? instructions,
  }) async {
    try {
      final result = await _api.sendToLab(
        appointmentId: appointmentId,
        testType: testType,
        instructions: instructions,
      );
      if (result['success'] == true) {
        await loadQueue();
      }
      return result;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Get stats
  Map<String, int> get stats => {
        'total': _queue.length,
        'waiting': _waitingPatients.length,
        'called': _calledPatients.length,
        'consulting': _inConsultation.length,
      };

  // Clear queue
  void clearQueue() {
    _queue = [];
    _waitingPatients = [];
    _calledPatients = [];
    _inConsultation = [];
    notifyListeners();
  }

  // Search
  List<Map<String, dynamic>> search(String query) {
    if (query.isEmpty) return _queue;
    final q = query.toLowerCase();
    return _queue.where((a) {
      final name = (a['patient']?['name'] ?? '').toString().toLowerCase();
      final ticket = (a['ticket_number'] ?? '').toString().toLowerCase();
      return name.contains(q) || ticket.contains(q);
    }).toList();
  }
}
