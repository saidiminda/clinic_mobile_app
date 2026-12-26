// lib/screens/doctor/consultation_screen.dart

import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class ConsultationScreen extends StatefulWidget {
  final int appointmentId;

  const ConsultationScreen({super.key, required this.appointmentId});

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _symptomsController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _notesController = TextEditingController();
  final _treatmentController = TextEditingController();
  final _weightController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _bloodPressureController = TextEditingController();

  final ApiService _api = ApiService();
  bool _isLoading = false;

  @override
  void dispose() {
    _symptomsController.dispose();
    _diagnosisController.dispose();
    _notesController.dispose();
    _treatmentController.dispose();
    _weightController.dispose();
    _temperatureController.dispose();
    _bloodPressureController.dispose();
    super.dispose();
  }

  Future<void> _saveConsultation() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _api.saveConsultation(
        appointmentId: widget.appointmentId,
        symptoms: _symptomsController.text.trim(),
        diagnosis: _diagnosisController.text.trim(),
        notes: _notesController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Consultation saved successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consultation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Symptoms'),
              CustomTextField(
                controller: _symptomsController,
                label: 'Symptoms',
                hint: 'Enter patient symptoms',
                maxLines: 3,
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              _buildSectionTitle('Vitals'),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _weightController,
                      label: 'Weight (kg)',
                      prefixIcon: Icons.monitor_weight,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomTextField(
                      controller: _temperatureController,
                      label: 'Temp (°C)',
                      prefixIcon: Icons.thermostat,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: _bloodPressureController,
                label: 'Blood Pressure',
                hint: 'e.g., 120/80',
                prefixIcon: Icons.favorite,
              ),
              const SizedBox(height: 16),

              _buildSectionTitle('Diagnosis'),
              CustomTextField(
                controller: _diagnosisController,
                label: 'Diagnosis',
                hint: 'Enter diagnosis',
                maxLines: 3,
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              _buildSectionTitle('Treatment Plan'),
              CustomTextField(
                controller: _treatmentController,
                label: 'Treatment',
                hint: 'Enter treatment plan',
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              _buildSectionTitle('Notes'),
              CustomTextField(
                controller: _notesController,
                label: 'Additional Notes',
                hint: 'Any additional notes',
                maxLines: 2,
              ),
              const SizedBox(height: 30),

              CustomButton(
                text: 'Save Consultation',
                onPressed: _saveConsultation,
                isLoading: _isLoading,
                icon: Icons.save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }
}