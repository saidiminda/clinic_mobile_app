// lib/screens/pharmacist/dispense_screen.dart

import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';

class DispenseScreen extends StatefulWidget {
  final int appointmentId;

  const DispenseScreen({super.key, required this.appointmentId});

  @override
  State<DispenseScreen> createState() => _DispenseScreenState();
}

class _DispenseScreenState extends State<DispenseScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _appointment;
  List<Map<String, dynamic>> _prescriptions = [];
  List<Map<String, dynamic>> _selectedItems = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadDispenseData();
  }

  Future<void> _loadDispenseData() async {
    setState(() => _isLoading = true);
    try {
      // Fetch appointment info and prescriptions
      final prescriptions = await _api.getPrescriptions(status: 'pending');

      setState(() {
        _prescriptions = prescriptions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) _showError('Error: $e');
    }
  }

  Future<void> _loadBatchesForPrescription(
      Map<String, dynamic> prescription) async {
    // Simulate loading batches from API
    // return [];
  }

  Future<void> _dispenseMedication() async {
    if (_selectedItems.isEmpty) {
      _showError('Please add items to dispense');
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _api.dispenseMedication(
        appointmentId: widget.appointmentId,
        items: _selectedItems,
      );

      if (mounted) {
        _showSuccess('Medication dispensed successfully!');
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() => _isSaving = false);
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dispense Medication'),
        backgroundColor: AppTheme.successColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.successColor.withOpacity(0.3),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: AppTheme.successColor),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Select a batch for each prescription and enter quantity to dispense.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Prescription Items
                  if (_prescriptions.isEmpty)
                    _buildEmptyState()
                  else
                    ..._prescriptions.map(
                      (p) => _buildPrescriptionCard(p),
                    ),

                  const SizedBox(height: 20),

                  // Action Buttons
                  CustomButton(
                    text: 'Confirm Dispense',
                    onPressed: _dispenseMedication,
                    isLoading: _isSaving,
                    icon: Icons.check_circle,
                    color: AppTheme.successColor,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPrescriptionCard(Map<String, dynamic> prescription) {
    final product = prescription['product'] ?? {};
    final quantity = prescription['quantity'] ?? 0;
    final dosage = prescription['dosage'] ?? '';
    final instructions = prescription['instructions'] ?? '';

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.medication,
                  color: AppTheme.successColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['name'] ?? 'Medicine',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    if (product['strength'] != null)
                      Text(
                        product['strength'],
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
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

          // Details
          _buildDetailRow('Prescribed Quantity', '$quantity'),
          _buildDetailRow('Dosage', dosage),
          _buildDetailRow('Instructions', instructions),
          const SizedBox(height: 12),

          // Dispense Controls
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dispense Quantity',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Enter quantity',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        isDense: true,
                      ),
                      onChanged: (value) {
                        final qty = double.tryParse(value) ?? 0;
                        setState(() {
                          _updateSelectedItem(
                            prescription['id'],
                            qty,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  _showBatchDialog(prescription);
                },
                icon: const Icon(Icons.inventory, size: 16),
                label: const Text('Select Batch'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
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

  void _updateSelectedItem(int prescriptionId, double quantity) {
    final index = _selectedItems
        .indexWhere((i) => i['prescription_id'] == prescriptionId);

    if (index >= 0) {
      if (quantity > 0) {
        _selectedItems[index]['quantity'] = quantity;
      } else {
        _selectedItems.removeAt(index);
      }
    } else if (quantity > 0) {
      _selectedItems.add({
        'prescription_id': prescriptionId,
        'quantity': quantity,
        'batch_id': null,
      });
    }
  }

  void _showBatchDialog(Map<String, dynamic> prescription) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Batch - ${prescription['product']?['name']}'),
        content: const Text(
          'Available batches will be shown here. This is a demo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          Icon(
            Icons.medication_outlined,
            size: 80,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'No pending prescriptions',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}