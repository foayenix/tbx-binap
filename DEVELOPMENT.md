# Development Guide

This document provides information for developers working on the HouseMate app.

## Getting Started

### Prerequisites

- Flutter SDK 3.50 or newer (tested with 3.50.4)
- Android Studio or Xcode (for mobile development)
- VS Code or Android Studio (recommended IDEs)
- Git

### Initial Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd housemate
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Firebase**
   Follow the instructions in [FIREBASE_SETUP.md](./FIREBASE_SETUP.md)

4. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── core/                    # Core utilities, config, and constants
│   ├── config/             # App configuration and theme
│   ├── constants/          # App-wide constants
│   ├── utils/              # Utility functions (validators, helpers)
│   └── errors/             # Error handling and exceptions
├── features/               # Feature modules (by domain)
│   ├── auth/              # Authentication feature
│   │   ├── data/          # Data layer (models, repositories, data sources)
│   │   ├── domain/        # Domain layer (entities, use cases)
│   │   └── presentation/  # Presentation layer (screens, widgets, providers)
│   ├── property/          # Property management
│   ├── bin_rota/          # Bin rota system
│   ├── maintenance/       # Maintenance requests
│   ├── chat/              # Group communication
│   └── tasks/             # Task management
├── shared/                 # Shared components across features
│   ├── widgets/           # Reusable UI widgets
│   ├── models/            # Shared data models
│   └── services/          # Shared services
├── routes/                 # App routing configuration
├── main.dart              # App entry point
└── app.dart               # App widget configuration
```

## Architecture

The app follows **Clean Architecture** principles with feature-based organization:

### Layers

1. **Presentation Layer** (`presentation/`)
   - UI screens and widgets
   - State management (Riverpod providers)
   - User input handling

2. **Domain Layer** (`domain/`)
   - Business logic and entities
   - Use cases (optional for MVP)
   - Pure Dart code, no dependencies on Flutter

3. **Data Layer** (`data/`)
   - Data models
   - Repositories (interface implementation)
   - Data sources (Firebase, local storage)

### State Management

We use **Riverpod** for state management:

```dart
// Provider example
final userProvider = StreamProvider<User?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.userStream;
});

// Consumer example
Consumer(
  builder: (context, ref, child) {
    final user = ref.watch(userProvider);
    return user.when(
      data: (user) => Text(user?.name ?? 'Guest'),
      loading: () => CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
    );
  },
)
```

## Development Workflow

### Creating a New Feature

1. **Create feature structure**
   ```bash
   mkdir -p lib/features/new_feature/{data,domain,presentation}/{models,repositories,entities,usecases,screens,widgets,providers}
   ```

2. **Define entities** (domain layer)
   ```dart
   class MyEntity {
     final String id;
     final String name;
     // ...
   }
   ```

3. **Create models** (data layer)
   ```dart
   class MyModel extends MyEntity {
     // Firestore serialization
     factory MyModel.fromFirestore(DocumentSnapshot doc) { }
     Map<String, dynamic> toFirestore() { }
   }
   ```

4. **Create repository** (data layer)
   ```dart
   class MyRepository {
     Future<MyEntity> getData() async { }
   }
   ```

5. **Create providers** (presentation layer)
   ```dart
   final myProvider = StreamProvider<MyEntity>((ref) {
     final repo = ref.watch(myRepositoryProvider);
     return repo.dataStream;
   });
   ```

6. **Build UI** (presentation layer)
   ```dart
   class MyScreen extends ConsumerWidget {
     @override
     Widget build(BuildContext context, WidgetRef ref) {
       final data = ref.watch(myProvider);
       // Build UI
     }
   }
   ```

### Coding Standards

#### Dart/Flutter Style

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart)
- Use `flutter analyze` to check for issues
- Format code with `dart format`

#### Naming Conventions

- **Files**: `snake_case` (e.g., `user_repository.dart`)
- **Classes**: `PascalCase` (e.g., `UserRepository`)
- **Variables/Functions**: `camelCase` (e.g., `getUserData`)
- **Constants**: `lowerCamelCase` (e.g., `primaryColor`)
- **Private**: Prefix with `_` (e.g., `_privateMethod`)

#### Widget Best Practices

- Extract reusable widgets into `shared/widgets/`
- Use `const` constructors when possible
- Keep widgets small and focused
- Prefer composition over inheritance

#### Example Widget

```dart
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(text),
    );
  }
}
```

### Git Workflow

1. **Create a feature branch**
   ```bash
   git checkout -b feature/new-feature
   ```

2. **Make changes and commit**
   ```bash
   git add .
   git commit -m "feat: add new feature"
   ```

3. **Push to remote**
   ```bash
   git push origin feature/new-feature
   ```

4. **Create pull request**
   - Use meaningful PR title
   - Describe changes in PR description
   - Request review from team

#### Commit Message Convention

Follow [Conventional Commits](https://www.conventionalcommits.org/):

- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation changes
- `style:` Code style changes (formatting)
- `refactor:` Code refactoring
- `test:` Adding tests
- `chore:` Maintenance tasks

Examples:
```
feat: add bin rota swap functionality
fix: resolve authentication timeout issue
docs: update Firebase setup guide
```

## Testing

### Running Tests

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/features/auth/auth_repository_test.dart
```

### Writing Tests

#### Unit Test Example

```dart
void main() {
  group('UserRepository', () {
    test('should create user successfully', () async {
      final repo = UserRepository();
      final user = await repo.createUser(email: 'test@test.com');
      expect(user.email, 'test@test.com');
    });
  });
}
```

#### Widget Test Example

```dart
void main() {
  testWidgets('LoginScreen renders correctly', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.text('Login'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });
}
```

## Debugging

### Firebase Debugging

```bash
# Enable Firebase debug logging
flutter run --dart-define=FIREBASE_DEBUG=true
```

### Network Debugging

Use [Charles Proxy](https://www.charlesproxy.com/) or Flutter DevTools Network tab to inspect API calls.

### State Debugging

Use [Riverpod DevTools](https://riverpod.dev/docs/devtools) to inspect provider state.

## Common Issues

### "Unhandled Exception: MissingPluginException"

Run:
```bash
flutter clean
flutter pub get
cd ios && pod install && cd ..  # iOS only
flutter run
```

### "Firebase not initialized"

Ensure `Firebase.initializeApp()` is called in `main()` before `runApp()`.

### Build errors after dependency update

```bash
flutter clean
flutter pub get
flutter pub upgrade
```

## Useful Commands

```bash
# Clean build artifacts
flutter clean

# Get dependencies
flutter pub get

# Update dependencies
flutter pub upgrade

# Analyze code
flutter analyze

# Format code
dart format lib/ test/

# Run app in debug mode
flutter run

# Run app in release mode
flutter run --release

# Build APK
flutter build apk

# Build iOS
flutter build ios

# Generate launcher icons
flutter pub run flutter_launcher_icons

# Run code generation (for Hive, etc.)
flutter pub run build_runner build --delete-conflicting-outputs
```

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Riverpod Documentation](https://riverpod.dev/)
- [Firebase for Flutter](https://firebase.flutter.dev/)
- [Effective Dart](https://dart.dev/guides/language/effective-dart)

## Getting Help

- Check existing issues in the repository
- Refer to the project README
- Consult Firebase setup guide
- Ask team members in project channel
