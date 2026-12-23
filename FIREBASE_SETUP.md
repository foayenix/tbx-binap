# Firebase Setup Guide

This guide will walk you through setting up Firebase for the HouseMate app.

## Prerequisites

- Flutter SDK installed
- Firebase account (free tier is sufficient for MVP)
- FlutterFire CLI installed

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `housemate-app` (or your preferred name)
4. Enable Google Analytics (optional but recommended)
5. Complete project creation

## Step 2: Install FlutterFire CLI

```bash
# Install FlutterFire CLI globally
dart pub global activate flutterfire_cli

# Make sure it's in your PATH
export PATH="$PATH":"$HOME/.pub-cache/bin"
```

## Step 3: Configure Firebase for Flutter

Run the following command in your project root:

```bash
flutterfire configure
```

This will:
- Ask you to select your Firebase project
- Automatically generate `firebase_options.dart`
- Configure iOS and Android apps
- Download necessary configuration files

## Step 4: Enable Firebase Services

### Authentication
1. In Firebase Console, go to **Authentication** → **Get started**
2. Enable **Email/Password** sign-in method
3. (Optional) Enable **Email link (passwordless sign-in)**

### Firestore Database
1. Go to **Firestore Database** → **Create database**
2. Start in **production mode** (we'll update security rules later)
3. Choose a location (select closest to your target users)

### Cloud Storage
1. Go to **Storage** → **Get started**
2. Start in **production mode**
3. Keep default location

### Cloud Messaging (Push Notifications)
1. Go to **Cloud Messaging**
2. No additional setup needed at this stage

## Step 5: Update Security Rules

### Firestore Security Rules

Go to **Firestore Database** → **Rules** and replace with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }

    function isPropertyMember(propertyId) {
      return isAuthenticated() &&
             get(/databases/$(database)/documents/Properties/$(propertyId)).data.tenants.hasAny([request.auth.uid]);
    }

    function isPropertyLandlord(propertyId) {
      return isAuthenticated() &&
             get(/databases/$(database)/documents/Properties/$(propertyId)).data.landlordId == request.auth.uid;
    }

    // Users collection
    match /Users/{userId} {
      allow read: if isAuthenticated() && request.auth.uid == userId;
      allow create: if isAuthenticated() && request.auth.uid == userId;
      allow update: if isAuthenticated() && request.auth.uid == userId;
      allow delete: if isAuthenticated() && request.auth.uid == userId;
    }

    // Properties collection
    match /Properties/{propertyId} {
      allow read: if isPropertyMember(propertyId) || isPropertyLandlord(propertyId);
      allow create: if isAuthenticated();
      allow update, delete: if isPropertyLandlord(propertyId);
    }

    // Bin Rota
    match /BinRota/{propertyId}/{document=**} {
      allow read: if isPropertyMember(propertyId);
      allow write: if isPropertyMember(propertyId) || isPropertyLandlord(propertyId);
    }

    // Maintenance Issues
    match /MaintenanceIssues/{propertyId}/{document=**} {
      allow read: if isPropertyMember(propertyId);
      allow create: if isPropertyMember(propertyId);
      allow update: if isPropertyMember(propertyId) || isPropertyLandlord(propertyId);
    }

    // Messages
    match /Messages/{propertyId}/{document=**} {
      allow read, write: if isPropertyMember(propertyId);
    }

    // Tasks
    match /Tasks/{propertyId}/{document=**} {
      allow read: if isPropertyMember(propertyId);
      allow create, update: if isPropertyMember(propertyId) || isPropertyLandlord(propertyId);
    }

    // Visitors
    match /Visitors/{propertyId}/{document=**} {
      allow read, create: if isPropertyMember(propertyId);
      allow update, delete: if isPropertyMember(propertyId);
    }

    // Notices
    match /Notices/{propertyId}/{document=**} {
      allow read: if isPropertyMember(propertyId) || isPropertyLandlord(propertyId);
      allow create: if isPropertyMember(propertyId);
      allow update: if isPropertyLandlord(propertyId);
    }
  }
}
```

### Storage Security Rules

Go to **Storage** → **Rules** and replace with:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /profile_images/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }

    match /issue_images/{propertyId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }

    match /task_images/{propertyId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }

    match /bin_images/{propertyId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }

    match /message_images/{propertyId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

## Step 6: Update Flutter Code

After running `flutterfire configure`, update `lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase - UNCOMMENT THIS
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ... rest of your code
}
```

## Step 7: Test the Setup

Run the app to ensure Firebase is properly configured:

```bash
flutter run
```

You should see Firebase initialization logs in the console.

## iOS Additional Setup (if targeting iOS)

1. Open `ios/Runner.xcworkspace` in Xcode
2. Ensure the bundle identifier matches Firebase configuration
3. Add `GoogleService-Info.plist` to the Runner folder (should be auto-added by FlutterFire)
4. Update `ios/Podfile` minimum iOS version to 12.0:
   ```ruby
   platform :ios, '12.0'
   ```

## Troubleshooting

### Issue: "No Firebase App"
- Ensure `Firebase.initializeApp()` is called before `runApp()`
- Check that `firebase_options.dart` exists

### Issue: "Permission denied" in Firestore
- Verify security rules are published
- Check that user is authenticated before making requests

### Issue: Build errors on Android
- Run `flutter clean`
- Delete `android/app/google-services.json` and re-run `flutterfire configure`
- Ensure minimum SDK version is 21 in `android/app/build.gradle.kts`

### Issue: Build errors on iOS
- Run `cd ios && pod install && cd ..`
- Clean Xcode build folder: `rm -rf ios/Pods ios/Podfile.lock`

## Next Steps

- Test authentication flow
- Create test users
- Test Firestore read/write operations
- Set up Cloud Functions (for automated tasks like bin rota generation)

## Useful Commands

```bash
# Reconfigure Firebase
flutterfire configure

# Clean and rebuild
flutter clean && flutter pub get

# Run with Firebase debug logging
flutter run --dart-define=FIREBASE_DEBUG=true
```

## Resources

- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
- [Firebase Security Rules](https://firebase.google.com/docs/rules)
