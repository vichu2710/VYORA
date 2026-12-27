# VYORA MVP – Flutter + Supabase

A starter app for Android and Web with:
- Email sign-up and login
- Local business search and category filters
- Business listing submission
- Customer booking requests
- Customer booking history
- Dark purple/cyan UI

## 1. Requirements
Install:
- Flutter SDK (stable)
- Android Studio (Android SDK/emulator)
- VS Code or Android Studio
- A Supabase account and project

Check Flutter:
```bash
flutter doctor
```

## 2. Create Supabase backend
1. Create a new Supabase project.
2. Open **SQL Editor** in the Supabase dashboard.
3. Paste and run `supabase/schema.sql`.
4. Open **Project Settings > API**.
5. Copy the Project URL and anon/public key.

Use only the anon/public key in the app. Never put the `service_role` key in client code.

## 3. Run the app
From this project folder:

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

For web:
```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

For Android APK:
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```
APK output:
`build/app/outputs/flutter-apk/app-release.apk`

For web build:
```bash
flutter build web --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```
Web output: `build/web`

## 4. Test flow
1. Create an account using email/password.
2. Sign in.
3. Open **Business** and submit a test listing.
4. Return to **Home** and search for the listing.
5. Tap **Request booking**.
6. Open **Bookings** to see the request.

If email confirmation is enabled, verify the account before logging in.

## 5. Important production work still required
This is an MVP starter, not a finished public marketplace. Before real launch:
- Add business-owner booking inbox and accept/reject actions.
- Add admin moderation and verification workflow.
- Verify business identity/documents before displaying a verified badge.
- Add phone OTP only if required and configure a trusted SMS provider.
- Add image uploads using Supabase Storage with strict policies.
- Add pagination, server-side search, spam/rate limiting and abuse reporting.
- Add privacy policy, terms, account deletion and support contact.
- Test RLS policies with separate customer and business-owner accounts.
- Configure Android app ID, signing key, web hosting and backups.
- Do not collect sensitive information unless essential.

## 6. Suggested next development stages
Stage 1: MVP core (included starter)
Stage 2: Provider booking management, ratings, report/complaint flow
Stage 3: Market product catalog and enquiries
Stage 4: Tamil/English localization, voice search and notifications
Stage 5: Admin console, analytics and production hardening
