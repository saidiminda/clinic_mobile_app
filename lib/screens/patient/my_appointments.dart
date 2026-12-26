// lib/screens/patient/my_appointments.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../config/app_theme.dart';
import '../../models/appointment_model.dart';
import '../../providers/appointment_provider.dart';
import '../../widgets/appointment_card.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final provider = Provider.of<AppointmentProvider>(context, listen: false);
    await provider.loadAppointments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appointments'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Completed'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: Consumer<AppointmentProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildAppointmentList(
                provider.appointments
                    .where((a) => [
                          'scheduled',
                          'waiting',
                          'called',
                          'checked_in'
                        ].contains(a.status))
                    .toList(),
                emptyMessage: 'No upcoming appointments',
              ),
              _buildAppointmentList(
                provider.appointments
                    .where((a) => a.status == 'completed')
                    .toList(),
                emptyMessage: 'No completed appointments',
              ),
              _buildAppointmentList(
                provider.appointments
                    .where((a) => ['cancelled', 'no_show', 'rescheduled']
                        .contains(a.status))
                    .toList(),
                emptyMessage: 'No cancelled appointments',
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppointmentList(List<AppointmentModel> appointments,
      {required String emptyMessage}) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 70, color: AppTheme.textSecondary),
            const SizedBox(height: 15),
            Text(
              emptyMessage,
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          return AppointmentCard(
            appointment: appointments[index],
            onTap: () => _showAppointmentDetails(appointments[index]),
          );
        },
      ),
    );
  }

  void _showAppointmentDetails(AppointmentModel appointment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _AppointmentDetailSheet(
        appointment: appointment,
        onCancel: () async {
          Navigator.pop(context);
          await _cancelAppointment(appointment);
        },
      ),
    );
  }

  Future<void> _cancelAppointment(AppointmentModel appointment) async {
    final reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Appointment'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Reason for cancellation',
            hintText: 'Enter reason (optional)',
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No, Keep It'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerColor),
            child: const Text('Cancel Appointment'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = Provider.of<AppointmentProvider>(context, listen: false);
      final result = await provider.cancelAppointment(
        appointment.id,
        reasonController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Appointment cancelled'),
            backgroundColor: result['success']
                ? AppTheme.successColor
                : AppTheme.dangerColor,
          ),
        );
      }
    }
  }
}

class _AppointmentDetailSheet extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback onCancel;

  const _AppointmentDetailSheet({
    required this.appointment,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final canCancel = ['scheduled', 'waiting'].contains(appointment.status);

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
              // Handle Bar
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
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      appointment.ticketNumber ?? 'N/A',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${appointment.statusIcon} ${appointment.statusLabel}',
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Details
              _buildDetailRow(Icons.person, 'Doctor',
                  'Dr. ${appointment.doctor?.name ?? 'N/A'}'),
              _buildDetailRow(
                  Icons.calendar_today,
                  'Date',
                  DateFormat('EEEE, MMM d, yyyy')
                      .format(appointment.appointmentDate)),
              _buildDetailRow(Icons.access_time, 'Time',
                  DateFormat('hh:mm a').format(appointment.appointmentDate)),
              _buildDetailRow(
                  Icons.medical_services,
                  'Type',
                  appointment.appointmentType
                      .replaceAll('_', ' ')
                      .toUpperCase()),
              _buildDetailRow(
                  Icons.priority_high, 'Priority', appointment.priorityLabel),

              if (appointment.symptoms != null &&
                  appointment.symptoms!.isNotEmpty)
                _buildDetailRow(Icons.medical_information, 'Symptoms',
                    appointment.symptoms!),

              if (appointment.reasonForVisit != null &&
                  appointment.reasonForVisit!.isNotEmpty)
                _buildDetailRow(
                    Icons.info, 'Reason', appointment.reasonForVisit!),

              if (appointment.queuePosition != null)
                _buildDetailRow(Icons.format_list_numbered, 'Queue Position',
                    '#${appointment.queuePosition}'),

              if (appointment.estimatedWaitTime != null)
                _buildDetailRow(Icons.hourglass_top, 'Est. Wait',
                    '${appointment.estimatedWaitTime} minutes'),

              const SizedBox(height: 20),

              // Actions
              if (canCancel)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: onCancel,
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancel Appointment'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.dangerColor,
                      side: const BorderSide(color: AppTheme.dangerColor),
                    ),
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
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
