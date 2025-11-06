import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool isSmall;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.isSmall = false,
  });

  // Factory constructors for common statuses
  factory StatusBadge.open() {
    return StatusBadge(
      label: 'Open',
      color: Colors.blue,
      icon: Icons.fiber_manual_record,
    );
  }

  factory StatusBadge.inProgress() {
    return StatusBadge(
      label: 'In Progress',
      color: Colors.orange,
      icon: Icons.sync,
    );
  }

  factory StatusBadge.completed() {
    return StatusBadge(
      label: 'Completed',
      color: Colors.green,
      icon: Icons.check_circle,
    );
  }

  factory StatusBadge.resolved() {
    return StatusBadge(
      label: 'Resolved',
      color: Colors.green,
      icon: Icons.check_circle,
    );
  }

  factory StatusBadge.overdue() {
    return StatusBadge(
      label: 'Overdue',
      color: Colors.red,
      icon: Icons.warning,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 8 : 12,
        vertical: isSmall ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(isSmall ? 4 : 6),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: isSmall ? 12 : 14,
              color: color,
            ),
            SizedBox(width: isSmall ? 4 : 6),
          ],
          Text(
            label,
            style: (isSmall
                    ? theme.textTheme.labelSmall
                    : theme.textTheme.labelMedium)
                ?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
