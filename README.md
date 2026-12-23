# HouseMate - Household Management App

A purpose-built household management platform that eliminates WhatsApp chaos by organizing bin rotas, maintenance requests, and tenant communication in one structured system.

## Features

- **Bin Rota Management**: Automated weekly bin duty rotation with reminders and swap functionality
- **Maintenance Reporting**: Easy issue reporting with photos and status tracking
- **Group Communication**: Property-specific group chat and announcements
- **Task Management**: Custom household chores and task tracking
- **Visitor Logging**: Track guest visits and notify housemates
- **Multi-User Support**: Separate experiences for landlords and tenants

## Tech Stack

- **Framework**: Flutter
- **State Management**: Riverpod
- **Backend**: Firebase (Auth, Firestore, Storage, Cloud Messaging)
- **Local Storage**: Hive
- **Navigation**: go_router

## Project Structure

```
lib/
├── core/                 # Core utilities and configuration
│   ├── config/          # App configuration and theme
│   ├── constants/       # App-wide constants
│   ├── utils/           # Utility functions
│   └── errors/          # Error handling
├── features/            # Feature modules
│   ├── auth/           # Authentication
│   ├── property/       # Property management
│   ├── bin_rota/       # Bin rota system
│   ├── maintenance/    # Maintenance requests
│   ├── chat/           # Group communication
│   └── tasks/          # Task management
├── shared/              # Shared components
│   ├── widgets/        # Reusable widgets
│   ├── models/         # Shared data models
│   └── services/       # Shared services
└── routes/              # App routing
```

## Getting Started

### Prerequisites

- Flutter SDK 3.50 or newer (tested with 3.50.4)
- Firebase account
- iOS development: Xcode and CocoaPods
- Android development: Android Studio

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd housemate
```

2. Install dependencies
```bash
flutter pub get
```

The iOS folder is not in this repository. To build for iOS, create it first (first time only):
```bash
flutter create --platforms=ios .
```

3. Configure Firebase
   - Create a Firebase project
   - Add iOS and Android apps
   - Download configuration files:
     - `google-services.json` for Android
     - `GoogleService-Info.plist` for iOS
   - Run FlutterFire CLI:
   ```bash
   flutterfire configure
   ```

4. Run the app
```bash
flutter run
```

## Development Phases

- **Phase 1 (Weeks 1-3)**: Foundation - Auth, Property Management, UI Framework
- **Phase 2 (Weeks 4-8)**: Core Features - Bin Rota, Maintenance, Chat, Tasks
- **Phase 3 (Weeks 9-12)**: Polish & Testing
- **Phase 4 (Weeks 13-16)**: Launch Preparation

## Contributing

This is a private project. For team members contributing:

1. Create a feature branch from `main`
2. Make your changes
3. Submit a pull request with detailed description
4. Ensure all tests pass

## License

Proprietary - All rights reserved

## Contact

For questions or support, contact: [Your contact information]
