# 🏥 Clinic Management System - Mobile App

A Flutter mobile application for the Clinic Management System that allows patients to book appointments and healthcare staff to manage their daily tasks.

## 📱 Features

### For Patients
- 📅 Book appointments with doctors
- 📋 View appointment history
- 💊 View prescriptions
- 🧪 Access lab test results
- 👤 Manage profile
- 🔔 Receive notifications

### For Doctors
- 👨‍⚕️ View patient queue
- 📝 Conduct consultations
- 💊 Write prescriptions
- 📊 View patient history

### For Pharmacists
- 💊 Dispense medication
- 📦 Manage inventory
- 📥 Receive stock
- ⚠️ Track expiry dates

### For Lab Technicians
- 🧪 Perform lab tests
- 📊 Enter test results
- 📋 View test history

### For Receptionists
- 👤 Register patients
- 🎫 Manage queue
- 📅 Schedule appointments
- ✅ Check-in patients

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0+
- Dart 3.0+
- Android Studio / VS Code
- iOS: Xcode 14+ (macOS)
- Backend API running

### Installation

```bash
# Clone repository
git clone https://github.com/your-repo/clinic-mobile-app.git
cd clinic-mobile-app

# Install dependencies
flutter pub get

# Run app
flutter run

clinic_mobile_app/
├── lib/
│   ├── main.dart
│   ├── config/
│   │   ├── app_config.dart
│   │   ├── app_theme.dart
│   │   └── api_endpoints.dart
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── appointment_model.dart
│   │   ├── patient_model.dart
│   │   ├── doctor_model.dart
│   │   ├── prescription_model.dart
│   │   ├── lab_test_model.dart
│   │   ├── product_model.dart
│   │   └── queue_model.dart
│   ├── services/
│   │   ├── api_service.dart
│   │   ├── auth_service.dart
│   │   ├── appointment_service.dart
│   │   ├── queue_service.dart
│   │   ├── pharmacy_service.dart
│   │   ├── lab_service.dart
│   │   └── storage_service.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── appointment_provider.dart
│   │   ├── queue_provider.dart
│   │   └── notification_provider.dart
│   ├── screens/
│   │   ├── splash/
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   ├── register_screen.dart
│   │   │   └── forgot_password_screen.dart
│   │   ├── patient/
│   │   │   ├── patient_dashboard.dart
│   │   │   ├── book_appointment.dart
│   │   │   ├── my_appointments.dart
│   │   │   ├── medical_history.dart
│   │   │   ├── prescriptions.dart
│   │   │   ├── lab_results.dart
│   │   │   └── profile.dart
│   │   ├── doctor/
│   │   │   ├── doctor_dashboard.dart
│   │   │   ├── consultation_screen.dart
│   │   │   ├── patient_list.dart
│   │   │   └── prescription_screen.dart
│   │   ├── pharmacist/
│   │   │   ├── pharmacist_dashboard.dart
│   │   │   ├── dispense_screen.dart
│   │   │   ├── inventory_screen.dart
│   │   │   └── receive_stock_screen.dart
│   │   ├── lab/
│   │   │   ├── lab_dashboard.dart
│   │   │   ├── perform_test_screen.dart
│   │   │   └── test_results_screen.dart
│   │   └── reception/
│   │       ├── reception_dashboard.dart
│   │       ├── register_patient.dart
│   │       ├── queue_management.dart
│   │       └── check_in_screen.dart
│   ├── widgets/
│   │   ├── custom_button.dart
│   │   ├── custom_textfield.dart
│   │   ├── loading_widget.dart
│   │   ├── appointment_card.dart
│   │   ├── queue_card.dart
│   │   └── stat_card.dart
│   └── utils/
│       ├── constants.dart
│       ├── helpers.dart
│       └── validators.dart
├── assets/
│   ├── images/
│   ├── icons/
│   └── fonts/
├── pubspec.yaml
└── README.md