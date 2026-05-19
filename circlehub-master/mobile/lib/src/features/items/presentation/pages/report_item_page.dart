import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/items_provider.dart';

class ReportItemPage extends ConsumerStatefulWidget {
  const ReportItemPage({super.key});

  @override
  ConsumerState<ReportItemPage> createState() => _ReportItemPageState();
}

class _ReportItemPageState extends ConsumerState<ReportItemPage> {
  int _currentStep = 0;

  // Form Fields
  String _type = 'lost';
  String _category = AppConstants.itemCategories.first;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locCtrl = TextEditingController();
  final List<XFile> _images = [];
  bool _isUploading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locCtrl.dispose();
    super.dispose();
  }

  // ─── Image Handling ─────────────────────────────────────────────────────────

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: source,
      imageQuality: 70, // Preliminary compression by picker
    );

    if (image != null) {
      setState(() => _images.add(image));
    }
  }

  Future<List<String>> _processImages() async {
    final List<String> base64Images = [];

    for (final xfile in _images) {
      final filePath = xfile.path;
      final targetPath = '${filePath}_compressed.jpg';

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        filePath,
        targetPath,
        quality: 60,
        format: CompressFormat.jpeg,
      );

      if (compressedFile != null) {
        final bytes = await File(compressedFile.path).readAsBytes();
        base64Images.add('data:image/jpeg;base64,${base64.encode(bytes)}');
        
        // Clean up temp file
        try {
          await File(compressedFile.path).delete();
        } catch (_) {}
      }
    }

    return base64Images;
  }

  // ─── Submission ────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    setState(() => _isUploading = true);

    try {
      final base64Images = await _processImages();

      final data = {
        'type': _type,
        'category': _category,
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'location': _locCtrl.text.trim(),
        'images': base64Images,
        'status': 'active',
      };

      await ref.read(reportItemProvider.notifier).submit(data);

      final state = ref.read(reportItemProvider);
      if (state.hasValue && state.value != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item reported successfully!'),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
        }
      } else if (state.hasError) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error.toString()),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  // ─── Stepper Logic ──────────────────────────────────────────────────────────

  void _next() {
    if (_currentStep < 3) {
      if (_currentStep == 0) {
        if (_titleCtrl.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter a title')),
          );
          return;
        }
      }
      if (_currentStep == 1) {
        if (_descCtrl.text.trim().isEmpty || _locCtrl.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Description and Location are required')),
          );
          return;
        }
      }
      setState(() => _currentStep++);
    } else {
      _submit();
    }
  }

  void _back() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Item'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // ─── Progress Indicator ──────────────────────────────────────────
          _StepProgress(current: _currentStep),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_currentStep == 0) _Step1(
                    type: _type,
                    category: _category,
                    titleCtrl: _titleCtrl,
                    onTypeChanged: (v) => setState(() => _type = v),
                    onCategoryChanged: (v) => setState(() => _category = v),
                  ),
                  if (_currentStep == 1) _Step2(
                    descCtrl: _descCtrl,
                    locCtrl: _locCtrl,
                  ),
                  if (_currentStep == 2) _Step3(
                    images: _images,
                    onPick: _pickImage,
                    onRemove: (i) => setState(() => _images.removeAt(i)),
                  ),
                  if (_currentStep == 3) _Step4(
                    type: _type,
                    category: _category,
                    title: _titleCtrl.text,
                    desc: _descCtrl.text,
                    loc: _locCtrl.text,
                    imageCount: _images.length,
                  ),
                ],
              ),
            ),
          ),

          // ─── Bottom Actions ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isUploading ? null : _back,
                      child: const Text('Back'),
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isUploading ? null : _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentStep == 3 ? AppColors.success : AppColors.primary,
                    ),
                    child: _isUploading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(_currentStep == 3 ? 'Submit Report' : 'Continue'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Step Widgets ─────────────────────────────────────────────────────────────

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.current});
  final int current;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: List.generate(4, (i) {
          final isActive = i <= current;
          final isCurrent = i == current;
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.primary
                        : (isActive ? AppColors.primary.withValues(alpha: 0.2) : Colors.transparent),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isActive ? AppColors.primary : AppColors.lightBorder,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: isCurrent
                        ? Text('${i + 1}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold))
                        : (isActive
                            ? const Icon(Icons.check,
                                size: 14, color: AppColors.primary)
                            : Text('${i + 1}',
                                style: const TextStyle(
                                    color: AppColors.lightTextHint,
                                    fontSize: 12))),
                  ),
                ),
                if (i < 3)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: i < current
                          ? AppColors.primary
                          : AppColors.lightBorder,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _Step1 extends StatelessWidget {
  const _Step1({
    required this.type,
    required this.category,
    required this.titleCtrl,
    required this.onTypeChanged,
    required this.onCategoryChanged,
  });

  final String type;
  final String category;
  final TextEditingController titleCtrl;
  final ValueChanged<String> onTypeChanged;
  final ValueChanged<String> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('What happened?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Select the type of report and give it a clear title.'),
        const SizedBox(height: 24),

        const Text('Report Type', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Row(
          children: [
            _TypeChip(
              label: 'Lost',
              icon: Icons.search_off_rounded,
              isSelected: type == 'lost',
              color: AppColors.danger,
              onTap: () => onTypeChanged('lost'),
            ),
            const SizedBox(width: 12),
            _TypeChip(
              label: 'Found',
              icon: Icons.check_circle_outline_rounded,
              isSelected: type == 'found',
              color: AppColors.success,
              onTap: () => onTypeChanged('found'),
            ),
            const SizedBox(width: 12),
            _TypeChip(
              label: 'Share',
              icon: Icons.volunteer_activism_rounded,
              isSelected: type == 'share',
              color: AppColors.info,
              onTap: () => onTypeChanged('share'),
            ),
          ],
        ),

        const SizedBox(height: 24),
        const Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: category,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          items: AppConstants.itemCategories.map((c) {
            return DropdownMenuItem(
              value: c,
              child: Text(c[0].toUpperCase() + c.substring(1)),
            );
          }).toList(),
          onChanged: (v) => onCategoryChanged(v!),
        ),

        const SizedBox(height: 24),
        const Text('Title', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        TextField(
          controller: titleCtrl,
          decoration: const InputDecoration(
            hintText: 'e.g. Blue Wallet near Science Annex',
          ),
        ),
      ],
    ).animate().fadeIn();
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: 200.ms,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: isSelected ? color : AppColors.lightBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : AppColors.lightTextHint),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                    color: isSelected ? color : AppColors.lightTextHint,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step2 extends StatelessWidget {
  const _Step2({required this.descCtrl, required this.locCtrl});
  final TextEditingController descCtrl;
  final TextEditingController locCtrl;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Details & Location', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Provide more context to help others identify the item.'),
        const SizedBox(height: 24),

        const Text('Description', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        TextField(
          controller: descCtrl,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Describe colors, brands, unique marks, etc.',
          ),
        ),

        const SizedBox(height: 24),
        const Text('Where was it?', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        TextField(
          controller: locCtrl,
          decoration: const InputDecoration(
            hintText: 'e.g. Central Library, 3rd Floor',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
      ],
    ).animate().fadeIn();
  }
}

