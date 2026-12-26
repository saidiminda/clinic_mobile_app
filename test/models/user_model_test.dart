import 'package:flutter_test/flutter_test.dart';
import 'package:clinic_mobile_app/models/user_model.dart';

void main() {
  test('joins list-valued text fields when parsing a user', () {
    final user = UserModel.fromJson({
      'id': 1,
      'name': 'A Patient',
      'email': 'patient@example.com',
      'role': 'patient',
      'user_type': 'clinic_staff',
      'allergies': ['penicillin', 'peanuts'],
      'medical_history': ['asthma'],
      'created_at': '2025-01-01T00:00:00Z',
      'updated_at': '2025-01-01T00:00:00Z',
    });

    expect(user.allergies, 'penicillin, peanuts');
    expect(user.medicalHistory, 'asthma');
  });
}
