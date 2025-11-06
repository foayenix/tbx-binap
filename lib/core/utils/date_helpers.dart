import 'package:intl/intl.dart';

class DateHelpers {
  // Format date for display (e.g., "Jan 15, 2024")
  static String formatDate(DateTime date) {
    return DateFormat('MMM d, y').format(date);
  }

  // Format date with time (e.g., "Jan 15, 2024 at 3:45 PM")
  static String formatDateTime(DateTime date) {
    return DateFormat('MMM d, y \'at\' h:mm a').format(date);
  }

  // Format time only (e.g., "3:45 PM")
  static String formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  // Format relative date (e.g., "Today", "Yesterday", "2 days ago")
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateToCheck = DateTime(date.year, date.month, date.day);

    if (dateToCheck == today) {
      return 'Today';
    } else if (dateToCheck == yesterday) {
      return 'Yesterday';
    } else if (now.difference(date).inDays < 7) {
      return '${now.difference(date).inDays} days ago';
    } else {
      return formatDate(date);
    }
  }

  // Format message timestamp (e.g., "Just now", "5m", "3h", "Jan 15")
  static String formatMessageTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return DateFormat('EEE').format(date); // Day name (e.g., "Mon")
    } else {
      return DateFormat('MMM d').format(date);
    }
  }

  // Get day of week name
  static String getDayOfWeek(DateTime date) {
    return DateFormat('EEEE').format(date);
  }

  // Get short day name (e.g., "Mon", "Tue")
  static String getShortDayName(DateTime date) {
    return DateFormat('EEE').format(date);
  }

  // Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Check if date is in the past
  static bool isPast(DateTime date) {
    return date.isBefore(DateTime.now());
  }

  // Check if date is in the future
  static bool isFuture(DateTime date) {
    return date.isAfter(DateTime.now());
  }

  // Get days until date
  static int daysUntil(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);
    return targetDate.difference(today).inDays;
  }

  // Get next occurrence of a day of week
  static DateTime getNextDayOfWeek(int dayOfWeek) {
    final now = DateTime.now();
    var daysToAdd = dayOfWeek - now.weekday;
    if (daysToAdd <= 0) {
      daysToAdd += 7;
    }
    return now.add(Duration(days: daysToAdd));
  }

  // Parse ISO string to DateTime
  static DateTime? parseIso(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return null;
    }
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  // Get week start (Monday)
  static DateTime getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  // Get week end (Sunday)
  static DateTime getWeekEnd(DateTime date) {
    return date.add(Duration(days: 7 - date.weekday));
  }

  // Get month name
  static String getMonthName(DateTime date) {
    return DateFormat('MMMM').format(date);
  }

  // Format for bin rota display (e.g., "Mon, Jan 15")
  static String formatBinDate(DateTime date) {
    return DateFormat('EEE, MMM d').format(date);
  }

  // Get countdown text (e.g., "in 3 days", "tomorrow", "today")
  static String getCountdownText(DateTime date) {
    final daysUntilDate = daysUntil(date);

    if (daysUntilDate < 0) {
      return 'Overdue';
    } else if (daysUntilDate == 0) {
      return 'Today';
    } else if (daysUntilDate == 1) {
      return 'Tomorrow';
    } else if (daysUntilDate < 7) {
      return 'in $daysUntilDate days';
    } else if (daysUntilDate < 14) {
      return 'in 1 week';
    } else {
      return 'in ${(daysUntilDate / 7).floor()} weeks';
    }
  }
}
