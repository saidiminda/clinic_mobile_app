// lib/config/api_endpoints.dart

class ApiEndpoints {
  // Base
  // static const String base = 'https://clinic.mindasft.com/api';
  static const String base = 'http://10.0.2.2:8080/api';

  // Auth
  static const String login = '$base/login';
  static const String register = '$base/register';
  static const String logout = '$base/logout';
  static const String profile = '$base/profile';
  static const String refreshToken = '$base/refresh';
  static const String forgotPassword = '$base/forgot-password';
  static const String resetPassword = '$base/reset-password';

  // Patients
  static const String patients = '$base/patients';
  static String patient(int id) => '$base/patients/$id';
  static const String patientSearch = '$base/patients/search';

  // Appointments
  static const String appointments = '$base/appointments';
  static String appointment(int id) => '$base/appointments/$id';
  static String cancelAppointment(int id) => '$base/appointments/$id/cancel';
  static String checkInAppointment(int id) => '$base/appointments/$id/check-in';
  static const String availableSlots = '$base/appointments/available-slots';

  // Queue
  static const String queue = '$base/queue';
  static const String callNext = '$base/queue/call-next';
  static const String callPatient = '$base/queue/call';
  static const String startConsultation = '$base/queue/start-consultation';
  static const String completeConsultation =
      '$base/queue/complete-consultation';
  static const String sendToPharmacy = '$base/queue/send-pharmacy';
  static const String sendToLab = '$base/queue/send-lab';
  static const String queueStats = '$base/queue/stats';

  // Consultations
  static const String consultations = '$base/consultations';
  static String consultation(int id) => '$base/consultations/$id';

  // Prescriptions
  static const String prescriptions = '$base/prescriptions';
  static String prescription(int id) => '$base/prescriptions/$id';

  // Pharmacy
  static const String products = '$base/products';
  static String product(int id) => '$base/products/$id';
  static const String inventory = '$base/inventory';
  static const String receiveStock = '$base/inventory/receive';
  static const String dispense = '$base/inventory/dispense';
  static String productBatches(int productId) =>
      '$base/products/$productId/batches';

  // Lab
  static const String labTests = '$base/lab/tests';
  static String labTest(int id) => '$base/lab/tests/$id';
  static const String performTest = '$base/lab/perform-test';
  static const String labResults = '$base/lab/results';

  // Dashboard
  static const String patientDashboard = '$base/dashboard/patient';
  static const String doctorDashboard = '$base/dashboard/doctor';
  static const String pharmacistDashboard = '$base/dashboard/pharmacist';
  static const String labDashboard = '$base/dashboard/lab';
  static const String receptionDashboard = '$base/dashboard/reception';

  // Notifications
  static const String notifications = '$base/notifications';
  static String markNotificationRead(int id) => '$base/notifications/$id/read';

  // Clinics & Branches
  static const String clinics = '$base/clinics';
  static const String branches = '$base/branches';

  //Doctors
  static const String doctors = '$base/users/doctors';
}
