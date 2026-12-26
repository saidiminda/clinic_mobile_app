// lib/screens/reception/queue_management.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class QueueManagementScreen extends StatefulWidget {
  const QueueManagementScreen({super.key});

  @override
  State<QueueManagementScreen> createState() => _QueueManagementScreenState();
}

class _QueueManagementScreenState extends State<QueueManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _api = ApiService();

  List<Map<String, dynamic>> _allAppointments = [];
  List<Map<String, dynamic>> _waitingQueue = [];
  List<Map<String, dynamic>> _calledQueue = [];
  List<Map<String, dynamic>> _inConsultation = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadQueue();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadQueue() async {
    setState(() => _isLoading = true);
    try {
      final queue = await _api.getQueue();
      setState(() {
        _allAppointments = queue;
        _waitingQueue = queue
            .where(
                (a) => a['status'] == 'waiting' || a['status'] == 'checked_in')
            .toList();
        _calledQueue = queue.where((a) => a['status'] == 'called').toList();
        _inConsultation =
            queue.where((a) => a['status'] == 'in_consultation').toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) _showError('Error: $e');
    }
  }

  Future<void> _checkInPatient(int appointmentId) async {
    try {
      // Implementation would call check-in endpoint
      await _api.startConsultation(appointmentId);
      _loadQueue();
      _showSuccess('Patient checked in!');
    } catch (e) {
      _showError('Error: $e');
    }
  }

  Future<void> _sendToPharmacy(int appointmentId) async {
    try {
      await _api.sendToPharmacy(appointmentId);
      _loadQueue();
      _showSuccess('Patient sent to pharmacy!');
    } catch (e) {
      _showError('Error: $e');
    }
  }

  Future<void> _sendToLab(int appointmentId, String testType) async {
    try {
      await _api.sendToLab(
        appointmentId: appointmentId,
        testType: testType,
      );
      _loadQueue();
      _showSuccess('Patient sent to lab!');
    } catch (e) {
      _showError('Error: $e');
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

  List<Map<String, dynamic>> _filtered(List<Map<String, dynamic>> list) {
    if (_searchQuery.isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list.where((a) {
      final name = (a['patient']?['name'] ?? '').toString().toLowerCase();
      final ticket = (a['ticket_number'] ?? '').toString().toLowerCase();
      return name.contains(q) || ticket.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Queue Management'),
        backgroundColor: AppTheme.accentColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadQueue,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: '⏳ Waiting (${_waitingQueue.length})'),
            Tab(text: '📞 Called (${_calledQueue.length})'),
            Tab(text: '👨‍⚕️ Consulting (${_inConsultation.length})'),
            Tab(text: '📋 All (${_allAppointments.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search by name or ticket...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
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
                      _buildQueueList(_filtered(_waitingQueue), 'waiting'),
                      _buildQueueList(_filtered(_calledQueue), 'called'),
                      _buildQueueList(_filtered(_inConsultation), 'consulting'),
                      _buildQueueList(_filtered(_allAppointments), 'all'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildQueueList(List<Map<String, dynamic>> list, String type) {
    if (list.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadQueue,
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
      onRefresh: _loadQueue,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (context, i) => _buildQueueCard(list[i], type),
      ),
    );
  }

  Widget _buildQueueCard(Map<String, dynamic> appointment, String type) {
    final patient = appointment['patient'] ?? {};
    final doctor = appointment['doctor'] ?? {};
    final status = appointment['status'] ?? 'waiting';
    final priority = appointment['priority'] ?? 'normal';

    Color statusColor = AppTheme.warningColor;
    String statusLabel = 'Waiting';

    switch (status) {
      case 'checked_in':
        statusColor = AppTheme.infoColor;
        statusLabel = 'Checked In';
        break;
      case 'called':
        statusColor = AppTheme.infoColor;
        statusLabel = 'Called';
        break;
      case 'in_consultation':
        statusColor = AppTheme.primaryColor;
        statusLabel = 'With Doctor';
        break;
      case 'pharmacy':
        statusColor = AppTheme.successColor;
        statusLabel = 'At Pharmacy';
        break;
      case 'lab':
        statusColor = Colors.deepPurple;
        statusLabel = 'In Lab';
        break;
      case 'completed':
        statusColor = AppTheme.successColor;
        statusLabel = 'Completed';
        break;
    }

    Color priorityColor = AppTheme.textSecondary;
    if (priority == 'urgent') priorityColor = AppTheme.warningColor;
    if (priority == 'emergency') priorityColor = AppTheme.dangerColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: priority != 'normal'
              ? priorityColor.withOpacity(0.4)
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
          Row(
            children: [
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
                  appointment['ticket_number'] ?? 'N/A',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient['name'] ?? 'Unknown',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      patient['phone'] ?? '',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (priority != 'normal') ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: priorityColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        priority.toUpperCase(),
                        style: TextStyle(
                          color: priorityColor,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.medical_services,
                size: 14,
                color: AppTheme.textSecondary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Dr. ${doctor['name'] ?? 'N/A'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              if (appointment['queue_position'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.infoColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Position: #${appointment['queue_position']}',
                    style: const TextStyle(
                      color: AppTheme.infoColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          if (type != 'all') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (status == 'waiting' || status == 'checked_in')
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _checkInPatient(appointment['id']),
                      icon: const Icon(Icons.play_arrow, size: 16),
                      label: const Text('Start'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successColor,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                if (status == 'in_consultation') ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _sendToPharmacy(appointment['id']),
                      icon: const Icon(Icons.medication, size: 16),
                      label: const Text('Pharmacy'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successColor,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showLabDialog(appointment['id']),
                      icon: const Icon(Icons.science, size: 16),
                      label: const Text('Lab'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showLabDialog(int appointmentId) {
    final testTypeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send to Lab'),
        content: TextField(
          controller: testTypeController,
          decoration: const InputDecoration(
            labelText: 'Test Type',
            hintText: 'e.g., Blood Test',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _sendToLab(
                appointmentId,
                testTypeController.text.trim().isEmpty
                    ? 'General'
                    : testTypeController.text.trim(),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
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
      case 'consulting':
        message = 'No patients in consultation';
        icon = Icons.medical_services_outlined;
        break;
      default:
        message = 'No appointments';
        icon = Icons.list_alt;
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
        ],
      ),
    );
  }
}
