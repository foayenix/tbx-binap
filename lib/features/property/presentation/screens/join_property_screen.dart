import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/validators.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/property_providers.dart';

class JoinPropertyScreen extends ConsumerStatefulWidget {
  const JoinPropertyScreen({super.key});

  @override
  ConsumerState<JoinPropertyScreen> createState() =>
      _JoinPropertyScreenState();
}

class _JoinPropertyScreenState extends ConsumerState<JoinPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _inviteCodeController = TextEditingController();

  @override
  void dispose() {
    _inviteCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleJoinProperty() async {
    if (!_formKey.currentState!.validate()) return;

    final currentUser = ref.read(currentUserProvider);

    currentUser.whenData((user) async {
      if (user == null) return;

      final property =
          await ref.read(propertyControllerProvider.notifier).joinProperty(
                inviteCode: _inviteCodeController.text.trim(),
                userId: user.id,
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
            content: Text('Successfully joined ${property.name}!'),
            backgroundColor: Colors.green,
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
        title: const Text('Join Property'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                // Icon
                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.vpn_key,
                      size: 50,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Title
                Text(
                  'Enter Invite Code',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Ask your landlord for the 6-character invite code to join your household',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                // Invite Code Field
                CustomTextField(
                  controller: _inviteCodeController,
                  label: 'Invite Code',
                  hint: 'Enter 6-character code',
                  textInputAction: TextInputAction.done,
                  validator: Validators.inviteCode,
                  prefixIcon: const Icon(Icons.key),
                  onSubmitted: (_) => _handleJoinProperty(),
                ),
                const SizedBox(height: 32),
                // Info boxes
                _InfoBox(
                  icon: Icons.person_add,
                  title: 'Get the Code',
                  description: 'Your landlord should have shared the invite code with you',
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                _InfoBox(
                  icon: Icons.home,
                  title: 'Join Instantly',
                  description: 'Once you enter the code, you\'ll have immediate access to your household',
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(height: 32),
                // Join Button
                CustomButton(
                  text: 'Join Property',
                  onPressed: _handleJoinProperty,
                  isLoading: propertyState.isLoading,
                  icon: Icons.login,
                ),
                const SizedBox(height: 16),
                // Back to login
                Center(
                  child: TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _InfoBox({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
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
