import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double size;
  final bool showBadge;
  final Color? badgeColor;

  const UserAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.size = 40,
    this.showBadge = false,
    this.badgeColor,
  });

  Color _getColorForName(String name) {
    // Generate a consistent color based on the name
    final colors = [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.deepPurple,
      Colors.indigo,
      Colors.blue,
      Colors.cyan,
      Colors.teal,
      Colors.green,
      Colors.orange,
    ];

    final index = name.codeUnitAt(0) % colors.length;
    return colors[index];
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty) {
      return parts[0].substring(0, 1).toUpperCase();
    }
    return '?';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getColorForName(name);

    return Stack(
      children: [
        CircleAvatar(
          radius: size / 2,
          backgroundColor: color.withOpacity(0.2),
          backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null,
          child: imageUrl == null
              ? Text(
                  _getInitials(name),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: size / 2.5,
                  ),
                )
              : null,
        ),
        if (showBadge)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size / 4,
              height: size / 4,
              decoration: BoxDecoration(
                color: badgeColor ?? Colors.green,
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.scaffoldBackgroundColor,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class UserAvatarGroup extends StatelessWidget {
  final List<String> names;
  final List<String?> imageUrls;
  final double size;
  final int maxDisplay;

  const UserAvatarGroup({
    super.key,
    required this.names,
    required this.imageUrls,
    this.size = 32,
    this.maxDisplay = 3,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayCount = names.length > maxDisplay ? maxDisplay : names.length;
    final remaining = names.length - displayCount;

    return SizedBox(
      height: size,
      child: Stack(
        children: [
          // Display avatars
          ...List.generate(displayCount, (index) {
            return Positioned(
              left: index * (size * 0.7),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.scaffoldBackgroundColor,
                    width: 2,
                  ),
                ),
                child: UserAvatar(
                  name: names[index],
                  imageUrl: imageUrls[index],
                  size: size,
                ),
              ),
            );
          }),
          // Remaining count
          if (remaining > 0)
            Positioned(
              left: displayCount * (size * 0.7),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.scaffoldBackgroundColor,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    '+$remaining',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: size / 3,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
