import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../shared_widgets/custom_back_button.dart';
import '../../shared_widgets/custom_text_field.dart';
import '../../shared_widgets/primary_button.dart';

class PostFoundItemScreen extends StatefulWidget {
  const PostFoundItemScreen({super.key});

  @override
  State<PostFoundItemScreen> createState() => _PostFoundItemScreenState();
}

class _PostFoundItemScreenState extends State<PostFoundItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _communityNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _finderNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _dateController = TextEditingController();

  static const _categories = <String>[
    'Phones',
    'Keys',
    'Tech',
    'Wallets',
    'Bags',
    'Documents',
    'Clothing',
    'Other',
  ];

  String? _selectedCategory;
  DateTime? _dateFound;
  Uint8List? _selectedImageBytes;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _communityNameController.dispose();
    _descriptionController.dispose();
    _finderNameController.dispose();
    _contactController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  String? _requiredValue(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image == null) return;

    final bytes = await image.readAsBytes();
    if (!mounted) return;
    setState(() => _selectedImageBytes = bytes);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _dateFound ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            surface: AppColors.card,
            onPrimary: Colors.white,
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );

    if (selected != null) {
      final day = selected.day.toString().padLeft(2, '0');
      final month = selected.month.toString().padLeft(2, '0');
      setState(() {
        _dateFound = selected;
        _dateController.text = '$day/$month/${selected.year}';
      });
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    if (_dateFound == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select the date found')),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Found item submitted'),
        content: const Text(
          'Your found-item report was submitted successfully in demo mode.',
          style: TextStyle(color: AppColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pushReplacementNamed(context, '/community-browse');
            },
            child: const Text('OK', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  Widget _photoArea() {
    return InkWell(
      onTap: _pickImage,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 150,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: _selectedImageBytes == null
            ? CustomPaint(
                painter: _DashedBorderPainter(),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 38,
                      color: AppColors.accent,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Add a photo',
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(_selectedImageBytes!, fit: BoxFit.cover),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text('Post a found item'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
            children: [
              _photoArea(),
              const SizedBox(height: 24),
              const Text(
                'Category',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((category) {
                  final isSelected = _selectedCategory == category;
                  return ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => _selectedCategory = category);
                    },
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.card,
                    side: BorderSide(
                      color: isSelected ? AppColors.accent : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : AppColors.secondaryText,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              CustomTextField(
                controller: _nameController,
                label: 'Item name',
                hint: 'e.g. Car keys with red tag',
                validator: (value) => _requiredValue(value, 'Item name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _locationController,
                label: 'Where did you find it?',
                hint: 'Location in this community',
                validator: (value) => _requiredValue(value, 'Location'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _communityNameController,
                label: 'Community name',
                hint: 'e.g. Ensia Campus',
                validator: (value) => _requiredValue(value, 'Community name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _dateController,
                label: 'Date found',
                hint: 'DD / MM / YYYY',
                readOnly: true,
                onTap: _pickDate,
                suffixIcon: const Icon(
                  Icons.calendar_today,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Colour, brand, anything that helps identify the item.',
                maxLines: 4,
                validator: (value) => _requiredValue(value, 'Description'),
              ),
              const SizedBox(height: 24),
              const Text(
                'Your contact info',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _finderNameController,
                label: 'Name',
                hint: 'Your name',
                validator: (value) => _requiredValue(value, 'Name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _contactController,
                label: 'Phone or email',
                hint: 'How the owner can reach you',
                keyboardType: TextInputType.emailAddress,
                validator: (value) => _requiredValue(value, 'Phone or email'),
              ),
              const SizedBox(height: 24),
              PrimaryButton(text: 'Post found item', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashWidth = 7.0;
    const dashSpace = 5.0;
    final rect = Offset.zero & size;

    void drawDashedLine(Offset start, Offset end) {
      final dx = end.dx - start.dx;
      final dy = end.dy - start.dy;
      final normalizedLength = dx == 0 ? dy.abs() : dx.abs();
      var distance = 0.0;
      while (distance < normalizedLength) {
        final next = (distance + dashWidth).clamp(0.0, normalizedLength);
        final startRatio = distance / normalizedLength;
        final endRatio = next / normalizedLength;
        canvas.drawLine(
          Offset(start.dx + dx * startRatio, start.dy + dy * startRatio),
          Offset(start.dx + dx * endRatio, start.dy + dy * endRatio),
          paint,
        );
        distance = next + dashSpace;
      }
    }

    drawDashedLine(rect.topLeft, rect.topRight);
    drawDashedLine(rect.topRight, rect.bottomRight);
    drawDashedLine(rect.bottomRight, rect.bottomLeft);
    drawDashedLine(rect.bottomLeft, rect.topLeft);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
