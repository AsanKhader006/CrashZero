import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'providers/profile_provider.dart';
import 'models/emergency_contact.dart';

class EmergencyContactsScreen extends ConsumerStatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  ConsumerState<EmergencyContactsScreen> createState() => _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends ConsumerState<EmergencyContactsScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _relationController = TextEditingController();

  void _addContact() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Emergency Contact'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _relationController,
                decoration: const InputDecoration(labelText: 'Relationship'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () async {
                final name = _nameController.text.trim();
                final phone = _phoneController.text.trim();
                final rel = _relationController.text.trim();
                final navigator = Navigator.of(context);

                if (name.isNotEmpty && phone.isNotEmpty) {
                  final newContact = EmergencyContact(
                    id: 'con_${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    phone: phone,
                    relation: rel.isNotEmpty ? rel : 'Family',
                  );

                  final contacts = List<EmergencyContact>.from(ref.read(profileProvider).contacts);
                  contacts.add(newContact);

                  await ref.read(profileProvider.notifier).saveContacts(contacts);

                  _nameController.clear();
                  _phoneController.clear();
                  _relationController.clear();
                  
                  if (mounted) navigator.pop();
                }
              },
              child: const Text('ADD'),
            ),
          ],
        );
      },
    );
  }

  void _removeContact(String id) async {
    final contacts = List<EmergencyContact>.from(ref.read(profileProvider).contacts);
    contacts.removeWhere((c) => c.id == id);
    await ref.read(profileProvider.notifier).saveContacts(contacts);
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addContact,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('My Emergency Contacts', style: AppTextStyles.headlineLarge),
              const SizedBox(height: 8),
              Text(
                'Please configure between 3 and 10 emergency contacts. These individuals are broadcast coordinates automatically during SOS triggers.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 24),

              Expanded(
                child: profileState.contacts.isEmpty
                    ? Center(
                        child: Text(
                          'No emergency contacts configured yet.',
                          style: AppTextStyles.bodyMedium,
                        ),
                      )
                    : ListView.builder(
                        itemCount: profileState.contacts.length,
                        itemBuilder: (context, index) {
                          final c = profileState.contacts[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primarySurface,
                                child: Text(
                                  c.name[0].toUpperCase(),
                                  style: const TextStyle(color: AppColors.primary),
                                ),
                              ),
                              title: Text(c.name, style: AppTextStyles.titleMedium),
                              subtitle: Text('${c.phone} (${c.relation})'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                                onPressed: () => _removeContact(c.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
