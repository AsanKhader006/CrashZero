import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/repositories/guide_repository.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  final _guideRepository = GuideRepository();
  List<FirstAidGuide> _guides = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGuides();
  }

  void _loadGuides() async {
    final list = await _guideRepository.getFirstAidGuides();
    setState(() {
      _guides = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Accident Response Guide'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
          children: [
            // Core Immediate Action Checklist
            Card(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                side: const BorderSide(color: AppColors.primary, width: 1.5),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                leading: const Icon(Icons.playlist_add_check_rounded, color: AppColors.primary, size: 36),
                title: Text(
                  'Immediate Accident Checklist',
                  style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Step-by-step guidance on what to do immediately at the crash scene.'),
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                onTap: () {
                  context.push('/checklist');
                },
              ),
            ),

            const SizedBox(height: 24),

            // Document scene card
            Text('Safety & Documentation Helpers', style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.85,
              children: [
                _buildHelperCard(
                  context,
                  'Capture Scene',
                  'Photo Documentation',
                  Icons.camera_alt_outlined,
                  AppColors.police,
                  () => context.push('/document-scene'),
                ),
                _buildHelperCard(
                  context,
                  'Exchange Info',
                  'Other Party Details',
                  Icons.contact_mail_outlined,
                  AppColors.towing,
                  () => context.push('/exchange-info'),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // First Aid Basics
            Text('First Aid Manual (Offline)', style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _guides.length,
                    itemBuilder: (context, index) {
                      final guide = _guides[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Text(
                            guide.illustration,
                            style: const TextStyle(fontSize: 24),
                          ),
                          title: Text(guide.title, style: AppTextStyles.titleMedium),
                          subtitle: Text(guide.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                          onTap: () {
                            context.push('/first-aid-detail?index=$index');
                          },
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelperCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color accent,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: accent, size: 28),
              const Spacer(),
              Text(title, style: AppTextStyles.titleMedium.copyWith(fontSize: 14)),
              Text(subtitle, style: AppTextStyles.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
