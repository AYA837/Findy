import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../widgets/custom_back_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/password_text_field.dart';
import '../../../widgets/primary_button.dart';
import '../validators/auth_validator.dart';

class EnterpriseSignupScreen extends StatefulWidget {
  const EnterpriseSignupScreen({super.key});

  @override
  State<EnterpriseSignupScreen> createState() => _EnterpriseSignupScreenState();
}

class _EnterpriseSignupScreenState extends State<EnterpriseSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _organisationController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _consent = false;

  @override
  void dispose() {
    _organisationController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _register() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_consent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the consent notice')),
      );
      return;
    }
    Navigator.pushNamed(context, '/create-community');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CustomBackButton(),
        title: const Text('Enterprise registration'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField(
                  controller: _organisationController,
                  label: 'Enterprise / organisation name',
                  validator: (value) =>
                      AuthValidator.requiredValue(value, 'Organisation name'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _contactController,
                  label: "Contact person's full name",
                  validator: (value) =>
                      AuthValidator.requiredValue(value, 'Contact name'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _emailController,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: AuthValidator.email,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _phoneController,
                  label: 'Phone number',
                  keyboardType: TextInputType.phone,
                  validator: AuthValidator.phone,
                ),
                const SizedBox(height: 16),
                PasswordTextField(
                  controller: _passwordController,
                  validator: AuthValidator.password,
                ),
                const SizedBox(height: 16),
                PasswordTextField(
                  controller: _confirmController,
                  label: 'Confirm password',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirm password is required';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _consent,
                  onChanged: (value) =>
                      setState(() => _consent = value ?? false),
                  title: const Text(
                    'I consent to submitting this enterprise registration.',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                ),
                const SizedBox(height: 12),
                PrimaryButton(text: 'Register', onPressed: _register),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
