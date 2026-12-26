// lib/screens/patient/book_appointment.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../config/app_theme.dart';
import '../../models/appointment_model.dart';
import '../../providers/appointment_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _symptomsController = TextEditingController();
  final _reasonController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  DateTime _focusedDate = DateTime.now();
  TimeOfDay? _selectedTime;

  int? _selectedDoctorId;
  String _selectedType = 'general_checkup';
  String _selectedPriority = 'normal';

  List<Map<String, dynamic>> _doctors = [];
  List<Map<String, dynamic>> _availableSlots = [];
  bool _isLoadingDoctors = true;
  bool _isLoadingSlots = false;

  final List<Map<String, String>> _appointmentTypes = [
    {'value': 'general_checkup', 'label': '🏥 General Checkup'},
    {'value': 'follow_up', 'label': '📋 Follow Up'},
    {'value': 'emergency', 'label': '🚨 Emergency'},
    {'value': 'specialist_referral', 'label': '🔗 Specialist Referral'},
    {'value': 'vaccination', 'label': '💉 Vaccination'},
    {'value': 'lab_test', 'label': '🧪 Lab Test'},
    {'value': 'procedure', 'label': '🔬 Procedure'},
    {'value': 'other', 'label': '📌 Other'},
  ];

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadDoctors() async {
    try {
      final apiService = ApiService();
      final doctors = await apiService.getDoctors();
      setState(() {
        _doctors = doctors;
        _isLoadingDoctors = false;
      });
    } catch (e) {
      setState(() => _isLoadingDoctors = false);
      _showError('Failed to load doctors: $e');
    }
  }

  Future<void> _loadAvailableSlots() async {
    if (_selectedDoctorId == null) return;

    setState(() => _isLoadingSlots = true);

    try {
      final apiService = ApiService();
      final slots = await apiService.getAvailableSlots(
        doctorId: _selectedDoctorId!,
        date: _selectedDate,
      );

      setState(() {
        _availableSlots = slots;
        _isLoadingSlots = false;
        _selectedTime = null;
      });
    } catch (e) {
      setState(() => _isLoadingSlots = false);
      _showError('Failed to load time slots: $e');
    }
  }

  Future<void> _bookAppointment() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDoctorId == null) {
      _showError('Please select a doctor');
      return;
    }

    if (_selectedTime == null) {
      _showError('Please select a time slot');
      return;
    }

    // Combine date and time
    final appointmentDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final provider = Provider.of<AppointmentProvider>(context, listen: false);

    final result = await provider.bookAppointment(
      doctorId: _selectedDoctorId!,
      appointmentDate: appointmentDateTime,
      appointmentType: _selectedType,
      symptoms: _symptomsController.text.trim(),
      reasonForVisit: _reasonController.text.trim(),
      priority: _selectedPriority,
    );

    if (!mounted) return;

    if (result['success']) {
      _showSuccess(result['message']);
      Navigator.pop(context, true);
    } else {
      _showError(result['message']);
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

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppointmentProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Doctor Selection
              _buildSectionTitle('Select Doctor'),
              const SizedBox(height: 10),
              _isLoadingDoctors
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<int>(
                      initialValue: _selectedDoctorId,
                      decoration: InputDecoration(
                        hintText: 'Choose a doctor',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: _doctors.map((doctor) {
                        return DropdownMenuItem<int>(
                          value: doctor['id'],
                          child: Text(
                            'Dr. ${doctor['name']} ${doctor['specialty'] != null ? '(${doctor['specialty']})' : ''}',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedDoctorId = value;
                          _availableSlots = [];
                          _selectedTime = null;
                        });
                        _loadAvailableSlots();
                      },
                    ),
              const SizedBox(height: 20),

              // Date Selection
              _buildSectionTitle('Select Date'),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.dividerColor),
                ),
                child: TableCalendar(
                  firstDay: DateTime.now(),
                  lastDay: DateTime.now().add(const Duration(days: 90)),
                  focusedDay: _focusedDate,
                  selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDate = selectedDay;
                      _focusedDate = focusedDay;
                      _selectedTime = null;
                    });
                    _loadAvailableSlots();
                  },
                  calendarFormat: CalendarFormat.month,
                  availableGestures: AvailableGestures.horizontalSwipe,
                  calendarStyle: CalendarStyle(
                    selectedDecoration: const BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                  ),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Time Slots
              _buildSectionTitle('Select Time'),
              const SizedBox(height: 10),
              if (_isLoadingSlots)
                const Center(child: CircularProgressIndicator())
              else if (_selectedDoctorId == null)
                const Text(
                  'Please select a doctor first',
                  style: TextStyle(color: AppTheme.textSecondary),
                )
              else if (_availableSlots.isEmpty)
                const Text(
                  'No available time slots for this date',
                  style: TextStyle(color: AppTheme.textSecondary),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableSlots.map((slot) {
                    final isAvailable = slot['is_booked'] == false;
                    final time = slot['start_time'];
                    final isSelected = _selectedTime != null &&
                        '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}' ==
                            '${time.split(':')[0].padLeft(2, '0')}:${time.split(':')[1].padLeft(2, '0')}';

                    return GestureDetector(
                      onTap: isAvailable
                          ? () {
                              final parts = time.split(':');
                              setState(() {
                                _selectedTime = TimeOfDay(
                                  hour: int.parse(parts[0]),
                                  minute: int.parse(parts[1]),
                                );
                              });
                            }
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: !isAvailable
                              ? AppTheme.dividerColor
                              : isSelected
                                  ? AppTheme.primaryColor
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : AppTheme.dividerColor,
                          ),
                        ),
                        child: Text(
                          time ?? '',
                          style: TextStyle(
                            color: !isAvailable
                                ? AppTheme.textSecondary
                                : isSelected
                                    ? Colors.white
                                    : AppTheme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 20),

              // Appointment Type
              _buildSectionTitle('Appointment Type'),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.medical_services_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _appointmentTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type['value'],
                    child: Text(type['label']!),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedType = value!);
                },
              ),
              const SizedBox(height: 20),

              // Priority
              _buildSectionTitle('Priority'),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildPriorityChip(
                      'normal', 'Normal', AppTheme.textSecondary),
                  const SizedBox(width: 10),
                  _buildPriorityChip('urgent', 'Urgent', AppTheme.warningColor),
                  const SizedBox(width: 10),
                  _buildPriorityChip(
                      'emergency', 'Emergency', AppTheme.dangerColor),
                ],
              ),
              const SizedBox(height: 20),

              // Reason for Visit
              _buildSectionTitle('Reason for Visit'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _reasonController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Briefly describe your reason for visit',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Symptoms
              _buildSectionTitle('Symptoms'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _symptomsController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Describe your symptoms',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Book Button
              CustomButton(
                text: 'Book Appointment',
                onPressed: _bookAppointment,
                isLoading: provider.isLoading,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppTheme.textPrimary,
      ),
    );
  }

  Widget _buildPriorityChip(String value, String label, Color color) {
    final isSelected = _selectedPriority == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPriority = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : AppTheme.dividerColor,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
