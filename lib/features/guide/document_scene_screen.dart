import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../core/database/local_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

class DocumentSceneScreen extends StatefulWidget {
  const DocumentSceneScreen({super.key});

  @override
  State<DocumentSceneScreen> createState() => _DocumentSceneScreenState();
}

class _DocumentSceneScreenState extends State<DocumentSceneScreen> {
  final ImagePicker _picker = ImagePicker();
  List<Map<String, dynamic>> _capturedImages = [];

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    final photos = await LocalDatabase.instance.getAccidentPhotos();
    setState(() {
      _capturedImages = photos;
    });
  }

  void _captureImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        final id = const Uuid().v4();
        final photoData = {
          'id': id,
          'file_path': image.path,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        };
        await LocalDatabase.instance.saveAccidentPhoto(photoData);
        _loadPhotos();
      }
    } catch (e) {
      // Handle camera permissions or hardware error
    }
  }

  void _deletePhoto(String id) async {
    await LocalDatabase.instance.deleteAccidentPhoto(id);
    _loadPhotos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Accident Documentation'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Document the Scene',
                style: AppTextStyles.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Capture clear photos of vehicle damage, crash position, and landmarks. Photos are stored securely in your local media gallery.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 24),

              // Image capture buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _captureImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
                      label: const Text('TAKE PHOTO'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _captureImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_rounded),
                      label: const Text('GALLERY'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),

              Text(
                'Captured Proof (${_capturedImages.length})',
                style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Gallery grid
              Expanded(
                child: _capturedImages.isEmpty
                    ? Center(
                        child: Text(
                          'No images captured yet.',
                          style: AppTextStyles.bodyMedium,
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _capturedImages.length,
                        itemBuilder: (context, index) {
                          final photo = _capturedImages[index];
                          return Stack(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => Dialog(
                                      backgroundColor: Colors.transparent,
                                      insetPadding: const EdgeInsets.all(8),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          InteractiveViewer(
                                            child: Image.file(File(photo['file_path'])),
                                          ),
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: IconButton(
                                              icon: const Icon(Icons.close, color: Colors.white, size: 32),
                                              onPressed: () => Navigator.of(context).pop(),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: double.infinity,
                                  height: double.infinity,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.border),
                                    image: DecorationImage(
                                      image: FileImage(File(photo['file_path'])),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: InkWell(
                                  onTap: () => _deletePhoto(photo['id']),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                                  ),
                                ),
                              ),
                            ],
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
