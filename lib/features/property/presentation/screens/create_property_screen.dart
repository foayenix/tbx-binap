import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/validators.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/property_providers.dart';

class CreatePropertyScreen extends ConsumerStatefulWidget {
  const CreatePropertyScreen({super.key});

  @override
  ConsumerState<CreatePropertyScreen> createState() =>
      _CreatePropertyScreenState();
}

class _CreatePropertyScreenState extends ConsumerState<CreatePropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _postcodeController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _houseRulesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _postcodeController.dispose();
    _bedroomsController.dispose();
    _houseRulesController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateProperty() async {
    if (!_formKey.currentState!.validate()) return;

    final currentUser = ref.read(currentUserProvider);

    currentUser.whenData((user) async {
      if (user == null) return;

      final property =
          await ref.read(propertyControllerProvider.notifier).createProperty(
                name: _nameController.text.trim(),
                address: _addressController.text.trim(),
                postcode: _postcodeController.text.trim(),
                bedrooms: int.parse(_bedroomsController.text.trim()),
                landlordId: user.id,
                landlordName: user.name,
                houseRules: _houseRulesController.text.trim().isEmpty
                    ? null
                    : _houseRulesController.text.trim(),
              );

      if (!mounted) return;

      final propertyState = ref.read(propertyControllerProvider);

      if (propertyState.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(propertyState.error!),
            backgroundColor: Colors.red,
          ),
        );
      } else if (property != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Property created! Invite code: ${property.inviteCode}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
        context.go(Routes.home);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final propertyState = ref.watch(propertyControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Property'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.home_work,
                        size: 48,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Set up your property',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Enter your property details to get started',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Property Name
                CustomTextField(
                  controller: _nameController,
                  label: 'Property Name',
                  hint: 'e.g., 123 Main Street House',
                  textInputAction: TextInputAction.next,
                  validator: (value) => Validators.required(value, fieldName: 'Property name'),
                  prefixIcon: const Icon(Icons.label_outline),
                ),
                const SizedBox(height: 16),
                // Address
                CustomTextField(
                  controller: _addressController,
                  label: 'Full Address',
                  hint: 'Street address, city',
                  textInputAction: TextInputAction.next,
                  validator: (value) => Validators.required(value, fieldName: 'Address'),
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                // Postcode
                CustomTextField(
                  controller: _postcodeController,
                  label: 'Postcode',
                  hint: 'e.g., SW1A 1AA',
                  textInputAction: TextInputAction.next,
                  validator: Validators.postcode,
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
                const SizedBox(height: 16),
                // Number of Bedrooms
                CustomTextField(
                  controller: _bedroomsController,
                  label: 'Number of Bedrooms',
                  hint: 'Enter number of bedrooms',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: Validators.bedrooms,
                  prefixIcon: const Icon(Icons.bed_outlined),
                ),
                const SizedBox(height: 16),
                // House Rules (Optional)
                CustomTextField(
                  controller: _houseRulesController,
                  label: 'House Rules (Optional)',
                  hint: 'e.g., No smoking, Quiet hours after 10pm',
                  textInputAction: TextInputAction.done,
                  prefixIcon: const Icon(Icons.rule_outlined),
                  maxLines: 3,
                  maxLength: 500,
                ),
                const SizedBox(height: 32),
                // Info Box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: theme.colorScheme.secondary.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: theme.colorScheme.secondary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'An invite code will be generated to share with your tenants',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Create Button
                CustomButton(
                  text: 'Create Property',
                  onPressed: _handleCreateProperty,
                  isLoading: propertyState.isLoading,
                  icon: Icons.add_home,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
