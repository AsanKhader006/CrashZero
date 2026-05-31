import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/database/local_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

class ExchangeInfoScreen extends StatefulWidget {
  const ExchangeInfoScreen({super.key});

  @override
  State<ExchangeInfoScreen> createState() => _ExchangeInfoScreenState();
}

class _ExchangeInfoScreenState extends State<ExchangeInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _driverNameController = TextEditingController();
  final _driverPhoneController = TextEditingController();
  final _plateController = TextEditingController();
  final _insuranceCompanyController = TextEditingController();
  final _insurancePolicyController = TextEditingController();
  List<Map<String, dynamic>> _savedRecords = [];

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final records = await LocalDatabase.instance.getExchangeInfo();
    setState(() {
      _savedRecords = records;
    });
  }

  @override
  void dispose() {
    _driverNameController.dispose();
    _driverPhoneController.dispose();
    _plateController.dispose();
    _insuranceCompanyController.dispose();
    _insurancePolicyController.dispose();
    super.dispose();
  }

  void _saveDetails() async {
    if (!_formKey.currentState!.validate()) return;
    
    final id = const Uuid().v4();
    final info = {
      'id': id,
      'driver_name': _driverNameController.text.trim(),
      'driver_phone': _driverPhoneController.text.trim(),
      'license_plate': _plateController.text.trim(),
      'insurance_company': _insuranceCompanyController.text.trim(),
      'insurance_policy': _insurancePolicyController.text.trim(),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    await LocalDatabase.instance.saveExchangeInfo(info);
    
    _driverNameController.clear();
    _driverPhoneController.clear();
    _plateController.clear();
    _insuranceCompanyController.clear();
    _insurancePolicyController.clear();
    
    _loadRecords();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Details saved successfully.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _deleteRecord(String id) async {
    await LocalDatabase.instance.deleteExchangeInfo(id);
    _loadRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Exchange Details'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
            children: [
              Text(
                'Record Other Driver Details',
                style: AppTextStyles.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Gather details from other drivers involved in the incident to file complete insurance reports.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 24),

              // Forms
              TextFormField(
                controller: _driverNameController,
                decoration: const InputDecoration(
                  labelText: 'Driver Full Name',
                  hintText: 'e.g. Robert Smith',
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Driver name required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _driverPhoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Driver Phone Number',
                  hintText: 'e.g. +91 9988776655',
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Phone number required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _plateController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle License Plate',
                  hintText: 'e.g. TN-07-CS-1234',
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'License plate required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _insuranceCompanyController,
                decoration: const InputDecoration(
                  labelText: 'Insurance Agency',
                  hintText: 'e.g. United India Insurance',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _insurancePolicyController,
                decoration: const InputDecoration(
                  labelText: 'Policy Identification Number',
                  hintText: 'e.g. POL-987654321',
                ),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _saveDetails,
                child: const Text('Save Details'),
              ),
              const SizedBox(height: 32),
              if (_savedRecords.isNotEmpty) ...[
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Saved Records',
                  style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ..._savedRecords.map((record) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(record['driver_name'], style: AppTextStyles.titleMedium),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Phone: ${record['driver_phone']}', style: AppTextStyles.bodySmall),
                          Text('Plate: ${record['license_plate']}', style: AppTextStyles.bodySmall),
                          if (record['insurance_company'] != null && record['insurance_company'].toString().trim().isNotEmpty)
                            Text('Insurance: ${record['insurance_company']}', style: AppTextStyles.bodySmall),
                          if (record['insurance_policy'] != null && record['insurance_policy'].toString().trim().isNotEmpty)
                            Text('Policy: ${record['insurance_policy']}', style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                      onPressed: () => _deleteRecord(record['id']),
                    ),
                  ),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
