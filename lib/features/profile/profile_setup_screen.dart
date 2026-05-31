import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/repositories/user_repository.dart';
import 'models/user_profile.dart';
import 'models/medical_info.dart';
import 'models/emergency_contact.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userRepository = UserRepository();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  
  // Medical
  String _selectedBlood = 'Unknown';
  final _allergiesController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _conditionsController = TextEditingController();

  // Contact placeholders
  final _contactName1Controller = TextEditingController();
  final _contactPhone1Controller = TextEditingController();
  final _contactRelation1Controller = TextEditingController();

  final List<String> _bloodTypes = ['Unknown', 'O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _allergiesController.dispose();
    _medicationsController.dispose();
    _conditionsController.dispose();
    _contactName1Controller.dispose();
    _contactPhone1Controller.dispose();
    _contactRelation1Controller.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    // Save Profile
    final userProfile = UserProfile(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
    );
    await _userRepository.saveUserProfile(userProfile);

    // Save Medical
    final medicalInfo = MedicalInfo(
      bloodType: _selectedBlood,
      allergies: _allergiesController.text.trim(),
      medications: _medicationsController.text.trim(),
      conditions: _conditionsController.text.trim(),
      notes: '',
    );
    await _userRepository.saveMedicalInfo(medicalInfo);

    // Save initial primary emergency contact if added
    if (_contactName1Controller.text.isNotEmpty && _contactPhone1Controller.text.isNotEmpty) {
      final contact = EmergencyContact(
        id: 'con_${DateTime.now().millisecondsSinceEpoch}',
        name: _contactName1Controller.text.trim(),
        phone: _contactPhone1Controller.text.trim(),
        relation: _contactRelation1Controller.text.trim().isNotEmpty 
            ? _contactRelation1Controller.text.trim()
            : 'Family',
      );
      await _userRepository.saveEmergencyContacts([contact]);
    }

    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile Setup'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
            children: [
              Text(
                'Let\'s build your profile',
                style: AppTextStyles.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'This information is stored strictly locally on your device and shared with emergency responders during an SOS trigger.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 24),

              // SECTION 1: Personal Info
              _buildSectionHeader('1. Personal Details'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  hintText: 'e.g. John Doe',
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Name required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number *',
                  hintText: 'e.g. +91 9876543210',
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Phone number required' : null,
              ),
              const SizedBox(height: 24),

              // SECTION 2: Medical Info
              _buildSectionHeader('2. Medical Profile'),
              const SizedBox(height: 12),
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
                decoration: const InputDecoration(labelText: 'Blood Type'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _allergiesController,
                decoration: const InputDecoration(
                  labelText: 'Allergies (if any)',
                  hintText: 'e.g. Penicillin, Peanuts',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _conditionsController,
                decoration: const InputDecoration(
                  labelText: 'Medical Conditions',
                  hintText: 'e.g. Asthma, Diabetes, Heart condition',
                ),
              ),
              const SizedBox(height: 24),

              // SECTION 3: Primary Emergency Contact
              _buildSectionHeader('3. Primary Emergency Contact'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactName1Controller,
                decoration: const InputDecoration(
                  labelText: 'Contact Name *',
                  hintText: 'e.g. Jane Doe (Spouse)',
                ),
                validator: (val) {
                  if (_contactPhone1Controller.text.isNotEmpty && (val == null || val.trim().isEmpty)) {
                    return 'Contact name required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contactPhone1Controller,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Contact Phone *',
                  hintText: 'e.g. +91 9988776655',
                ),
                validator: (val) {
                  if (_contactName1Controller.text.isNotEmpty && (val == null || val.trim().isEmpty)) {
                    return 'Contact phone required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contactRelation1Controller,
                decoration: const InputDecoration(
                  labelText: 'Relationship',
                  hintText: 'e.g. Spouse, Father, Friend',
                ),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _saveProfile,
                child: const Text('Save and Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String text) {
    return Text(
      text,
      style: AppTextStyles.titleLarge.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
