import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../property/presentation/providers/property_providers.dart';
import '../providers/bin_rota_providers.dart';
import '../../domain/entities/bin_assignment_entity.dart';

class BinRotaScreen extends ConsumerWidget {
  const BinRotaScreen({super.key});

  String _formatDate(DateTime date) {
    return DateFormat('EEE, MMM d').format(date);
  }

  String _getRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final assignmentDate = DateTime(date.year, date.month, date.day);

    if (assignmentDate == today) return 'Today';
    if (assignmentDate == tomorrow) return 'Tomorrow';
    if (assignmentDate.isBefore(today)) return 'Overdue';

    final daysUntil = assignmentDate.difference(today).inDays;
    if (daysUntil <= 7) return 'In $daysUntil days';

    return _formatDate(date);
  }

  Color _getStatusColor(BinAssignmentEntity assignment) {
    if (assignment.isCompleted) return Colors.green;
    if (assignment.isOverdue) return Colors.red;
    if (assignment.isDueToday) return Colors.orange;
    if (assignment.isDueTomorrow) return Colors.amber;
    return Colors.grey;
  }

  IconData _getStatusIcon(BinAssignmentEntity assignment) {
    if (assignment.isCompleted) return Icons.check_circle;
    if (assignment.isOverdue) return Icons.warning;
    if (assignment.isDueToday || assignment.isDueTomorrow) return Icons.notifications_active;
    return Icons.calendar_today;
  }

  String _getStatusText(BinAssignmentEntity assignment) {
    if (assignment.isCompleted) return 'Completed';
    if (assignment.isOverdue) return 'Overdue';
    if (assignment.isDueToday) return 'Due Today';
    if (assignment.isDueTomorrow) return 'Due Tomorrow';
    return 'Upcoming';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentUser = ref.watch(currentUserProvider).value;
    final userProperties = ref.watch(userPropertiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bin Rota'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'View History',
            onPressed: () {
              context.push(Routes.binHistory);
            },
          ),
        ],
      ),
      body: userProperties.when(
        data: (properties) {
          if (properties.isEmpty) {
            return const EmptyState(
              icon: Icons.home_outlined,
              message: 'No property found',
              description: 'Join a property to see bin rota',
            );
          }

          final property = properties.first;
          final binRotaAsync = ref.watch(currentPropertyBinRotaProvider);

          return binRotaAsync.when(
            data: (binRota) {
              if (binRota == null) {
                // No bin rota set up yet
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            size: 80,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'No Bin Rota Set Up',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          currentUser?.role == 'landlord'
                              ? 'Set up an automated bin rota to manage weekly bin duties for your property.'
                              : 'Your landlord hasn\'t set up a bin rota yet. Contact them to get started.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (currentUser?.role == 'landlord') ...[
                          const SizedBox(height: 32),
                          FilledButton.icon(
                            onPressed: () {
                              context.push(Routes.binRotaSetup);
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Set Up Bin Rota'),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }

              // Bin rota exists, show assignments
              final assignmentsAsync = ref.watch(propertyAssignmentsProvider(property.id));

              return assignmentsAsync.when(
                data: (assignments) {
                  if (assignments.isEmpty) {
                    return const EmptyState(
                      icon: Icons.delete_outline,
                      message: 'No assignments yet',
                      description: 'Assignments will appear here',
                    );
                  }

                  // Filter to show next 8 weeks
                  final now = DateTime.now();
                  final upcomingAssignments = assignments
                      .where((a) =>
                        a.assignedDate.isAfter(now.subtract(const Duration(days: 7))) &&
                        a.assignedDate.isBefore(now.add(const Duration(days: 56)))
                      )
                      .toList();

                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(propertyAssignmentsProvider(property.id));
                    },
                    child: CustomScrollView(
                      slivers: [
                        // Header info card
                        SliverToBoxAdapter(
                          child: Container(
                            margin: const EdgeInsets.all(16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.green.shade600,
                                  Colors.green.shade400,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.delete,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Bin Rota Active',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${binRota.participantIds.length} participants rotating',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.9),
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Collection day: ${_getDayName(binRota.binDay)}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // User's next assignment card (if applicable)
                        if (currentUser != null) ...[
                          SliverToBoxAdapter(
                            child: Consumer(
                              builder: (context, ref, child) {
                                final nextAssignmentAsync = ref.watch(
                                  userNextAssignmentProvider(
                                    propertyId: property.id,
                                    userId: currentUser.id,
                                  ),
                                );

                                return nextAssignmentAsync.when(
                                  data: (nextAssignment) {
                                    if (nextAssignment == null) return const SizedBox.shrink();

                                    return Container(
                                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(nextAssignment).withOpacity(0.1),
                                        border: Border.all(
                                          color: _getStatusColor(nextAssignment).withOpacity(0.3),
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                _getStatusIcon(nextAssignment),
                                                color: _getStatusColor(nextAssignment),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Your Next Duty',
                                                style: theme.textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const Spacer(),
                                              StatusBadge(
                                                label: _getStatusText(nextAssignment),
                                                color: _getStatusColor(nextAssignment),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      _formatDate(nextAssignment.assignedDate),
                                                      style: theme.textTheme.titleLarge?.copyWith(
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      _getRelativeDate(nextAssignment.assignedDate),
                                                      style: theme.textTheme.bodyMedium?.copyWith(
                                                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (!nextAssignment.isCompleted)
                                                FilledButton.icon(
                                                  onPressed: () {
                                                    context.push(
                                                      Routes.markComplete,
                                                      extra: nextAssignment,
                                                    );
                                                  },
                                                  icon: const Icon(Icons.check, size: 18),
                                                  label: const Text('Mark Complete'),
                                                  style: FilledButton.styleFrom(
                                                    backgroundColor: _getStatusColor(nextAssignment),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  loading: () => const SizedBox.shrink(),
                                  error: (_, __) => const SizedBox.shrink(),
                                );
                              },
                            ),
                          ),
                        ],

                        // Section header
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                            child: Text(
                              'Upcoming Schedule',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                          ),
                        ),

                        // Assignment list
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final assignment = upcomingAssignments[index];
                              final isCurrentUser = currentUser?.id == assignment.assignedUserId;

                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isCurrentUser
                                        ? _getStatusColor(assignment).withOpacity(0.3)
                                        : theme.colorScheme.onSurface.withOpacity(0.1),
                                    width: isCurrentUser ? 2 : 1,
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  leading: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(assignment).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _getStatusIcon(assignment),
                                      color: _getStatusColor(assignment),
                                    ),
                                  ),
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          isCurrentUser ? 'You' : 'Tenant ${binRota.participantIds.indexOf(assignment.assignedUserId) + 1}',
                                          style: theme.textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      StatusBadge(
                                        label: _getStatusText(assignment),
                                        color: _getStatusColor(assignment),
                                      ),
                                    ],
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text(
                                        _formatDate(assignment.assignedDate),
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                      Text(
                                        _getRelativeDate(assignment.assignedDate),
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                                        ),
                                      ),
                                      if (assignment.isCompleted && assignment.completedAt != null)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.check_circle,
                                                size: 14,
                                                color: Colors.green,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Completed ${DateFormat('MMM d').format(assignment.completedAt!)}',
                                                style: theme.textTheme.bodySmall?.copyWith(
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  trailing: isCurrentUser && !assignment.isCompleted
                                      ? Icon(
                                          Icons.chevron_right,
                                          color: theme.colorScheme.onSurface.withOpacity(0.3),
                                        )
                                      : null,
                                  onTap: isCurrentUser && !assignment.isCompleted
                                      ? () {
                                          context.push(
                                            Routes.markComplete,
                                            extra: assignment,
                                          );
                                        }
                                      : null,
                                ),
                              );
                            },
                            childCount: upcomingAssignments.length,
                          ),
                        ),

                        // Bottom padding
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 24),
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const LoadingIndicator(),
                error: (error, stack) => Center(
                  child: Text('Error loading assignments: $error'),
                ),
              );
            },
            loading: () => const LoadingIndicator(),
            error: (error, stack) => Center(
              child: Text('Error loading bin rota: $error'),
            ),
          );
        },
        loading: () => const LoadingIndicator(),
        error: (error, stack) => Center(
          child: Text('Error loading properties: $error'),
        ),
      ),
      floatingActionButton: currentUser?.role == 'landlord'
          ? FloatingActionButton.extended(
              onPressed: () {
                // TODO: Show options to edit/pause rota
                showModalBottomSheet(
                  context: context,
                  builder: (context) => _BinRotaOptionsSheet(),
                );
              },
              icon: const Icon(Icons.settings),
              label: const Text('Manage'),
            )
          : null,
    );
  }

  String _getDayName(int binDay) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[binDay - 1];
  }
}

class _BinRotaOptionsSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Manage Bin Rota',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Edit Rotation'),
            subtitle: const Text('Change participants or bin day'),
            onTap: () {
              // TODO: Navigate to edit screen
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.pause_circle_outline),
            title: const Text('Pause Rota'),
            subtitle: const Text('Temporarily stop the rotation'),
            onTap: () {
              // TODO: Implement pause
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('Delete Rota', style: TextStyle(color: Colors.red)),
            subtitle: const Text('Permanently remove the bin rota'),
            onTap: () {
              // TODO: Show confirmation dialog
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
