// lib/services/appointment_service.dart

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../config/api_endpoints.dart';
import '../models/appointment_model.dart';
import 'auth_service.dart';

class AppointmentService {
  final Dio _dio;
  final AuthService _authService;

  AppointmentService()
      : _dio = Dio(BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout:
              const Duration(milliseconds: AppConfig.connectionTimeout),
          receiveTimeout:
              const Duration(milliseconds: AppConfig.receiveTimeout),
        )),
        _authService = AuthService();

  // Get all appointments (filtered by role)
  Future<List<AppointmentModel>> getAppointments({
    String? status,
    DateTime? date,
    int? doctorId,
    int? patientId,
  }) async {
    try {
      final token = await _authService.getToken();
      final queryParams = <String, dynamic>{};

      if (status != null) queryParams['status'] = status;
      if (date != null) queryParams['date'] = _formatDate(date);
      if (doctorId != null) queryParams['doctor_id'] = doctorId;
      if (patientId != null) queryParams['patient_id'] = patientId;

      final response = await _dio.get(
        ApiEndpoints.appointments,
        queryParameters: queryParams,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((json) => AppointmentModel.fromJson(json)).toList();
      }

      return [];
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // Get single appointment
  Future<AppointmentModel> getAppointment(int id) async {
    try {
      final token = await _authService.getToken();

      final response = await _dio.get(
        ApiEndpoints.appointment(id),
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        return AppointmentModel.fromJson(
            response.data['data'] ?? response.data);
      }

      throw Exception('Failed to load appointment');
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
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
    try {
      final token = await _authService.getToken();
      final user = await _authService.getCurrentUser();
    final userId = user?.id;

      final response = await _dio.post(
        ApiEndpoints.appointments,
        data: {
          "patient_id": userId,
          'doctor_id': doctorId,
          'appointment_date': appointmentDate.toIso8601String(),
          'appointment_type': appointmentType,
          'symptoms': symptoms,
          'reason_for_visit': reasonForVisit,
          'priority': priority,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json'
          },
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Appointment booked successfully!',
          'appointment':
              AppointmentModel.fromJson(response.data['data'] ?? response.data),
        };
      }

      return {
        'success': false,
        'message': 'Booking failed',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  // Cancel appointment
  Future<Map<String, dynamic>> cancelAppointment(int id, String reason) async {
    try {
      final token = await _authService.getToken();

      final response = await _dio.post(
        ApiEndpoints.cancelAppointment(id),
        data: {'reason': reason},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Appointment cancelled successfully!',
        };
      }

      return {
        'success': false,
        'message': 'Cancellation failed',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  // Get available time slots
  Future<List<Map<String, dynamic>>> getAvailableSlots({
    required int doctorId,
    required DateTime date,
  }) async {
    try {
      final token = await _authService.getToken();

      final response = await _dio.get(
        ApiEndpoints.availableSlots,
        queryParameters: {
          'doctor_id': doctorId,
          'date': _formatDate(date),
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((item) => Map<String, dynamic>.from(item)).toList();
      }

      return [];
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _handleError(DioException e) {
    if (e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map && data['message'] != null) {
        return data['message'];
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
