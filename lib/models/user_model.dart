// lib/models/user_model.dart

class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String userType;
  final int? clinicId;
  final int? branchId;
  final String? employeeId;
  final String? licenseNumber;
  final String? specialty;
  final String? qualification;
  final int? yearsOfExperience;
  final bool isActive;
  final bool isOnline;
  final String? profilePhoto;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? bloodGroup;
  final String? address;
  final String? allergies;
  final String? medicalHistory;
  final String? emergencyContact;
  final String? emergencyPhone;
  final DateTime? lastLoginAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    required this.userType,
    this.clinicId,
    this.branchId,
    this.employeeId,
    this.licenseNumber,
    this.specialty,
    this.qualification,
    this.yearsOfExperience,
    this.isActive = true,
    this.isOnline = false,
    this.profilePhoto,
    this.dateOfBirth,
    this.gender,
    this.bloodGroup,
    this.address,
    this.allergies,
    this.medicalHistory,
    this.emergencyContact,
    this.emergencyPhone,
    this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: _stringValue(json['name']) ?? '',
      email: _stringValue(json['email']) ?? '',
      phone: _stringValue(json['phone']),
      role: _stringValue(json['role']) ?? 'patient',
      userType: _stringValue(json['user_type']) ?? 'clinic_staff',
      clinicId: json['clinic_id'],
      branchId: json['branch_id'],
      employeeId: _stringValue(json['employee_id']),
      licenseNumber: _stringValue(json['license_number']),
      specialty: _stringValue(json['specialty']),
      qualification: _stringValue(json['qualification']),
      yearsOfExperience: json['years_of_experience'],
      isActive: json['is_active'] ?? true,
      isOnline: json['is_online'] ?? false,
      profilePhoto: _stringValue(json['profile_photo']),
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.parse(_stringValue(json['date_of_birth'])!)
          : null,
      gender: _stringValue(json['gender']),
      bloodGroup: _stringValue(json['blood_group']),
      address: _stringValue(json['address']),
      allergies: _stringValue(json['allergies']),
      medicalHistory: _stringValue(json['medical_history']),
      emergencyContact: _stringValue(json['emergency_contact']),
      emergencyPhone: _stringValue(json['emergency_phone']),
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(_stringValue(json['last_login_at'])!)
          : null,
      createdAt: DateTime.parse(_stringValue(json['created_at'])!),
      updatedAt: DateTime.parse(_stringValue(json['updated_at'])!),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'user_type': userType,
      'clinic_id': clinicId,
      'branch_id': branchId,
      'employee_id': employeeId,
      'license_number': licenseNumber,
      'specialty': specialty,
      'qualification': qualification,
      'years_of_experience': yearsOfExperience,
      'is_active': isActive,
      'is_online': isOnline,
      'profile_photo': profilePhoto,
      'date_of_birth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'blood_group': bloodGroup,
      'address': address,
      'allergies': allergies,
      'medical_history': medicalHistory,
      'emergency_contact': emergencyContact,
      'emergency_phone': emergencyPhone,
      'last_login_at': lastLoginAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Role checks
  bool get isPatient => role == 'patient';
  bool get isDoctor => role == 'doctor';
  bool get isPharmacist => role == 'pharmacist';
  bool get isLabTechnician => role == 'lab_technician';
  bool get isReceptionist => role == 'receptionist';
  bool get isClinicAdmin => role == 'clinic_admin';
  bool get isSuperAdmin => role == 'super_admin';

  String get roleLabel {
    switch (role) {
      case 'super_admin':
        return 'Super Admin';
      case 'clinic_admin':
        return 'Clinic Admin';
      case 'doctor':
        return 'Doctor';
      case 'pharmacist':
        return 'Pharmacist';
      case 'lab_technician':
        return 'Lab Technician';
      case 'receptionist':
        return 'Receptionist';
      case 'patient':
        return 'Patient';
      default:
        return role;
    }
  }

  static String? _stringValue(dynamic value) {
    if (value == null) return null;
    if (value is List) return value.join(', ');
    return value.toString();
  }

  String get roleIcon {
    switch (role) {
      case 'super_admin':
        return '👑';
      case 'clinic_admin':
        return '🏥';
      case 'doctor':
        return '👨‍⚕️';
      case 'pharmacist':
        return '💊';
      case 'lab_technician':
        return '🧪';
      case 'receptionist':
        return '🖥️';
      case 'patient':
        return '👤';
      default:
        return '👤';
    }
  }
}
