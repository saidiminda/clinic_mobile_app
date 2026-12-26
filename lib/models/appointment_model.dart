// lib/models/appointment_model.dart

class AppointmentModel {
  final int id;
  final String? appointmentNumber;
  final String? ticketNumber;
  final int patientId;
  final int doctorId;
  final int? clinicId;
  final int? branchId;
  final DateTime appointmentDate;
  final DateTime? checkInTime;
  final DateTime? calledTime;
  final DateTime? consultationStartTime;
  final DateTime? consultationEndTime;
  final DateTime? completedTime;
  final String status;
  final String priority;
  final String appointmentType;
  final String? symptoms;
  final String? reasonForVisit;
  final String? notes;
  final int? queuePosition;
  final int? estimatedWaitTime;
  final bool hasInsurance;
  final String? insuranceProvider;
  final String? insuranceNumber;
  final UserSummary? patient;
  final UserSummary? doctor;
  final DateTime createdAt;
  final DateTime updatedAt;

  AppointmentModel({
    required this.id,
    this.appointmentNumber,
    this.ticketNumber,
    required this.patientId,
    required this.doctorId,
    this.clinicId,
    this.branchId,
    required this.appointmentDate,
    this.checkInTime,
    this.calledTime,
    this.consultationStartTime,
    this.consultationEndTime,
    this.completedTime,
    required this.status,
    required this.priority,
    required this.appointmentType,
    this.symptoms,
    this.reasonForVisit,
    this.notes,
    this.queuePosition,
    this.estimatedWaitTime,
    this.hasInsurance = false,
    this.insuranceProvider,
    this.insuranceNumber,
    this.patient,
    this.doctor,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'],
      appointmentNumber: json['appointment_number'],
      ticketNumber: json['ticket_number'],
      patientId: json['patient_id'],
      doctorId: json['doctor_id'],
      clinicId: json['clinic_id'],
      branchId: json['branch_id'],
      appointmentDate: DateTime.parse(json['appointment_date']),
      checkInTime: json['check_in_time'] != null 
          ? DateTime.parse(json['check_in_time']) : null,
      calledTime: json['called_time'] != null 
          ? DateTime.parse(json['called_time']) : null,
      consultationStartTime: json['consultation_start_time'] != null 
          ? DateTime.parse(json['consultation_start_time']) : null,
      consultationEndTime: json['consultation_end_time'] != null 
          ? DateTime.parse(json['consultation_end_time']) : null,
      completedTime: json['completed_time'] != null 
          ? DateTime.parse(json['completed_time']) : null,
      status: json['status'] ?? 'scheduled',
      priority: json['priority'] ?? 'normal',
      appointmentType: json['appointment_type'] ?? 'general_checkup',
      symptoms: json['symptoms'],
      reasonForVisit: json['reason_for_visit'],
      notes: json['notes'],
      queuePosition: json['queue_position'],
      estimatedWaitTime: json['estimated_wait_time'],
      hasInsurance: json['has_insurance'] ?? false,
      insuranceProvider: json['insurance_provider'],
      insuranceNumber: json['insurance_number'],
      patient: json['patient'] != null 
          ? UserSummary.fromJson(json['patient']) : null,
      doctor: json['doctor'] != null 
          ? UserSummary.fromJson(json['doctor']) : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appointment_number': appointmentNumber,
      'ticket_number': ticketNumber,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'clinic_id': clinicId,
      'branch_id': branchId,
      'appointment_date': appointmentDate.toIso8601String(),
      'check_in_time': checkInTime?.toIso8601String(),
      'called_time': calledTime?.toIso8601String(),
      'consultation_start_time': consultationStartTime?.toIso8601String(),
      'consultation_end_time': consultationEndTime?.toIso8601String(),
      'completed_time': completedTime?.toIso8601String(),
      'status': status,
      'priority': priority,
      'appointment_type': appointmentType,
      'symptoms': symptoms,
      'reason_for_visit': reasonForVisit,
      'notes': notes,
      'queue_position': queuePosition,
      'estimated_wait_time': estimatedWaitTime,
      'has_insurance': hasInsurance,
      'insurance_provider': insuranceProvider,
      'insurance_number': insuranceNumber,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Status helpers
  String get statusLabel {
    switch (status) {
      case 'scheduled': return 'Scheduled';
      case 'checked_in': return 'Checked In';
      case 'waiting': return 'Waiting';
      case 'called': return 'Called';
      case 'in_consultation': return 'In Consultation';
      case 'returned': return 'Returned';
      case 'lab': return 'In Lab';
      case 'pharmacy': return 'At Pharmacy';
      case 'completed': return 'Completed';
      case 'cancelled': return 'Cancelled';
      case 'no_show': return 'No Show';
      case 'rescheduled': return 'Rescheduled';
      default: return status;
    }
  }

  String get statusIcon {
    switch (status) {
      case 'scheduled': return '📅';
      case 'checked_in': return '✅';
      case 'waiting': return '⏳';
      case 'called': return '📞';
      case 'in_consultation': return '👨‍⚕️';
      case 'returned': return '🔄';
      case 'lab': return '🧪';
      case 'pharmacy': return '💊';
      case 'completed': return '✅';
      case 'cancelled': return '❌';
      case 'no_show': return '🚫';
      case 'rescheduled': return '🔄';
      default: return '⚪';
    }
  }

  String get priorityLabel {
    switch (priority) {
      case 'normal': return 'Normal';
      case 'urgent': return 'Urgent';
      case 'emergency': return 'Emergency';
      default: return priority;
    }
  }
}

class UserSummary {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? specialty;

  UserSummary({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.specialty,
  });

  factory UserSummary.fromJson(Map<String, dynamic> json) {
    return UserSummary(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      specialty: json['specialty'],
    );
  }
}