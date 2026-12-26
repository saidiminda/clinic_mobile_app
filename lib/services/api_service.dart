// lib/services/api_service.dart

import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../config/api_endpoints.dart';
import 'auth_service.dart';

class ApiService {
  final Dio _dio;
  final AuthService _authService;

  ApiService()
      : _dio = Dio(BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout:
              const Duration(milliseconds: AppConfig.connectionTimeout),
          receiveTimeout:
              const Duration(milliseconds: AppConfig.receiveTimeout),
        )),
        _authService = AuthService();

  Future<Options> _getAuthOptions() async {
    final token = await _authService.getToken();
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // ==================== DOCTORS ====================
  Future<List<Map<String, dynamic>>> getDoctors() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.doctors,
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load doctors: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getAvailableSlots({
    required int doctorId,
    required DateTime date,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.availableSlots,
        queryParameters: {
          'doctor_id': doctorId,
          'date':
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        },
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load slots: $e');
    }
  }

  // ==================== DASHBOARD ====================
  Future<Map<String, dynamic>> getDoctorDashboard() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.doctorDashboard,
        options: await _getAuthOptions(),
      );
      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      throw Exception('Failed to load dashboard: $e');
    }
  }

  Future<Map<String, dynamic>> getPharmacistDashboard() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.pharmacistDashboard,
        options: await _getAuthOptions(),
      );
      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      throw Exception('Failed to load dashboard: $e');
    }
  }

  Future<Map<String, dynamic>> getLabDashboard() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.labDashboard,
        options: await _getAuthOptions(),
      );
      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      throw Exception('Failed to load dashboard: $e');
    }
  }

  Future<Map<String, dynamic>> getReceptionDashboard() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.receptionDashboard,
        options: await _getAuthOptions(),
      );
      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      throw Exception('Failed to load dashboard: $e');
    }
  }

  // ==================== QUEUE ====================
  Future<List<Map<String, dynamic>>> getQueue({int? doctorId}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.queue,
        queryParameters: doctorId != null ? {'doctor_id': doctorId} : null,
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load queue: $e');
    }
  }

  Future<Map<String, dynamic>> callNextPatient(int doctorId) async {
    final response = await _dio.post(
      ApiEndpoints.callNext,
      data: {'doctor_id': doctorId},
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> callPatient(int appointmentId) async {
    final response = await _dio.post(
      ApiEndpoints.callPatient,
      data: {'appointment_id': appointmentId},
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> startConsultation(int appointmentId) async {
    final response = await _dio.post(
      ApiEndpoints.startConsultation,
      data: {'appointment_id': appointmentId},
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> completeConsultation({
    required int appointmentId,
    required String diagnosis,
    String? notes,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.completeConsultation,
      data: {
        'appointment_id': appointmentId,
        'diagnosis': diagnosis,
        'notes': notes,
      },
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> sendToPharmacy(int appointmentId) async {
    final response = await _dio.post(
      ApiEndpoints.sendToPharmacy,
      data: {'appointment_id': appointmentId},
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> sendToLab({
    required int appointmentId,
    required String testType,
    String? instructions,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.sendToLab,
      data: {
        'appointment_id': appointmentId,
        'test_type': testType,
        'test_instructions': instructions,
      },
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  // ==================== CONSULTATIONS ====================
  Future<List<Map<String, dynamic>>> getConsultations() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.consultations,
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load consultations: $e');
    }
  }

  Future<Map<String, dynamic>> saveConsultation({
    required int appointmentId,
    required String symptoms,
    required String diagnosis,
    String? notes,
    List<Map<String, dynamic>>? prescriptions,
  }) async {
    final response = await _dio.post(
      '${ApiEndpoints.consultations}/$appointmentId',
      data: {
        'symptoms': symptoms,
        'diagnosis': diagnosis,
        'notes': notes,
        'prescriptions': prescriptions,
      },
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  // ==================== PRESCRIPTIONS ====================
  Future<List<Map<String, dynamic>>> getPrescriptions({String? status}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.prescriptions,
        queryParameters: status != null ? {'status': status} : null,
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load prescriptions: $e');
    }
  }

  // ==================== PHARMACY ====================
  Future<Map<String, dynamic>> getPendingDispensing() async {
    try {
      final response = await _dio.get(
        '${ApiEndpoints.dispense}/pending',
        options: await _getAuthOptions(),
      );
      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      throw Exception('Failed to load pending: $e');
    }
  }

  Future<Map<String, dynamic>> dispenseMedication({
    required int appointmentId,
    required List<Map<String, dynamic>> items,
    String? notes,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.dispense,
      data: {
        'appointment_id': appointmentId,
        'items': items,
        'notes': notes,
      },
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<List<Map<String, dynamic>>> getProducts({String? search}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.products,
        queryParameters: search != null ? {'search': search} : null,
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  Future<Map<String, dynamic>> receiveStock({
    required int productId,
    required String batchNumber,
    required double quantity,
    required double purchasePrice,
    required double sellingPrice,
    required String expiryDate,
    int? supplierId,
    String? notes,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.receiveStock,
      data: {
        'product_id': productId,
        'batch_number': batchNumber,
        'quantity': quantity,
        'base_purchase_price': purchasePrice,
        'base_selling_price': sellingPrice,
        'expiry_date': expiryDate,
        'supplier_id': supplierId,
        'notes': notes,
      },
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  // ==================== LAB ====================
  Future<List<Map<String, dynamic>>> getLabTests({String? status}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.labTests,
        queryParameters: status != null ? {'status': status} : null,
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load lab tests: $e');
    }
  }

  Future<Map<String, dynamic>> saveTestResults({
    required int appointmentId,
    required String testType,
    required String results,
    String? notes,
    bool isAbnormal = false,
    List<Map<String, dynamic>>? parameters,
  }) async {
    final response = await _dio.post(
      '${ApiEndpoints.labTests}/$appointmentId',
      data: {
        'test_type': testType,
        'results': results,
        'notes': notes,
        'is_abnormal': isAbnormal,
        'parameters': parameters,
      },
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  // ==================== PATIENTS ====================
  Future<List<Map<String, dynamic>>> getPatients({String? search}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.patients,
        queryParameters: search != null ? {'search': search} : null,
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load patients: $e');
    }
  }

  Future<Map<String, dynamic>> registerPatient({
    required String name,
    required String phone,
    String? email,
    String? dateOfBirth,
    String? gender,
    String? address,
    String? bloodGroup,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.patients,
      data: {
        'name': name,
        'phone': phone,
        'email': email,
        'date_of_birth': dateOfBirth,
        'gender': gender,
        'address': address,
        'blood_group': bloodGroup,
      },
      options: await _getAuthOptions(),
    );
    return Map<String, dynamic>.from(response.data);
  }

  // ==================== NOTIFICATIONS ====================
  Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.notifications,
        options: await _getAuthOptions(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to load notifications: $e');
    }
  }
}
