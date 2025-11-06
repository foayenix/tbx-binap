class AppConstants {
  // User Roles
  static const String roleLandlord = 'landlord';
  static const String roleTenant = 'tenant';

  // Issue Priority
  static const String priorityHigh = 'high';
  static const String priorityMedium = 'medium';
  static const String priorityLow = 'low';

  // Issue Status
  static const String statusOpen = 'open';
  static const String statusInProgress = 'in_progress';
  static const String statusResolved = 'resolved';

  // Issue Categories
  static const String categoryPlumbing = 'plumbing';
  static const String categoryElectrical = 'electrical';
  static const String categoryPest = 'pest';
  static const String categoryHeating = 'heating';
  static const String categoryAppliances = 'appliances';
  static const String categoryOther = 'other';

  // Task Status
  static const String taskPending = 'pending';
  static const String taskCompleted = 'completed';
  static const String taskOverdue = 'overdue';

  // Swap Request Status
  static const String swapPending = 'pending';
  static const String swapAccepted = 'accepted';
  static const String swapDeclined = 'declined';

  // Visitor Status
  static const String visitorUpcoming = 'upcoming';
  static const String visitorCurrent = 'current';
  static const String visitorPast = 'past';

  // Notice Status
  static const String noticeSubmitted = 'submitted';
  static const String noticeAcknowledged = 'acknowledged';

  // Day of Week
  static const List<String> daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  // Task Frequency
  static const String frequencyDaily = 'daily';
  static const String frequencyWeekly = 'weekly';
  static const String frequencyBiweekly = 'biweekly';
  static const String frequencyMonthly = 'monthly';

  // Collection Names (Firestore)
  static const String collectionUsers = 'Users';
  static const String collectionProperties = 'Properties';
  static const String collectionBinRota = 'BinRota';
  static const String collectionMaintenanceIssues = 'MaintenanceIssues';
  static const String collectionMessages = 'Messages';
  static const String collectionTasks = 'Tasks';
  static const String collectionVisitors = 'Visitors';
  static const String collectionNotices = 'Notices';

  // Storage Paths
  static const String storageProfileImages = 'profile_images';
  static const String storageIssueImages = 'issue_images';
  static const String storageTaskImages = 'task_images';
  static const String storageBinImages = 'bin_images';
  static const String storageMessageImages = 'message_images';

  // Error Messages
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'No internet connection. Please check your network.';
  static const String errorAuth = 'Authentication failed. Please try again.';
  static const String errorPermission = 'Permission denied. Please grant the required permissions.';
  static const String errorNotFound = 'The requested resource was not found.';
  static const String errorTimeout = 'Request timed out. Please try again.';

  // Success Messages
  static const String successLogin = 'Welcome back!';
  static const String successSignup = 'Account created successfully!';
  static const String successPasswordReset = 'Password reset link sent to your email.';
  static const String successIssueCreated = 'Issue reported successfully.';
  static const String successTaskCompleted = 'Task marked as complete!';
  static const String successSwapRequested = 'Swap request sent.';
  static const String successPropertyCreated = 'Property created successfully!';

  // Validation Messages
  static const String validationEmailRequired = 'Email is required';
  static const String validationEmailInvalid = 'Please enter a valid email';
  static const String validationPasswordRequired = 'Password is required';
  static const String validationPasswordLength = 'Password must be at least 6 characters';
  static const String validationNameRequired = 'Name is required';
  static const String validationPhoneInvalid = 'Please enter a valid phone number';
  static const String validationAddressRequired = 'Address is required';
  static const String validationTitleRequired = 'Title is required';
  static const String validationDescriptionRequired = 'Description is required';
}
