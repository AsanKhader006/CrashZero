import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'providers/profile_provider.dart';
import 'models/medical_info.dart';

class MedicalInfoScreen extends ConsumerStatefulWidget {
  const MedicalInfoScreen({super.key});

  @override
  ConsumerState<MedicalInfoScreen> createState() => _MedicalInfoScreenState();
}

class _MedicalInfoScreenState extends ConsumerState<MedicalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String _selectedBlood = 'Unknown';
  final _allergiesController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _conditionsController = TextEditingController();
  final _notesController = TextEditingController();

  final List<String> _bloodTypes = ['Unknown', 'O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  @override
  void initState() {
    super.initState();
    _loadMedical();
  }

  void _loadMedical() {
    final medical = ref.read(profileProvider).medicalInfo;
    if (medical != null) {
      setState(() {
        _selectedBlood = medical.bloodType;
        _allergiesController.text = medical.allergies;
        _medicationsController.text = medical.medications;
        _conditionsController.text = medical.conditions;
        _notesController.text = medical.notes;
      });
    }
  }

  @override
  void dispose() {
    _allergiesController.dispose();
    _medicationsController.dispose();
    _conditionsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveMedical() async {
    if (!_formKey.currentState!.validate()) return;

    final medical = MedicalInfo(
      bloodType: _selectedBlood,
      allergies: _allergiesController.text.trim(),
      medications: _medicationsController.text.trim(),
      conditions: _conditionsController.text.trim(),
      notes: _notesController.text.trim(),
    );

    await ref.read(profileProvider.notifier).saveMedical(medical);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medical details updated successfully.'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Medical Profile'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
            children: [
              Text(
                'Emergency Medical Profile',
                style: AppTextStyles.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'This info helps paramedics and responders treat you quickly during road accidents.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 24),

              DropdownButtonFormField<String>(
                initialValue: _selectedBlood,
                items: _bloodTypes
                    .map((blood) => DropdownMenuItem(value: blood, child: Text(blood)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedBlood = val ?? 'Unknown';
                  });
                },
                decoration: const InputDecoration(labelText: 'Blood Group'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _allergiesController,
                decoration: const InputDecoration(
                  labelText: 'Allergies',
                  hintText: 'e.g. Penicillin, Peanuts',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _medicationsController,
                decoration: const InputDecoration(
                  labelText: 'Regular Medications',
                  hintText: 'e.g. Insulin, Blood thinners',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _conditionsController,
                decoration: const InputDecoration(
                  labelText: 'Chronic Conditions',
                  hintText: 'e.g. Asthma, High Blood Pressure',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Emergency Medical Notes',
                  hintText: 'e.g. Contact Doctor Ravi (+91 9988776655) immediately.',
                ),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _saveMedical,
                child: const Text('Update Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
