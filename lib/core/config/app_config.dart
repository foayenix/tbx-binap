class AppConfig {
  // App Information
  static const String appName = 'HouseMate';
  static const String appVersion = '0.1.0';
  static const String appBuildNumber = '1';

  // Firebase Configuration
  // These will be populated by firebase_options.dart after running flutterfire configure

  // API Endpoints (if using custom backend)
  // static const String baseUrl = 'https://api.housemate.app';

  // Feature Flags
  static const bool enableDarkMode = true;
  static const bool enableNotifications = true;
  static const bool enableOfflineMode = true;

  // Pagination
  static const int messagesPerPage = 50;
  static const int issuesPerPage = 20;

  // File Upload Limits
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const int maxImagesPerIssue = 5;
  static const int maxImagesPerMessage = 3;

  // Notification Settings
  static const int binReminderHourEvening = 20; // 8 PM
  static const int binReminderHourMorning = 7; // 7 AM
  static const int overdueReminderHour = 12; // 12 PM (noon)

  // Cache Duration
  static const Duration cacheRefreshInterval = Duration(minutes: 5);

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration uploadTimeout = Duration(minutes: 2);

  // Environment
  static const bool isProduction = false;
  static bool get isDevelopment => !isProduction;
}
