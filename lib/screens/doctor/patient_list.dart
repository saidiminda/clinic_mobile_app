// lib/screens/doctor/patient_list.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import 'consultation_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _api = ApiService();

  List<Map<String, dynamic>> _waitingPatients = [];
  List<Map<String, dynamic>> _calledPatients = [];
  List<Map<String, dynamic>> _completedPatients = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadPatients();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPatients() async {
    setState(() => _isLoading = true);
    try {
      final queue = await _api.getQueue();

      setState(() {
        _waitingPatients = queue
            .where((p) => p['status'] == 'waiting' || p['status'] == 'checked_in')
            .toList();
        _calledPatients =
            queue.where((p) => p['status'] == 'called').toList();
        _completedPatients =
            queue.where((p) => p['status'] == 'completed').toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    }
  }

  Future<void> _callPatient(int appointmentId) async {
    try {
      await _api.callPatient(appointmentId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Patient called successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        _loadPatients();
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
    }
  }

  Future<void> _startConsultation(int appointmentId) async {
    try {
      await _api.startConsultation(appointmentId);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ConsultationScreen(appointmentId: appointmentId),
          ),
        ).then((_) => _loadPatients());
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
    }
  }

  List<Map<String, dynamic>> _filterPatients(List<Map<String, dynamic>> list) {
    if (_searchQuery.isEmpty) return list;
    return list.where((p) {
      final name = (p['patient']?['name'] ?? '').toString().toLowerCase();
      final ticket = (p['ticket_number'] ?? '').toString().toLowerCase();
      final phone = (p['patient']?['phone'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) ||
          ticket.contains(query) ||
          phone.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Patients'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPatients,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: 'Waiting (${_waitingPatients.length})'),
            Tab(text: 'Called (${_calledPatients.length})'),
            Tab(text: 'Completed (${_completedPatients.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search by name, ticket, or phone...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.dividerColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.dividerColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppTheme.primaryColor,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPatientList(
                        _filterPatients(_waitingPatients),
                        'waiting',
                      ),
                      _buildPatientList(
                        _filterPatients(_calledPatients),
                        'called',
                      ),
                      _buildPatientList(
                        _filterPatients(_completedPatients),
                        'completed',
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientList(List<Map<String, dynamic>> patients, String type) {
    if (patients.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadPatients,
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: _buildEmptyState(type),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPatients,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: patients.length,
        itemBuilder: (context, index) {
          return _buildPatientCard(patients[index], type);
        },
      ),
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> patient, String type) {
    final patientData = patient['patient'] ?? {};
    final priority = patient['priority'] ?? 'normal';
    final status = patient['status'] ?? 'waiting';
    final ticketNumber = patient['ticket_number'] ?? 'N/A';
    final queuePosition = patient['queue_position'];

    Color priorityColor = AppTheme.textSecondary;
    IconData priorityIcon = Icons.flag;
    if (priority == 'urgent') {
      priorityColor = AppTheme.warningColor;
      priorityIcon = Icons.warning_amber;
    } else if (priority == 'emergency') {
      priorityColor = AppTheme.dangerColor;
      priorityIcon = Icons.emergency;
    }

    Color statusColor = AppTheme.warningColor;
    String statusLabel = 'Waiting';
    if (status == 'called') {
      statusColor = AppTheme.infoColor;
      statusLabel = 'Called';
    } else if (status == 'completed') {
      statusColor = AppTheme.successColor;
      statusLabel = 'Completed';
    } else if (status == 'in_consultation') {
      statusColor = AppTheme.primaryColor;
      statusLabel = 'In Consultation';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: priority != 'normal'
              ? priorityColor.withOpacity(0.3)
              : Colors.transparent,
          width: priority != 'normal' ? 2 : 0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Row
          Row(
            children: [
              // Ticket Number
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  ticketNumber,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Patient Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patientData['name'] ?? 'Unknown Patient',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (patientData['phone'] != null)
                      Text(
                        patientData['phone'],
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),

              // Priority Badge
              if (priority != 'normal')
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(priorityIcon, size: 12, color: priorityColor),
                      const SizedBox(width: 4),
                      Text(
                        priority.toUpperCase(),
                        style: TextStyle(
                          color: priorityColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Details Row
          Row(
            children: [
              // Queue Position
              if (queuePosition != null) ...[
                _buildInfoChip(
                  icon: Icons.format_list_numbered,
                  label: 'Position',
                  value: '#$queuePosition',
                  color: AppTheme.infoColor,
                ),
                const SizedBox(width: 8),
              ],

              // Status
              _buildInfoChip(
                icon: Icons.info,
                label: 'Status',
                value: statusLabel,
                color: statusColor,
              ),
              const Spacer(),

              // Wait Time
              if (patient['check_in_time'] != null) ...[
                _buildInfoChip(
                  icon: Icons.schedule,
                  label: 'Wait',
                  value: _calculateWaitTime(patient['check_in_time']),
                  color: AppTheme.warningColor,
                ),
              ],
            ],
          ),

          // Symptoms/Reason
          if (patient['symptoms'] != null &&
              patient['symptoms'].toString().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Symptoms:',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    patient['symptoms'].toString(),
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],

          // Action Buttons
          const SizedBox(height: 12),
          Row(
            children: [
              if (type == 'waiting') ...[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _callPatient(patient['id']),
                    icon: const Icon(Icons.phone, size: 18),
                    label: const Text('Call Patient'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.infoColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewPatientDetails(patient),
                    icon: const Icon(Icons.info_outline, size: 18),
                    label: const Text('Details'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(color: AppTheme.primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ] else if (type == 'called') ...[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _startConsultation(patient['id']),
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Start Consultation'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ] else ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewPatientDetails(patient),
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text('View Details'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(color: AppTheme.primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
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
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 10,
              color: color,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _calculateWaitTime(String checkInTime) {
    try {
      final checkIn = DateTime.parse(checkInTime);
      final diff = DateTime.now().difference(checkIn);
      if (diff.inHours > 0) {
        return '${diff.inHours}h ${diff.inMinutes % 60}m';
      }
      return '${diff.inMinutes}m';
    } catch (e) {
      return 'N/A';
    }
  }

  void _viewPatientDetails(Map<String, dynamic> patient) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _PatientDetailsSheet(patient: patient),
    );
  }

  Widget _buildEmptyState(String type) {
    String message;
    IconData icon;

    switch (type) {
      case 'waiting':
        message = 'No patients waiting';
        icon = Icons.hourglass_empty;
        break;
      case 'called':
        message = 'No called patients';
        icon = Icons.phone_missed;
        break;
      default:
        message = 'No completed patients';
        icon = Icons.check_circle_outline;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _loadPatients,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }
}

// ============ PATIENT DETAILS BOTTOM SHEET ============

class _PatientDetailsSheet extends StatelessWidget {
  final Map<String, dynamic> patient;

  const _PatientDetailsSheet({required this.patient});

  @override
  Widget build(BuildContext context) {
    final patientData = patient['patient'] ?? {};

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.primaryColor,
                    child: Text(
                      (patientData['name'] ?? 'P')[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patientData['name'] ?? 'Unknown',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Ticket: ${patient['ticket_number'] ?? 'N/A'}',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),

              // Patient Info
              _buildDetailRow(
                Icons.phone,
                'Phone',
                patientData['phone'] ?? 'N/A',
              ),
              _buildDetailRow(
                Icons.email,
                'Email',
                patientData['email'] ?? 'N/A',
              ),
              _buildDetailRow(
                Icons.badge,
                'Patient ID',
                patientData['employee_id'] ?? 'N/A',
              ),
              if (patientData['date_of_birth'] != null)
                _buildDetailRow(
                  Icons.cake,
                  'Date of Birth',
                  _formatDate(patientData['date_of_birth']),
                ),
              if (patientData['gender'] != null)
                _buildDetailRow(
                  Icons.wc,
                  'Gender',
                  patientData['gender'].toString().toUpperCase(),
                ),
              if (patientData['blood_group'] != null)
                _buildDetailRow(
                  Icons.bloodtype,
                  'Blood Group',
                  patientData['blood_group'],
                ),
              if (patientData['address'] != null)
                _buildDetailRow(
                  Icons.home,
                  'Address',
                  patientData['address'],
                ),
              if (patientData['allergies'] != null)
                _buildDetailRow(
                  Icons.warning,
                  'Allergies',
                  patientData['allergies'],
                ),

              const SizedBox(height: 12),
              const Divider(),

              // Visit Info
              const SizedBox(height: 8),
              const Text(
                'Visit Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _buildDetailRow(
                Icons.info_outline,
                'Priority',
                (patient['priority'] ?? 'normal').toString().toUpperCase(),
              ),
              _buildDetailRow(
                Icons.schedule,
                'Status',
                (patient['status'] ?? 'waiting').toString().toUpperCase(),
              ),
              if (patient['queue_position'] != null)
                _buildDetailRow(
                  Icons.format_list_numbered,
                  'Queue Position',
                  '#${patient['queue_position']}',
                ),
              if (patient['check_in_time'] != null)
                _buildDetailRow(
                  Icons.login,
                  'Check-in Time',
                  _formatDateTime(patient['check_in_time']),
                ),
              if (patient['symptoms'] != null)
                _buildDetailRow(
                  Icons.medical_information,
                  'Symptoms',
                  patient['symptoms'],
                ),
              if (patient['reason_for_visit'] != null)
                _buildDetailRow(
                  Icons.help_outline,
                  'Reason for Visit',
                  patient['reason_for_visit'],
                ),

              const SizedBox(height: 20),

              // Close Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  String _formatDateTime(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, yyyy hh:mm a').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}