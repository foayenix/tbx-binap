import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../bin_rota/presentation/widgets/next_bin_day_card.dart';
import '../providers/property_providers.dart';
import '../widgets/property_selector.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/stats_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentUser = ref.watch(currentUserProvider);
    final userProperties = ref.watch(userPropertiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          // Property selector will go here
          const PropertySelectorButton(),
        ],
      ),
      body: currentUser.when(
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Not logged in'));
          }

          return userProperties.when(
            data: (properties) {
              if (properties.isEmpty) {
                return EmptyState(
                  icon: Icons.home_work,
                  title: 'No Properties Yet',
                  message: user.isLandlord
                      ? 'Create your first property to start managing your household'
                      : 'Join a property using an invite code from your landlord',
                  actionText: user.isLandlord ? 'Create Property' : 'Join Property',
                  onAction: () {
                    if (user.isLandlord) {
                      context.push(Routes.propertySetup);
                    } else {
                      context.push(Routes.propertyJoin);
                    }
                  },
                );
              }

              // For now, use the first property
              final property = properties.first;

              return RefreshIndicator(
                onRefresh: () async {
                  // Refresh data
                  ref.invalidate(userPropertiesProvider);
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome message
                      _WelcomeSection(user: user),
                      const SizedBox(height: 24),

                      // Current property info
                      _CurrentPropertyCard(property: property),
                      const SizedBox(height: 16),

                      // Next bin day card
                      const NextBinDayCard(),

                      const SizedBox(height: 24),

                      // Quick stats
                      if (user.isLandlord) ...[
                        Text(
                          'Overview',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _LandlordStats(property: property),
                        const SizedBox(height: 24),
                      ],

                      // Quick actions
                      Text(
                        'Quick Actions',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      user.isLandlord
                          ? _LandlordQuickActions()
                          : _TenantQuickActions(),
                      const SizedBox(height: 24),

                      // Recent activity placeholder
                      Text(
                        'Recent Activity',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _RecentActivityPlaceholder(),
                    ],
                  ),
                ),
              );
            },
            loading: () => const LoadingIndicator(message: 'Loading dashboard...'),
            error: (error, stack) => Center(child: Text('Error: $error')),
          );
        },
        loading: () => const LoadingIndicator(),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}

class _WelcomeSection extends StatelessWidget {
  final dynamic user;

  const _WelcomeSection({required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hour = DateTime.now().hour;
    String greeting;

    if (hour < 12) {
      greeting = 'Good morning';
    } else if (hour < 17) {
      greeting = 'Good afternoon';
    } else {
      greeting = 'Good evening';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting, ${user.name.split(' ').first}!',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          DateHelpers.formatDate(DateTime.now()),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }
}

class _CurrentPropertyCard extends StatelessWidget {
  final dynamic property;

  const _CurrentPropertyCard({required this.property});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.home,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      property.address,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.white.withOpacity(0.3), height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              _PropertyInfoChip(
                icon: Icons.people,
                label: '${property.totalTenants}/${property.bedrooms}',
                subtitle: 'Tenants',
              ),
              const SizedBox(width: 16),
              _PropertyInfoChip(
                icon: Icons.vpn_key,
                label: property.inviteCode,
                subtitle: 'Invite Code',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PropertyInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;

  const _PropertyInfoChip({
    required this.icon,
    required this.label,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white.withOpacity(0.8),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LandlordStats extends StatelessWidget {
  final dynamic property;

  const _LandlordStats({required this.property});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatsCard(
            icon: Icons.check_circle,
            value: '0',
            label: 'Tasks Completed',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatsCard(
            icon: Icons.build_circle,
            value: '0',
            label: 'Open Issues',
            color: Colors.orange,
          ),
        ),
      ],
    );
  }
}

class _LandlordQuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                icon: Icons.add_home,
                title: 'Add Property',
                color: Colors.blue,
                onTap: () => context.push(Routes.propertySetup),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                icon: Icons.people_alt,
                title: 'View Tenants',
                color: Colors.purple,
                onTap: () {
                  // TODO: Navigate to tenants screen
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                icon: Icons.analytics,
                title: 'View Reports',
                color: Colors.teal,
                onTap: () {
                  // TODO: Navigate to reports
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                icon: Icons.settings,
                title: 'Settings',
                color: Colors.grey,
                onTap: () {
                  // TODO: Navigate to settings
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TenantQuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                icon: Icons.delete,
                title: 'Bin Rota',
                color: Colors.green,
                onTap: () {
                  // TODO: Navigate to bin rota
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                icon: Icons.report_problem,
                title: 'Report Issue',
                color: Colors.red,
                onTap: () {
                  // TODO: Navigate to create issue
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                icon: Icons.chat,
                title: 'Group Chat',
                color: Colors.blue,
                onTap: () {
                  // TODO: Navigate to chat
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                icon: Icons.checklist,
                title: 'My Tasks',
                color: Colors.orange,
                onTap: () {
                  // TODO: Navigate to tasks
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RecentActivityPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(
          color: theme.colorScheme.onSurface.withOpacity(0.1),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            Icons.history,
            size: 48,
            color: theme.colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'No recent activity',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Activity from bins, issues, and tasks will appear here',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
