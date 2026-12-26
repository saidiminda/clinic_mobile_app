// lib/config/app_config.dart

class AppConfig {
  // API Configuration
  static const String baseUrl = 'https://clinic.mindasft.com/api';
  static const String storageUrl = 'https://clinic.mindasft.com/storage';
  
  // App Info
  static const String appName = 'Clinic App';
  static const String appVersion = '2.0.0';
  
  // Timeouts
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
  
  // Pagination
  static const int defaultPageSize = 20;
  
  // User Roles
  static const String rolePatient = 'patient';
  static const String roleDoctor = 'doctor';
  static const String rolePharmacist = 'pharmacist';
  static const String roleLabTechnician = 'lab_technician';
  static const String roleReceptionist = 'receptionist';
  static const String roleClinicAdmin = 'clinic_admin';
  static const String roleSuperAdmin = 'super_admin';
}