// lib/screens/pharmacist/receive_stock_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class ReceiveStockScreen extends StatefulWidget {
  const ReceiveStockScreen({super.key});

  @override
  State<ReceiveStockScreen> createState() => _ReceiveStockScreenState();
}

class _ReceiveStockScreenState extends State<ReceiveStockScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();

  final _batchNumberController = TextEditingController();
  final _quantityController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _notesController = TextEditingController();

  List<Map<String, dynamic>> _products = [];
  int? _selectedProductId;
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 365));
  DateTime _manufactureDate = DateTime.now();
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _generateBatchNumber();
  }

  @override
  void dispose() {
    _batchNumberController.dispose();
    _quantityController.dispose();
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await _api.getProducts();
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) _showError('Error loading products: $e');
    }
  }

  void _generateBatchNumber() {
    final now = DateTime.now();
    final date =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final random =
        DateTime.now().millisecondsSinceEpoch.toString().substring(8);
    _batchNumberController.text = 'BATCH-$date-$random';
  }

  Future<void> _selectDate(bool isExpiry) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isExpiry
          ? DateTime.now().add(const Duration(days: 365))
          : DateTime.now(),
      firstDate: isExpiry ? DateTime.now() : DateTime(2000),
      lastDate: DateTime(2050),
    );

    if (picked != null) {
      setState(() {
        if (isExpiry) {
          _expiryDate = picked;
        } else {
          _manufactureDate = picked;
        }
      });
    }
  }

  Future<void> _receiveStock() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProductId == null) {
      _showError('Please select a product');
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _api.receiveStock(
        productId: _selectedProductId!,
        batchNumber: _batchNumberController.text.trim(),
        quantity: double.parse(_quantityController.text),
        purchasePrice: double.parse(_purchasePriceController.text),
        sellingPrice: double.parse(_sellingPriceController.text),
        expiryDate: DateFormat('yyyy-MM-dd').format(_expiryDate),
        notes: _notesController.text.trim(),
      );

      if (mounted) {
        _showSuccess('Stock received successfully!');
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
        title: const Text('Receive Stock'),
        backgroundColor: AppTheme.successColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
                        color: AppTheme.successColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.successColor.withOpacity(0.3),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppTheme.successColor,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Enter the batch details for the new stock received.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Product Selection
                    _buildSectionTitle(
                      'Product',
                      Icons.medication,
                      AppTheme.successColor,
                    ),
                    const SizedBox(height: 12),

                    DropdownButtonFormField<int>(
                      initialValue: _selectedProductId,
                      decoration: InputDecoration(
                        labelText: 'Select Product *',
                        prefixIcon: const Icon(Icons.medication_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: _products
                          .map((p) => DropdownMenuItem<int>(
                                value: p['id'],
                                child: Text(
                                  '${p['name']} (${p['code'] ?? 'N/A'})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedProductId = v),
                      validator: (v) => v == null ? 'Product required' : null,
                    ),
                    const SizedBox(height: 20),

                    // Batch Info
                    _buildSectionTitle(
                      'Batch Information',
                      Icons.inventory,
                      AppTheme.infoColor,
                    ),
                    const SizedBox(height: 12),

                    CustomTextField(
                      controller: _batchNumberController,
                      label: 'Batch Number *',
                      hint: 'Enter batch number',
                      prefixIcon: Icons.qr_code,
                      validator: (v) => v?.isEmpty == true ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),

                    CustomTextField(
                      controller: _quantityController,
                      label: 'Quantity *',
                      hint: 'Enter quantity',
                      prefixIcon: Icons.numbers,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v?.isEmpty == true) return 'Required';
                        if (double.tryParse(v!) == null) {
                          return 'Invalid number';
                        }
                        if (double.parse(v) <= 0) {
                          return 'Must be > 0';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Dates
                    _buildSectionTitle(
                      'Dates',
                      Icons.calendar_today,
                      AppTheme.warningColor,
                    ),
                    const SizedBox(height: 12),

                    _buildDatePicker(
                      label: 'Manufacture Date',
                      date: _manufactureDate,
                      onTap: () => _selectDate(false),
                      color: AppTheme.infoColor,
                    ),
                    const SizedBox(height: 12),

                    _buildDatePicker(
                      label: 'Expiry Date *',
                      date: _expiryDate,
                      onTap: () => _selectDate(true),
                      color: AppTheme.dangerColor,
                    ),
                    const SizedBox(height: 20),

                    // Pricing
                    _buildSectionTitle(
                      'Pricing',
                      Icons.attach_money,
                      AppTheme.accentColor,
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _purchasePriceController,
                            label: 'Purchase Price *',
                            hint: 'KES',
                            prefixIcon: Icons.shopping_cart_outlined,
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v?.isEmpty == true) return 'Required';
                              if (double.tryParse(v!) == null) {
                                return 'Invalid';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            controller: _sellingPriceController,
                            label: 'Selling Price *',
                            hint: 'KES',
                            prefixIcon: Icons.sell_outlined,
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v?.isEmpty == true) return 'Required';
                              if (double.tryParse(v!) == null) {
                                return 'Invalid';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Notes
                    CustomTextField(
                      controller: _notesController,
                      label: 'Notes',
                      hint: 'Additional notes (optional)',
                      prefixIcon: Icons.notes,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 30),

                    // Submit
                    CustomButton(
                      text: 'Receive Stock',
                      onPressed: _receiveStock,
                      isLoading: _isSaving,
                      icon: Icons.save,
                      color: AppTheme.successColor,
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
                          side: const BorderSide(
                            color: AppTheme.dividerColor,
                          ),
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

  Widget _buildDatePicker({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('MMM d, yyyy').format(date),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
