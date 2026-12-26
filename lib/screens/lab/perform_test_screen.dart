// lib/screens/lab/perform_test_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class PerformTestScreen extends StatefulWidget {
  final int appointmentId;
  final String? testType;

  const PerformTestScreen({
    super.key,
    required this.appointmentId,
    this.testType,
  });

  @override
  State<PerformTestScreen> createState() => _PerformTestScreenState();
}

class _PerformTestScreenState extends State<PerformTestScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();

  // Controllers
  final _resultsController = TextEditingController();
  final _notesController = TextEditingController();
  final _testTypeController = TextEditingController();

  // State
  Map<String, dynamic>? _appointment;
  List<Map<String, dynamic>> _parameters = [];
  String _selectedTestType = 'Blood Test';
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isAbnormal = false;

  final List<String> _testTypes = [
    'Blood Test',
    'Urine Test',
    'COVID-19 Test',
    'Malaria Test',
    'HIV Test',
    'Pregnancy Test',
    'Blood Sugar Test',
    'Cholesterol Test',
    'Liver Function Test',
    'Kidney Function Test',
    'Thyroid Test',
    'Complete Blood Count',
    'Blood Culture',
    'Stool Test',
    'Sputum Test',
    'X-Ray',
    'Ultrasound',
    'ECG',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.testType != null) {
      _selectedTestType = widget.testType!;
    }
    _testTypeController.text = _selectedTestType;
    _loadAppointment();
    _addDefaultParameter();
  }

  @override
  void dispose() {
    _resultsController.dispose();
    _notesController.dispose();
    _testTypeController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointment() async {
    setState(() => _isLoading = true);
    try {
      final appointments = await _api.getQueue();
      final appointment = appointments.firstWhere(
        (a) => a['id'] == widget.appointmentId,
        orElse: () => {},
      );

      setState(() {
        _appointment = appointment;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading appointment: $e'),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    }
  }

  void _addDefaultParameter() {
    _parameters.add({
      'name': TextEditingController(),
      'result': TextEditingController(),
      'unit': TextEditingController(),
      'reference_range': TextEditingController(),
      'is_abnormal': false,
    });
  }

  void _addParameter() {
    setState(() {
      _parameters.add({
        'name': TextEditingController(),
        'result': TextEditingController(),
        'unit': TextEditingController(),
        'reference_range': TextEditingController(),
        'is_abnormal': false,
      });
    });
  }

  void _removeParameter(int index) {
    if (_parameters.length > 1) {
      setState(() {
        final param = _parameters.removeAt(index);
        param['name']?.dispose();
        param['result']?.dispose();
        param['unit']?.dispose();
        param['reference_range']?.dispose();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('At least one parameter is required'),
          backgroundColor: AppTheme.warningColor,
        ),
      );
    }
  }

  Future<void> _saveResults() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      // Build parameters array
      final parametersData = _parameters
          .where((p) =>
              (p['name'] as TextEditingController).text.trim().isNotEmpty)
          .map((p) => {
                'name': (p['name'] as TextEditingController).text.trim(),
                'result': (p['result'] as TextEditingController).text.trim(),
                'unit': (p['unit'] as TextEditingController).text.trim(),
                'reference_range':
                    (p['reference_range'] as TextEditingController)
                        .text
                        .trim(),
                'is_abnormal': p['is_abnormal'] ?? false,
              })
          .toList();

      await _api.saveTestResults(
        appointmentId: widget.appointmentId,
        testType: _selectedTestType,
        results: _resultsController.text.trim(),
        notes: _notesController.text.trim(),
        isAbnormal: _isAbnormal,
        parameters: parametersData,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test results saved successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving results: $e'),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Perform Test'),
          backgroundColor: Colors.deepPurple,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perform Test'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAppointment,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Patient Info Card
              if (_appointment != null) _buildPatientCard(),

              const SizedBox(height: 20),

              // Test Information
              _buildSectionTitle(
                'Test Information',
                Icons.science,
                Colors.deepPurple,
              ),
              const SizedBox(height: 12),

              // Test Type Dropdown
              DropdownButtonFormField<String>(
                value: _selectedTestType,
                decoration: InputDecoration(
                  labelText: 'Test Type',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _testTypes
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => _selectedTestType = value!);
                },
                validator: (v) => v == null ? 'Required' : null,
              ),

              const SizedBox(height: 16),

              // Results Summary
              CustomTextField(
                controller: _resultsController,
                label: 'Results Summary',
                hint: 'Enter overall test results',
                prefixIcon: Icons.description,
                maxLines: 4,
                validator: (v) =>
                    v?.isEmpty == true ? 'Results required' : null,
              ),

              const SizedBox(height: 16),

              // Abnormal Checkbox
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isAbnormal
                      ? AppTheme.dangerColor.withOpacity(0.1)
                      : AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isAbnormal
                        ? AppTheme.dangerColor
                        : AppTheme.dividerColor,
                  ),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: _isAbnormal,
                      onChanged: (value) =>
                          setState(() => _isAbnormal = value ?? false),
                      activeColor: AppTheme.dangerColor,
                    ),
                    const Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber,
                            color: AppTheme.dangerColor,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Mark as Abnormal Result',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Test Parameters Section
              _buildSectionTitle(
                'Test Parameters',
                Icons.list_alt,
                AppTheme.infoColor,
              ),
              const SizedBox(height: 8),
              const Text(
                'Add detailed parameters for this test',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),

              // Parameters List
              ...List.generate(
                _parameters.length,
                (index) => _buildParameterCard(index),
              ),

              const SizedBox(height: 8),

              // Add Parameter Button
              OutlinedButton.icon(
                onPressed: _addParameter,
                icon: const Icon(Icons.add),
                label: const Text('Add Parameter'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.infoColor,
                  side: const BorderSide(color: AppTheme.infoColor),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Additional Notes
              _buildSectionTitle(
                'Additional Notes',
                Icons.notes,
                AppTheme.warningColor,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _notesController,
                label: 'Notes',
                hint: 'Any additional notes or observations',
                prefixIcon: Icons.edit_note,
                maxLines: 3,
              ),

              const SizedBox(height: 30),

              // Save Button
              CustomButton(
                text: 'Save Test Results',
                onPressed: _saveResults,
                isLoading: _isSaving,
                icon: Icons.save,
                color: Colors.deepPurple,
              ),

              const SizedBox(height: 12),

              // Cancel Button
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

  Widget _buildPatientCard() {
    final patient = _appointment!['patient'] ?? {};
    final doctor = _appointment!['doctor'] ?? {};

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.deepPurple, Colors.purpleAccent],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.person,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Patient Information',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _appointment!['ticket_number'] ?? 'N/A',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.white,
                child: Text(
                  (patient['name'] ?? 'P')[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient['name'] ?? 'Unknown',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      patient['phone'] ?? 'No phone',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip(
                icon: Icons.medical_services,
                label: 'Doctor',
                value: 'Dr. ${doctor['name'] ?? 'N/A'}',
              ),
              const SizedBox(width: 8),
              if (_appointment!['lab_time'] != null)
                _buildInfoChip(
                  icon: Icons.schedule,
                  label: 'Arrived',
                  value: _formatTime(_appointment!['lab_time']),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 14),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParameterCard(int index) {
    final param = _parameters[index];
    final isAbnormal = param['is_abnormal'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAbnormal
              ? AppTheme.dangerColor.withOpacity(0.5)
              : AppTheme.dividerColor,
          width: isAbnormal ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.infoColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Parameter ${index + 1}',
                  style: const TextStyle(
                    color: AppTheme.infoColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              if (_parameters.length > 1)
                IconButton(
                  onPressed: () => _removeParameter(index),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppTheme.dangerColor,
                    size: 20,
                  ),
                  tooltip: 'Remove',
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Parameter Name
          TextFormField(
            controller: param['name'] as TextEditingController,
            decoration: InputDecoration(
              labelText: 'Parameter Name',
              hintText: 'e.g., Hemoglobin',
              prefixIcon: const Icon(Icons.label_outline, size: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Result and Unit Row
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: param['result'] as TextEditingController,
                  decoration: InputDecoration(
                    labelText: 'Result',
                    hintText: 'e.g., 14.5',
                    prefixIcon:
                        const Icon(Icons.analytics_outlined, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: param['unit'] as TextEditingController,
                  decoration: InputDecoration(
                    labelText: 'Unit',
                    hintText: 'g/dL',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Reference Range
          TextFormField(
            controller: param['reference_range'] as TextEditingController,
            decoration: InputDecoration(
              labelText: 'Reference Range',
              hintText: 'e.g., 12-16',
              prefixIcon: const Icon(Icons.rule, size: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Abnormal Toggle
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: isAbnormal
                  ? AppTheme.dangerColor.withOpacity(0.1)
                  : AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Checkbox(
                  value: isAbnormal,
                  onChanged: (value) {
                    setState(() {
                      param['is_abnormal'] = value ?? false;
                    });
                  },
                  activeColor: AppTheme.dangerColor,
                  materialTapTargetSize:
                      MaterialTapTargetSize.shrinkWrap,
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.warning_amber,
                  color: AppTheme.dangerColor,
                  size: 16,
                ),
                const SizedBox(width: 6),
                const Text(
                  'Mark as abnormal',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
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
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  String _formatTime(String? timeStr) {
    if (timeStr == null) return 'N/A';
    try {
      final time = DateTime.parse(timeStr);
      final diff = DateTime.now().difference(time);
      if (diff.inMinutes < 60) {
        return '${diff.inMinutes}m ago';
      } else if (diff.inHours < 24) {
        return '${diff.inHours}h ago';
      } else {
        return DateFormat('MMM d').format(time);
      }
    } catch (e) {
      return 'N/A';
    }
  }
}