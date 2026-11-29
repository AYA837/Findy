import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../widgets/custom_back_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/primary_button.dart';
import '../models/community.dart';
import '../validators/community_validator.dart';

class CreateCommunityScreen extends StatefulWidget {
  const CreateCommunityScreen({super.key});

  @override
  State<CreateCommunityScreen> createState() => _CreateCommunityScreenState();
}

class _CreateCommunityScreenState extends State<CreateCommunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Community(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
    );

    final waitingDialog = showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Row(
            children: [
              Icon(Icons.hourglass_top, color: AppColors.accent),
              SizedBox(width: 10),
              Expanded(child: Text('Request submitted')),
            ],
          ),
          content: const Text(
            'Your request has been submitted. This demo will continue to the Community Dashboard in 10 seconds. This does not mean an administrator has approved or activated your community; manual verification is still required.',
            style: TextStyle(color: AppColors.secondaryText),
          ),
        ),
      ),
    );

    await Future<void>.delayed(const Duration(seconds: 10));
    if (!mounted) return;

    Navigator.of(context, rootNavigator: true).pop();
    await waitingDialog;
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/community-dashboard');
  }

  void _handleBack() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/enterprise-login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: CustomBackButton(onPressed: _handleBack),
        title: const Text('Create your community'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
            children: [
              CustomTextField(
                controller: _nameController,
                label: 'Community name',
                hint: 'Central Metro Station',
                validator: (value) =>
                    CommunityValidator.requiredValue(value, 'Community name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descriptionController,
                label: 'Community description',
                hint: 'Briefly describe the community',
                maxLines: 4,
                validator: (value) => CommunityValidator.requiredValue(
                  value,
                  'Community description',
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _locationController,
                label: 'Location',
                hint: 'Address or area covered',
                validator: (value) =>
                    CommunityValidator.requiredValue(value, 'Location'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                label: 'Phone number',
                keyboardType: TextInputType.phone,
                validator: CommunityValidator.phone,
              ),
              const SizedBox(height: 24),
              PrimaryButton(text: 'Create community', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
