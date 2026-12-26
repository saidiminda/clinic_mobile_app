// lib/providers/appointment_provider.dart

import 'package:flutter/material.dart';
import '../models/appointment_model.dart';
import '../services/appointment_service.dart';

class AppointmentProvider extends ChangeNotifier {
  final AppointmentService _service = AppointmentService();

  List<AppointmentModel> _appointments = [];
  bool _isLoading = false;
  String? _error;

  List<AppointmentModel> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load appointments
  Future<void> loadAppointments({
    String? status,
    DateTime? date,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _appointments = await _service.getAppointments(
        status: status,
        date: date,
      );
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Book appointment
  Future<Map<String, dynamic>> bookAppointment({
    required int doctorId,
    required DateTime appointmentDate,
    required String appointmentType,
    String? symptoms,
    String? reasonForVisit,
    String priority = 'normal',
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _service.bookAppointment(
        doctorId: doctorId,
        appointmentDate: appointmentDate,
        appointmentType: appointmentType,
        symptoms: symptoms,
        reasonForVisit: reasonForVisit,
        priority: priority,
      );

      if (result['success']) {
        await loadAppointments();
      }

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': 'Booking failed: $e',
      };
    }
  }

  // Cancel appointment
  Future<Map<String, dynamic>> cancelAppointment(int id, String reason) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _service.cancelAppointment(id, reason);

      if (result['success']) {
        await loadAppointments();
      }

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': 'Cancellation failed: $e',
      };
    }
  }

  // Filter appointments
  List<AppointmentModel> getByStatus(String status) {
    return _appointments.where((a) => a.status == status).toList();
  }

  List<AppointmentModel> get upcoming {
    return _appointments
        .where((a) =>
            a.status == 'scheduled' ||
            a.status == 'waiting' ||
            a.status == 'called')
        .toList();
  }

  List<AppointmentModel> get completed {
    return _appointments.where((a) => a.status == 'completed').toList();
  }
}