class _Step3 extends StatelessWidget {
  const _Step3({
    required this.images,
    required this.onPick,
    required this.onRemove,
  });

  final List<XFile> images;
  final Function(ImageSource) onPick;
  final Function(int) onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Add Photos', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Real photos significantly increase the chance of recovery.'),
        const SizedBox(height: 24),

        if (images.isEmpty)
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: AppColors.lightSurface,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              border: Border.all(color: AppColors.lightBorder, style: BorderStyle.solid),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add_a_photo_outlined, size: 48, color: AppColors.lightTextHint),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () => onPick(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_rounded),
                      label: const Text('Camera'),
                    ),
                    const SizedBox(width: 16),
                    TextButton.icon(
                      onPressed: () => onPick(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_rounded),
                      label: const Text('Gallery'),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: images.length + 1,
            itemBuilder: (context, i) {
              if (i == images.length) {
                return GestureDetector(
                  onTap: () => onPick(ImageSource.gallery),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.lightBorder),
                    ),
                    child: const Icon(Icons.add_rounded, color: AppColors.primary),
                  ),
                );
              }
              return Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(images[i].path), fit: BoxFit.cover),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => onRemove(i),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
      ],
    ).animate().fadeIn();
  }
}

class _Step4 extends StatelessWidget {
  const _Step4({
    required this.type,
    required this.category,
    required this.title,
    required this.desc,
    required this.loc,
    required this.imageCount,
  });

  final String type;
  final String category;
  final String title;
  final String desc;
  final String loc;
  final int imageCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Review Report', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        
        _SummaryTile(label: 'Type', value: type.toUpperCase()),
        _SummaryTile(label: 'Category', value: category),
        _SummaryTile(label: 'Title', value: title),
        _SummaryTile(label: 'Location', value: loc),
        _SummaryTile(label: 'Description', value: desc),
        _SummaryTile(label: 'Photos', value: '$imageCount added'),
        
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.info),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'By submitting, you agree to provide accurate information.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn();
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.lightTextHint)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
