// lib/screens/patient/medical_history.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../config/app_theme.dart';
import '../../models/appointment_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/appointment_provider.dart';

class MedicalHistoryScreen extends StatefulWidget {
  const MedicalHistoryScreen({super.key});

  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  List<Map<String, dynamic>> _visits = [];
  List<Map<String, dynamic>> _consultations = [];
  List<Map<String, dynamic>> _labTests = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMedicalHistory();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMedicalHistory() async {
    setState(() => _isLoading = true);
    try {
      // Load appointments/visits
      final appointmentProvider =
          Provider.of<AppointmentProvider>(context, listen: false);
      await appointmentProvider.loadAppointments();

      setState(() {
        _visits = appointmentProvider.appointments
            .where((a) => a.status == 'completed')
            .map((a) => {
                  'date': a.appointmentDate,
                  'doctor': a.doctor?.name ?? 'N/A',
                  'diagnosis': 'General Checkup',
                  'status': 'Completed',
                })
            .toList();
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

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical History'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Visits', icon: Icon(Icons.calendar_today)),
            Tab(text: 'Consultations', icon: Icon(Icons.notes)),
            Tab(text: 'Lab Tests', icon: Icon(Icons.science)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Patient Info Card
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white,
                            child: Text(
                              user?.name[0].toUpperCase() ?? 'P',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? 'Patient',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Patient ID: ${user?.employeeId ?? 'N/A'}',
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
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          _buildInfoBadge(
                            Icons.bloodtype,
                            user?.bloodGroup ?? 'N/A',
                          ),
                          const SizedBox(width: 8),
                          _buildInfoBadge(
                            Icons.cake,
                            user?.dateOfBirth != null
                                ? '${DateTime.now().year - user!.dateOfBirth!.year} yrs'
                                : 'N/A',
                          ),
                          const SizedBox(width: 8),
                          _buildInfoBadge(
                            Icons.wc,
                            user?.gender?.toUpperCase() ?? 'N/A',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Tab Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildVisitsTab(),
                      _buildConsultationsTab(),
                      _buildLabTestsTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitsTab() {
    if (_visits.isEmpty) {
      return _buildEmptyState(
        icon: Icons.calendar_today_outlined,
        message: 'No visit history',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMedicalHistory,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _visits.length,
        itemBuilder: (context, index) {
          final visit = _visits[index];
          return _buildHistoryCard(
            date: visit['date'] is DateTime ? visit['date'] : DateTime.now(),
            title: visit['diagnosis'] ?? 'Visit',
            subtitle: 'Dr. ${visit['doctor']}',
            status: visit['status'] ?? 'Completed',
            statusColor: AppTheme.successColor,
            icon: Icons.medical_services,
          );
        },
      ),
    );
  }

  Widget _buildConsultationsTab() {
    if (_consultations.isEmpty) {
      return _buildEmptyState(
        icon: Icons.notes_outlined,
        message: 'No consultation records',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMedicalHistory,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _consultations.length,
        itemBuilder: (context, index) {
          final consultation = _consultations[index];
          return _buildHistoryCard(
            date: consultation['date'] ?? DateTime.now(),
            title: consultation['diagnosis'] ?? 'Consultation',
            subtitle: 'Dr. ${consultation['doctor']}',
            status: 'Completed',
            statusColor: AppTheme.successColor,
            icon: Icons.notes,
          );
        },
      ),
    );
  }

  Widget _buildLabTestsTab() {
    if (_labTests.isEmpty) {
      return _buildEmptyState(
        icon: Icons.science_outlined,
        message: 'No lab tests',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMedicalHistory,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _labTests.length,
        itemBuilder: (context, index) {
          final test = _labTests[index];
          return _buildHistoryCard(
            date: test['date'] ?? DateTime.now(),
            title: test['test_type'] ?? 'Lab Test',
            subtitle: test['result'] ?? 'Pending',
            status: test['is_abnormal'] == true ? 'Abnormal' : 'Normal',
            statusColor:
                test['is_abnormal'] == true ? AppTheme.dangerColor : AppTheme.successColor,
            icon: Icons.science,
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard({
    required DateTime date,
    required String title,
    required String subtitle,
    required String status,
    required Color statusColor,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM d, yyyy').format(date),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: AppTheme.textSecondary.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}