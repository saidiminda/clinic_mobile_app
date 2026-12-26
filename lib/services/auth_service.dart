// lib/services/auth_service.dart

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../config/api_endpoints.dart';
import '../models/user_model.dart';

class AuthService {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  AuthService()
      : _dio = Dio(BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout:
              const Duration(milliseconds: AppConfig.connectionTimeout),
          receiveTimeout:
              const Duration(milliseconds: AppConfig.receiveTimeout),
        )),
        _secureStorage = const FlutterSecureStorage();

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {
          'username': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // Save token
        await _secureStorage.write(
          key: 'auth_token',
          value: data['token'],
        );

        // Save user data
        await _secureStorage.write(
          key: 'user_data',
          value: jsonEncode(data['user']),
        );

        return {
          'success': true,
          'user': UserModel.fromJson(data['user']),
          'token': data['token'],
        };
      }

      return {
        'success': false,
        'message': 'Login failed',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  // Register
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'date_of_birth': dateOfBirth,
          'gender': gender,
          'address': address,
          'role': 'patient',
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Registration successful! Please login.',
        };
      }

      return {
        'success': false,
        'message': 'Registration failed',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  // Get current user
  Future<UserModel?> getCurrentUser() async {
    try {
      final userData = await _secureStorage.read(key: 'user_data');
      if (userData != null) {
        return UserModel.fromJson(jsonDecode(userData));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get token
  Future<String?> getToken() async {
    return await _secureStorage.read(key: 'auth_token');
  }

  // Check if logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Logout
  Future<void> logout() async {
    try {
      await _dio.post(
        ApiEndpoints.logout,
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await getToken()}',
          },
        ),
      );
    } catch (e) {
      // Ignore errors
    }

    await _secureStorage.deleteAll();
  }

  // Update profile
  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? address,
  }) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.profile,
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'address': address,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        // Update stored user data
        await _secureStorage.write(
          key: 'user_data',
          value: jsonEncode(response.data['user']),
        );

        return {
          'success': true,
          'user': UserModel.fromJson(response.data['user']),
        };
      }

      return {
        'success': false,
        'message': 'Update failed',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  // Change password
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      final response = await _dio.put(
        '${ApiEndpoints.profile}/password',
        data: {
          'current_password': currentPassword,
          'password': newPassword,
          'password_confirmation': newPasswordConfirmation,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Password changed successfully!',
        };
      }

      return {
        'success': false,
        'message': 'Password change failed',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  String _handleError(DioException e) {
    if (e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map) {
        if (data['message'] != null) {
          return _formatErrorMessage(data['message']);
        }
        if (data['errors'] != null) {
          final errors = data['errors'] as Map;
          if (errors.isEmpty) {
            return 'Something went wrong. Please try again.';
          }
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            return _formatErrorMessage(firstError);
          }
        }
      }
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet.';
      case DioExceptionType.connectionError:
        return 'Connection error. Please check your internet.';
      case DioExceptionType.badResponse:
        return 'Server error. Please try again.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  String _formatErrorMessage(dynamic message) {
    if (message is List) {
      return message.map((item) => item.toString()).join(', ');
    }
    return message.toString();
  }
}
