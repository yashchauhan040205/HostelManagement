# Firebase Setup Instructions

## Quick Setup (Recommended)

### Option 1: Using FlutterFire CLI (Automatic)

1. Install FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
```

2. Login to Firebase:
```bash
firebase login
```

3. Configure Firebase for your project:
```bash
flutterfire configure
```

This will automatically:
- Create/select a Firebase project
- Register your app
- Download configuration files
- Generate firebase_options.dart with correct values

### Option 2: Manual Setup

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or select existing project
3. Follow the setup wizard

## Step 2: Enable Authentication

1. In Firebase Console, go to **Authentication**
2. Click **Get Started**
3. Go to **Sign-in method** tab
4. Enable **Email/Password** provider
5. Click **Save**

## Step 3: Register Your App

### For Web:
1. In Project Settings, click **Add app** > **Web** (</> icon)
2. Register app with a nickname (e.g., "Hostel Admin Web")
3. Copy the Firebase configuration object
4. Update `lib/firebase_options.dart` - replace the `web` configuration
5. Also update `web/index.html` with the same config

### For Android:
1. In Project Settings, click **Add app** > **Android**
2. Register with package name: `com.example.hostel_room_allocation_admin_panel`
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`
5. Update `lib/firebase_options.dart` - replace the `android` configuration

### For iOS:
1. In Project Settings, click **Add app** > **iOS**
2. Register with bundle ID: `com.example.hostelRoomAllocationAdminPanel`
3. Download `GoogleService-Info.plist`
4. Add it to `ios/Runner/` in Xcode
5. Update `lib/firebase_options.dart` - replace the `ios` configuration

### For Windows:
1. In Project Settings, go to your **Web app**
2. Copy the same configuration as web
3. Update `lib/firebase_options.dart` - replace the `windows` configuration

## Step 4: Create Test User

1. In Firebase Console > **Authentication** > **Users**
2. Click **Add user**
3. Email: `admin@admin.com`
4. Password: `Admin123!` (or your choice)
5. Click **Add user**

## Step 5: Run the App

```bash
flutter pub get
flutter run -d chrome  # For web
# or
flutter run -d windows  # For Windows
```

## Troubleshooting

### Blank screen on web
- Make sure Firebase config is added to `web/index.html`
- Check browser console (F12) for errors
- Verify `firebase_options.dart` has correct web configuration

### Authentication not working
- Verify Email/Password auth is enabled in Firebase Console
- Check that test user exists in Authentication > Users
- Look for error messages in debug console

### Build errors
- Run `flutter clean` and `flutter pub get`
- Make sure all Firebase packages are up to date in `pubspec.yaml`
