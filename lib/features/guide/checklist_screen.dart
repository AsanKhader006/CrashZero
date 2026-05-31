import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final List<ChecklistItem> _items = [
    ChecklistItem(
      title: 'Ensure Personal Safety',
      description: 'Turn on hazard warning lights. Set up a reflective warning triangle behind your vehicle (50-100m). Put on high-visibility vest if available.',
    ),
    ChecklistItem(
      title: 'Assess Injuries & Call Responders',
      description: 'Quickly evaluate yourself and others for trauma. Call 112 (or 108/100) immediately if medical or police assistance is needed.',
    ),
    ChecklistItem(
      title: 'Provide Essential First Aid',
      description: 'Apply direct pressure on bleeding wounds. Open airways of unconscious patients. Do not move injured individuals unless there is immediate danger of fire or explosion.',
    ),
    ChecklistItem(
      title: 'Document Crash Scene details',
      description: 'Take photos of vehicle damage, license plates, road hazards, traffic signals, and skid marks before vehicles are moved.',
    ),
    ChecklistItem(
      title: 'Exchange Driver Credentials',
      description: 'Collect driver names, phone numbers, vehicle registrations, and insurance policy details from other parties involved.',
    ),
    ChecklistItem(
      title: 'Report Incident to Authorities',
      description: 'File a report with the nearest local police jurisdiction. Note down officer names and get copies of the accident report/FIR.',
    ),
  ];

  double get _progress => _items.where((i) => i.checked).length / _items.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Scene Checklist'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            Padding(
              padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progress Tracker', style: AppTextStyles.labelMedium),
                      Text('${(_progress * 100).toStringAsFixed(0)}% Done', style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: AppColors.surfaceLight,
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
            
            const Divider(),

            // List of Checklist items
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: CheckboxListTile(
                      activeColor: AppColors.primary,
                      title: Text(
                        '${index + 1}. ${item.title}',
                        style: AppTextStyles.titleMedium.copyWith(
                          decoration: item.checked ? TextDecoration.lineThrough : null,
                          color: item.checked ? AppColors.textSecondary : AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          item.description,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      value: item.checked,
                      onChanged: (val) {
                        setState(() {
                          item.checked = val ?? false;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChecklistItem {
  final String title;
  final String description;
  bool checked;

  ChecklistItem({
    required this.title,
    required this.description,
    this.checked = false,
  });
}
