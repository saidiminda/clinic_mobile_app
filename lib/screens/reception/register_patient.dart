// lib/screens/reception/register_patient.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class RegisterPatientScreen extends StatefulWidget {
  const RegisterPatientScreen({super.key});

  @override
  State<RegisterPatientScreen> createState() => _RegisterPatientScreenState();
}

class _RegisterPatientScreenState extends State<RegisterPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();

  final ApiService _api = ApiService();

  DateTime? _dateOfBirth;
  String? _gender;
  String? _bloodGroup;
  bool _isLoading = false;

  final List<String> _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _allergiesController.dispose();
    _emergencyContactController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _registerPatient() async {
    if (!_formKey.currentState!.validate()) return;

    if (_dateOfBirth == null) {
      _showError('Please select date of birth');
      return;
    }

    if (_gender == null) {
      _showError('Please select gender');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _api.registerPatient(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        dateOfBirth:
            DateFormat('yyyy-MM-dd').format(_dateOfBirth!),
        gender: _gender,
        address: _addressController.text.trim(),
        bloodGroup: _bloodGroup,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Patient registered successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) _showError('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.dangerColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Patient'),
        backgroundColor: AppTheme.accentColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.accentColor.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppTheme.accentColor,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Fill in the patient details below. Fields marked with * are required.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Section 1: Personal Information
              _buildSectionTitle(
                'Personal Information',
                Icons.person,
                AppTheme.primaryColor,
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _nameController,
                label: 'Full Name *',
                hint: 'Enter patient full name',
                prefixIcon: Icons.person_outline,
                validator: (v) =>
                    v?.isEmpty == true ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _phoneController,
                label: 'Phone Number *',
                hint: 'Enter phone number',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v?.isEmpty == true) return 'Phone is required';
                  if (v!.length < 10) return 'Invalid phone number';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _emailController,
                label: 'Email',
                hint: 'Enter email (optional)',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),

              // Date of Birth
              GestureDetector(
                onTap: _selectDateOfBirth,
                child: AbsorbPointer(
                  child: CustomTextField(
                    controller: TextEditingController(
                      text: _dateOfBirth != null
                          ? DateFormat('MMM d, yyyy')
                              .format(_dateOfBirth!)
                          : '',
                    ),
                    label: 'Date of Birth *',
                    hint: 'Select date of birth',
                    prefixIcon: Icons.cake_outlined,
                    validator: (v) =>
                        _dateOfBirth == null ? 'Required' : null,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Gender
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: InputDecoration(
                  labelText: 'Gender *',
                  prefixIcon: const Icon(Icons.wc_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(
                      value: 'female', child: Text('Female')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (v) => setState(() => _gender = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              // Blood Group
              DropdownButtonFormField<String>(
                value: _bloodGroup,
                decoration: InputDecoration(
                  labelText: 'Blood Group',
                  prefixIcon: const Icon(Icons.bloodtype_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _bloodGroups
                    .map((g) => DropdownMenuItem(
                          value: g,
                          child: Text(g),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _bloodGroup = v),
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _addressController,
                label: 'Address',
                hint: 'Enter residential address',
                prefixIcon: Icons.home_outlined,
                maxLines: 2,
              ),
              const SizedBox(height: 20),

              // Section 2: Medical Information
              _buildSectionTitle(
                'Medical Information',
                Icons.medical_services,
                AppTheme.dangerColor,
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _allergiesController,
                label: 'Allergies',
                hint: 'List any known allergies',
                prefixIcon: Icons.warning_amber,
                maxLines: 2,
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _emergencyContactController,
                label: 'Emergency Contact Name',
                hint: 'Emergency contact person',
                prefixIcon: Icons.contact_phone_outlined,
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _emergencyPhoneController,
                label: 'Emergency Phone',
                hint: 'Emergency contact phone',
                prefixIcon: Icons.phone_callback_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 30),

              // Submit Button
              CustomButton(
                text: 'Register Patient',
                onPressed: _registerPatient,
                isLoading: _isLoading,
                icon: Icons.person_add,
                color: AppTheme.accentColor,
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  label: const Text('Cancel'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                    side: const BorderSide(color: AppTheme.dividerColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
} 