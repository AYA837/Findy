import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:typed_data';

import '../../core/constants/app_colors.dart';
import '../../shared_widgets/custom_back_button.dart';
import '../../shared_widgets/custom_text_field.dart';
import '../../shared_widgets/primary_button.dart';
import 'lost_item.dart';
import 'lost_item_validator.dart';
import 'category_selector.dart';
import 'photo_upload_area.dart';

class PostLostItemScreen extends StatefulWidget {
  const PostLostItemScreen({super.key});

  @override
  State<PostLostItemScreen> createState() => _PostLostItemScreenState();
}

class _PostLostItemScreenState extends State<PostLostItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _communityNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _dateController = TextEditingController();
  String? _selectedCategory;
  DateTime? _dateLost;
  Uint8List? _selectedImageBytes;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _communityNameController.dispose();
    _descriptionController.dispose();
    _contactNameController.dispose();
    _contactController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _dateLost ?? now,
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
      setState(() {
        _dateLost = selected;
        _dateController.text = _formatDate(selected);
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image == null) return;

    final bytes = await image.readAsBytes();
    if (!mounted) return;
    setState(() => _selectedImageBytes = bytes);
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }
    if (_dateLost == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select the date lost')),
      );
      return;
    }

    LostItem(
      category: _selectedCategory!,
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      communityName: _communityNameController.text.trim(),
      dateLost: _dateLost!,
      description: _descriptionController.text.trim(),
      contactName: _contactNameController.text.trim(),
      contactInformation: _contactController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Lost item submitted successfully in demo mode'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pushReplacementNamed(context, '/community-browse');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text('Post a lost item'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
            children: [
              PhotoUploadArea(
                imageBytes: _selectedImageBytes,
                onTap: _pickImage,
              ),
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
              CategorySelector(
                selected: _selectedCategory,
                onSelected: (category) =>
                    setState(() => _selectedCategory = category),
              ),
              const SizedBox(height: 22),
              CustomTextField(
                controller: _nameController,
                label: 'Item name',
                hint: 'Black Samsung phone',
                validator: (value) =>
                    LostItemValidator.requiredValue(value, 'Item name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _locationController,
                label: 'Where did you lose it?',
                hint: 'University Library',
                validator: (value) =>
                    LostItemValidator.requiredValue(value, 'Location'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _communityNameController,
                label: 'Community name',
                hint: 'e.g. Ensia Campus',
                validator: (value) =>
                    LostItemValidator.requiredValue(value, 'Community name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Date lost',
                hint: 'Select date',
                controller: _dateController,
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
                hint: 'Black phone with a blue case',
                maxLines: 4,
                validator: (value) =>
                    LostItemValidator.requiredValue(value, 'Description'),
              ),
              const SizedBox(height: 24),
              const Text(
                "Owner's contact information",
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _contactNameController,
                label: 'Name',
                validator: (value) =>
                    LostItemValidator.requiredValue(value, 'Contact name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _contactController,
                label: 'Phone number or email',
                keyboardType: TextInputType.emailAddress,
                validator: (value) => LostItemValidator.requiredValue(
                  value,
                  'Phone number or email',
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(text: 'Post lost item', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
