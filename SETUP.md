# FamilyGuard - Complete Setup Guide

## Overview

FamilyGuard is a production-quality Android parental control and digital wellbeing system consisting of:

- **FamilyGuard Parent App** (Flutter) - Remote management for parents
- **FamilyGuard Child Companion App** (Flutter + Kotlin) - Enforcement on child's device
- **Supabase Backend** - Cloud infrastructure (PostgreSQL, Auth, Realtime, Edge Functions)

---

## 1. Prerequisites

- Flutter SDK 3.2+ with Dart 3.2+
- Android Studio (for Kotlin native code)
- Supabase account (free tier sufficient for testing)
- Firebase account (for FCM notifications)
- Two Android devices or emulators for testing

---

## 2. Supabase Project Setup

### 2.1 Create Supabase Project

> **Note:** The Supabase URL and keys committed in `parent_app/lib/core/constants/api_constants.dart` and `child_app/lib/core/constants/app_constants.dart` belong to a project that has been **deleted** (the domain no longer resolves). You must create a new project and replace them before the apps can connect.

1. Go to [https://supabase.com](https://supabase.com) and sign in
2. Create a new project
3. Note your **Supabase URL** and **anon key** from Settings > API
4. Replace the values in `parent_app/lib/core/constants/api_constants.dart` and `child_app/lib/core/constants/app_constants.dart`

### 2.2 Run Database Migrations

The repo includes `supabase/config.toml`, so the Supabase CLI works out of the box. You can push the migrations from the `supabase/` directory:

```bash
cd supabase
supabase link --project-ref YOUR_PROJECT_REF
supabase db push
```

Or, in the Supabase SQL Editor, run the files in order:

1. Open SQL Editor
2. Copy and paste the contents of `supabase/migrations/001_schema.sql`
3. Execute
4. Copy and paste `supabase/migrations/002_rls.sql`
5. Execute
6. Copy and paste `supabase/migrations/003_functions.sql`
7. Execute

### 2.3 Configure Authentication

1. Go to Authentication > Settings
2. Enable **Email + Password** sign-in
3. (Optional) Configure additional providers
4. Go to Authentication > Policies and verify RLS is enabled

### 2.4 Deploy Edge Functions

Install Supabase CLI:

```bash
# Install Supabase CLI
npm install -g supabase
# OR
winget install supabase.cli

# Login
supabase login

# Link to your project
supabase link --project-ref YOUR_PROJECT_REF

# Deploy edge functions
supabase functions deploy pair-device
supabase functions deploy sync-usage
supabase functions deploy sync-apps
supabase functions deploy send-command
supabase functions deploy process-commands
```

### 2.5 Configure Supabase Realtime

1. Go to Database > Replication
2. Enable replication for tables: `devices`, `commands`, `app_restrictions`, `schedules`

---

## 3. Firebase Cloud Messaging Setup

### 3.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project (or use existing)
3. Register Android apps:
   - `com.familyguard.parent_app` (Parent App)
   - `com.familyguard.child_app` (Child App)
4. Download `google-services.json` for each app
5. Place them in:
   - `parent_app/android/app/google-services.json`
   - `child_app/android/app/google-services.json`

### 3.2 Get FCM Credentials

1. Go to Project Settings > Cloud Messaging
2. Note the **Server Key** (for Supabase notifications)

---

## 4. Flutter Setup

### 4.1 Install Dependencies

```bash
# Parent App
cd parent_app
flutter pub get
cd ..

# Child App
cd child_app
flutter pub get
cd ..
```

### 4.2 Configure API Constants

Update the API keys in both apps:

**Parent App:** `parent_app/lib/core/constants/api_constants.dart`

```dart
static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
static const String fcmServerKey = 'YOUR_FCM_SERVER_KEY';
```

**Child App:** `child_app/lib/core/constants/app_constants.dart`

```dart
static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

### 4.3 Update Android Package Names

**Parent App:** `parent_app/android/app/build.gradle`
- Verify `applicationId "com.familyguard.parent_app"` matches

**Child App:** `child_app/android/app/build.gradle`
- Verify `applicationId "com.familyguard.child_app"` matches

### 4.4 Android Manifest Permissions

**Parent App** (`parent_app/android/app/src/main/AndroidManifest.xml`):

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

**Child App** (`child_app/android/app/src/main/AndroidManifest.xml`):

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.PACKAGE_USAGE_STATS"
    tools:ignore="ProtectedPermissions"/>
<uses-permission android:name="android.permission.BIND_DEVICE_ADMIN"/>
<uses-permission android:name="android.permission.QUERY_ALL_PACKAGES"
    tools:ignore="QueryAllPackagesPermission"/>
```

---

## 5. Android Permission Explanations

| Permission | Required By | Purpose |
|-----------|-------------|---------|
| `INTERNET` | Both | Supabase and Firebase communication |
| `ACCESS_NETWORK_STATE` | Both | Detect online/offline status |
| `FOREGROUND_SERVICE` | Child | Background sync and restriction enforcement |
| `RECEIVE_BOOT_COMPLETED` | Child | Restart sync service after reboot |
| `POST_NOTIFICATIONS` | Both | Show restriction and update notifications |
| `PACKAGE_USAGE_STATS` | Child | Track app usage time (Android UsageStatsManager) |
| `BIND_DEVICE_ADMIN` | Child | Device Policy Manager for app restrictions |
| `QUERY_ALL_PACKAGES` | Child | List installed apps for management |

---

## 6. Device Owner Enrollment (Optional, Recommended)

For stronger restriction enforcement, enable Device Owner mode:

### ADB Method (Development):

```bash
# Install the app first
adb install -r child_app/build/app/outputs/flutter-apk/app-release.apk

# Set as device owner (requires USB debugging)
adb shell dpm set-device-owner com.familyguard.child_app/.DevicePolicyHandler$FamilyGuardDeviceAdminReceiver

# Verify
adb shell dumpsys device_policy
```

### Device Policy Controller Method (Production):

For enterprises, use Android Enterprise or a DPC app to manage enrollment.

**What Device Owner enables:**
- Hide/unhide apps without user interaction
- Lock screen remotely
- Wipe device (emergency only)
- Prevent uninstallation of FamilyGuard

**Note:** Without Device Owner, the app falls back to `PackageManager.setApplicationEnabledSetting()` for restrictions.

---

## 7. Running the Apps

### 7.1 Build Parent App

```bash
cd parent_app

# Debug build
flutter run

# Release APK
flutter build apk --release

# App bundle for Play Store
flutter build appbundle --release
```

### 7.2 Build Child App

```bash
cd child_app

# Debug build
flutter run

# Release APK
flutter build apk --release

# App bundle for Play Store
flutter build appbundle --release
```

---

## 8. Testing Parent-Child Communication

### 8.1 Enrollment Flow

1. **Parent App:** Sign up/in, go to Devices > Add Device
2. Enter a device name (e.g., "Ali's Phone")
3. A **pairing code** (8 characters) is generated
4. **Child App:** Open app, tap "Pair with Parent"
5. Enter the same 8-character code
6. Grant required permissions (Usage Access, Notifications)
7. Device is now paired and active

### 8.2 Testing Commands

1. **Parent App:** Go to Device Details > Block App
2. Select an app to block
3. Child App receives the command (via Supabase Realtime or next sync)
4. The restricted app is blocked on the child device
5. Verify by opening the app on the child device

### 8.3 Testing Screen Time

1. Use the child device normally for a few minutes
2. **Parent App:** Go to Dashboard or Screen Time
3. Usage data should appear within 15 minutes (sync interval)

---

## 9. Architecture Summary

```
┌─────────────────────────────────────────────────────────────┐
│                    PARENT APP (Flutter)                      │
│  UI · Auth · Dashboard · Devices · Rules · Analytics        │
│  │                                                          │
│  │ Supabase SDK · FCM · Riverpod · GoRouter · Material 3    │
└──────────────────────┬──────────────────────────────────────┘
                       │
               ┌───────┴───────┐
               │   SUPABASE    │
               │  PostgreSQL   │
               │  Auth · RLS   │
               │  Realtime     │
               │  Edge Funcs   │
               └───────┬───────┘
                       │
┌──────────────────────┴──────────────────────────────────────┐
│                    CHILD APP (Flutter + Kotlin)              │
│  UI · Enrollment · Restriction · Tracking · Sync            │
│  │                                                          │
│  │ Supabase SDK · FCM · WorkManager · DevicePolicyManager   │
│  │ UsageStatsManager · MethodChannel · EventChannel          │
└─────────────────────────────────────────────────────────────┘
```

### Data Flow

1. **Parent → Child (Real-time):** Commands inserted in Supabase, Child receives via Realtime subscription
2. **Parent → Child (Fallback):** Child polls for pending commands every 5 minutes via WorkManager
3. **Child → Parent:** Usage data uploaded every 15 minutes, stored in `usage_records`
4. **Child → Parent (Requests):** Access requests stored in `access_requests`, parent notified via FCM

---

## 10. Security Model

### Row Level Security (RLS)

- **Parents** can only access their own profile and linked devices
- **Parents** can CRUD restrictions, schedules, and view usage for their devices
- **Child device** can only read its own configuration
- **Child device** cannot modify restrictions or schedules
- Commands are validated server-side via Edge Functions
- All database access uses the anon key with RLS enforcement
- Service role key is NEVER exposed in client apps

### Pairing Security

- Pairing codes are 8-character alphanumeric strings
- Codes expire after 10 minutes
- Codes are stored hashed in the database
- After pairing, a unique device identifier is generated

### Child Device Identity (x-device-id)

The child app runs **without a user account** (anon key only). After pairing it identifies itself to the backend with an `x-device-id` request header whose value is the device's `device_identifier`. Every RLS policy that grants the child access resolves the device through this header, so a device can only ever read or modify its own family's data. Pairing itself goes through the `pair-device` edge function (service role), since anonymous clients cannot read the `devices` table under RLS.

### Data Privacy

- **NOT collected:** Messages, passwords, keystrokes, camera/mic recordings, file contents
- **Collected only:** App names, usage duration, package names (for restriction enforcement)
- All data is encrypted in transit (HTTPS)
- Local storage uses `flutter_secure_storage`

---

## 11. Database Tables

| Table | Purpose |
|-------|---------|
| `profiles` | User accounts (parent/child) |
| `devices` | Enrolled child devices |
| `installed_apps` | Synced apps from child device |
| `app_restrictions` | Per-app restriction rules |
| `schedules` | Time-based restriction schedules |
| `schedule_apps` | Apps linked to schedules |
| `usage_records` | Daily app usage data |
| `commands` | Remote commands from parent to child |
| `access_requests` | Child requests for additional time |
| `notifications` | Parent notifications |
| `audit_logs` | Security and tamper events |
| `focus_sessions` | Focus mode sessions |
| `focus_allowed_apps` | Apps allowed during focus mode |

---

## 12. Troubleshooting

### "Invalid or expired pairing code"
- Generate a new code from the Parent App
- Ensure both apps are on the same network
- Check that the code hasn't expired (10 min limit)
- Verify the `pair-device` edge function is deployed (`supabase functions deploy pair-device`)

### No usage data appearing
- Verify Usage Access permission is granted on child device
- Wait for sync interval (up to 15 minutes)
- Check Supabase Realtime is enabled

### App restriction not working
- Check Device Admin is enabled on child device
- Without Device Owner, some OEMs block app disabling
- Check `app_restrictions` table has the correct entry

### FCM Notifications not received
- Verify `google-services.json` is correctly placed
- Check Firebase project has both Android apps registered
- Ensure notification permissions are granted

---

## 13. Production Deployment Checklist

- [ ] Update all API keys and URLs
- [ ] Run Supabase migrations on production database
- [ ] Deploy Edge Functions
- [ ] Configure proper RLS policies
- [ ] Set up Firebase Cloud Messaging
- [ ] Generate release signing keys
- [ ] Build signed APKs/AABs
- [ ] Test on physical devices (not just emulators)
- [ ] Verify offline enforcement works
- [ ] Test notification delivery
- [ ] Review privacy policy and data handling
- [ ] Remove all debug logging
- [ ] Enable ProGuard/R8 obfuscation

---

## 14. Project Structure

```
familyguard/
├── parent_app/               # Flutter Parent App
│   ├── lib/
│   │   ├── core/             # Constants, theme, router, services
│   │   ├── features/         # Auth, dashboard, devices, etc.
│   │   └── shared/           # Shared widgets
│   ├── android/              # Android native config
│   └── pubspec.yaml
│
├── child_app/                # Flutter Child App
│   ├── lib/
│   │   ├── core/             # Constants, services, storage, sync
│   │   └── features/         # Enrollment, restrictions, usage, etc.
│   ├── android/              # Android native config + Kotlin
│   │   └── app/src/main/kotlin/com/familyguard/child_app/
│   │       ├── MainActivity.kt
│   │       ├── UsageStatsHandler.kt
│   │       ├── DevicePolicyHandler.kt
│   │       ├── RestrictionEnforcer.kt
│   │       ├── WorkManagerScheduler.kt
│   │       ├── NotificationHandler.kt
│   │       └── BootReceiver.kt
│   └── pubspec.yaml
│
└── supabase/
    ├── migrations/           # SQL schema + RLS + functions
    ├── functions/            # Edge Functions
    └── seed.sql              # Optional seed data
```

---

## 15. Key Libraries Used

### Parent App
- `flutter_riverpod` - State management
- `go_router` - Navigation
- `supabase_flutter` - Backend
- `firebase_messaging` - Push notifications
- `fl_chart` - Analytics charts
- `google_fonts` - Typography
- `flutter_secure_storage` - Secure local storage
- `qr_flutter` / `mobile_scanner` - QR pairing
- `cached_network_image` - Image caching
- `shimmer` - Loading effects
- `intl` - Date/time formatting

### Child App
- `flutter_riverpod` - State management
- `go_router` - Navigation
- `supabase_flutter` - Backend
- `firebase_messaging` - Push notifications
- `flutter_secure_storage` - Secure local storage
- `connectivity_plus` - Network monitoring
- `sqflite` - Local database for offline caching
- `device_info_plus` - Device info
- `package_info_plus` - App version
- `wakelock_plus` - Keep service alive

---

## 16. Building for Release

### Parent App

```bash
cd parent_app

# Clean
flutter clean

# Get dependencies
flutter pub get

# Build release APK
flutter build apk --release --split-per-abi

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

### Child App

```bash
cd child_app

# Clean
flutter clean

# Get dependencies
flutter pub get

# Build release APK
flutter build apk --release --split-per-abi

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

**Important:** Before building for release, update `android/app/build.gradle` with your signing configuration.
