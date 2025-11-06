import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../property/presentation/providers/property_providers.dart';
import '../providers/bin_rota_providers.dart';

class BinRotaSetupScreen extends ConsumerStatefulWidget {
  const BinRotaSetupScreen({super.key});

  @override
  ConsumerState<BinRotaSetupScreen> createState() =>
      _BinRotaSetupScreenState();
}

class _BinRotaSetupScreenState extends ConsumerState<BinRotaSetupScreen> {
  List<String> selectedParticipants = [];
  int selectedBinDay = 1; // Monday by default
  DateTime? startDate;

  final List<String> daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        startDate = picked;
      });
    }
  }

  Future<void> _createRota() async {
    if (selectedParticipants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one participant'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a start date'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final userProperties = ref.read(userPropertiesProvider);
    final properties = userProperties.value;
    if (properties == null || properties.isEmpty) return;

    final propertyId = properties.first.id;

    final success = await ref.read(binRotaControllerProvider.notifier).createBinRota(
          propertyId: propertyId,
          participantIds: selectedParticipants,
          binDay: selectedBinDay,
          startDate: startDate!,
        );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bin rota created successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      context.pop();
    } else {
      final error = ref.read(binRotaControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Failed to create rota'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userProperties = ref.watch(userPropertiesProvider);
    final binRotaState = ref.watch(binRotaControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Up Bin Rota'),
      ),
      body: userProperties.when(
        data: (properties) {
          if (properties.isEmpty) {
            return const Center(child: Text('No property found'));
          }

          final property = properties.first;
          final allTenants = property.tenantIds;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.green.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.green,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Automate Bin Duties',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Set up weekly rotation for your household',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Select Participants
                Text(
                  'Select Participants',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose who will be part of the bin rota rotation',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 16),

                // Tenant checkboxes
                if (allTenants.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.colorScheme.onSurface.withOpacity(0.1),
                      ),
                    ),
                    child: Text(
                      'No tenants in this property yet',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                else
                  ...allTenants.map((tenantId) {
                    final isSelected = selectedParticipants.contains(tenantId);
                    return CheckboxListTile(
                      value: isSelected,
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            selectedParticipants.add(tenantId);
                          } else {
                            selectedParticipants.remove(tenantId);
                          }
                        });
                      },
                      title: Text('Tenant ${allTenants.indexOf(tenantId) + 1}'),
                      subtitle: Text('User ID: ${tenantId.substring(0, 8)}...'),
                      contentPadding: EdgeInsets.zero,
                    );
                  }),

                const SizedBox(height: 32),

                // Select Bin Day
                Text(
                  'Bin Collection Day',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Which day of the week are bins collected?',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 16),

                // Day selector
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(7, (index) {
                    final dayIndex = index + 1;
                    final isSelected = selectedBinDay == dayIndex;

                    return ChoiceChip(
                      label: Text(daysOfWeek[index]),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            selectedBinDay = dayIndex;
                          });
                        }
                      },
                      selectedColor: Colors.green.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.green : null,
                        fontWeight: isSelected ? FontWeight.bold : null,
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 32),

                // Start Date
                Text(
                  'Start Date',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'When should the rota begin?',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 16),

                InkWell(
                  onTap: _selectStartDate,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: theme.colorScheme.onSurface.withOpacity(0.2),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            startDate == null
                                ? 'Select start date'
                                : '${startDate!.day}/${startDate!.month}/${startDate!.year}',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: theme.colorScheme.onSurface.withOpacity(0.3),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Preview
                if (selectedParticipants.isNotEmpty && startDate != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Rotation Preview',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${selectedParticipants.length} participants will rotate weekly',
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          'Bins collected every ${daysOfWeek[selectedBinDay - 1]}',
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          'Starting ${startDate!.day}/${startDate!.month}/${startDate!.year}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 32),

                // Create button
                CustomButton(
                  text: 'Create Bin Rota',
                  onPressed: _createRota,
                  isLoading: binRotaState.isLoading,
                  icon: Icons.check,
                ),
              ],
            ),
          );
        },
        loading: () => const LoadingIndicator(),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
