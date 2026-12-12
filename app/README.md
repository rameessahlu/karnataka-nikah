# The app

An invite-only nikah app. Families log in with a username and password that the Rishta Coordinator gives them on WhatsApp. They browse verified profiles, send interest (up to 5 a day), and accept or decline interest. Photos and phone numbers are never in the app: the Rishta Coordinator shares them on WhatsApp once both families agree.

Android first. The same code builds for iOS later.

## How it is built

| Part | Tool | Why |
| --- | --- | --- |
| App | **Flutter** (Dart) | One code base for Android and iOS. Good right-to-left (Urdu) support. Fast on cheap Android phones. |
| Login | **Firebase Auth** | Username + password. The username is turned into a hidden email (`<username>@members.nikah.invalid`), so nothing is ever emailed. |
| Data | **Cloud Firestore** (Mumbai, `asia-south1`) | Profile data lives on the server and is read only after login. Nothing is bundled in the app. |
| Admin actions | **Cloud Functions** (`backend/functions`) | Creating logins, resetting passwords, status changes, sending and answering interest, deleting accounts. |
| Web pages | **Firebase Hosting** (`backend/hosting`) | Privacy policy, terms and the delete-account page the Play Store asks for. |

If you ever move off Firebase (for example to AWS), the data is plain documents and the rules live in two files: `backend/firestore.rules` and `backend/functions/src/index.ts`.

## Change the name (one place)

Edit **`app/brand.json`**: app name (English and Urdu), Play Store id, support WhatsApp number, and the links to the privacy policy, terms and delete-account pages. Android reads the name and id from this file. The web pages read it too when you deploy.

- `applicationId` can **never** change after the first Play Store upload. Pick it with the final name, for example `in.bharosanikah.app`.
- When iOS work starts, also set `CFBundleDisplayName` in `ios/Runner/Info.plist`.

## Who is who

- **Families** have a record in `users/{uid}` and a profile in `profiles/{id}`.
- **The Rishta Coordinator and the owner** are admins: they have a document in `admins/{uid}`. They see a "Rishta Coordinator" area: profiles, accepted interests to handle, reports, and settings (free-until date, fee, support number).
- Profile status: **Active** (listed), **Engaged** / **On hold** (hidden, login still works), **Married** / **Removed** (hidden, login switched off). Profiles are never deleted except when the family asks, or for scammers.

## First-time setup (about 1 hour)

You need a Google account, Node 22, Flutter 3.50 and Java 21.

1. **Create the Firebase project** at <https://console.firebase.google.com>. Turn off Google Analytics (not needed).
2. **Switch to the Blaze plan** (Usage and billing). Cloud Functions need it. At our size it costs ₹0: the free quota is 20 lakh function calls a month and 50,000 database reads a day. Set a **budget alert of ₹100 a month** so you hear about any surprise.
3. **Firestore**: create the database in **asia-south1 (Mumbai)**, production mode.
4. **Authentication**: enable **Email/Password** sign-in. Then under Settings, turn on **email enumeration protection**.
5. **Deploy the backend** from the `backend` folder:
   ```bash
   cd backend/functions && npm ci && cd ..
   npx --prefix functions firebase login
   npx --prefix functions firebase use --add        # pick your project
   npx --prefix functions firebase deploy           # rules, indexes, functions, web pages
   ```
6. **Make the Rishta Coordinator's login** (and yours). Download a service account key (Project settings → Service accounts), keep it private, then:
   ```bash
   cd backend/functions
   GOOGLE_APPLICATION_CREDENTIALS=~/key.json node scripts/make-admin.mjs <project-id> coordinator '<a strong password>' "Her name"
   ```
   Delete the key file afterwards.
7. **Connect the app**: in `app/`, run `dart pub global activate flutterfire_cli` then `flutterfire configure` and pick the project and Android (and iOS later). This replaces `lib/firebase_options.dart`.
8. **Set the links** in `brand.json` to your hosting address, for example `https://<project-id>.web.app/privacy`.
9. **Open the app as the Rishta Coordinator**, go to Settings and set the **free-until date** (6 months from launch) and the support WhatsApp number.

## Day to day (the Rishta Coordinator)

1. After verifying a family, tap **Add profile**, fill the details, tick "I checked this family", and save.
2. The app shows a username and first password. Tap **Send on WhatsApp**. The family sets its own password at first login.
3. **Accepted** tab: when two families agree, WhatsApp both, collect ₹100 by UPI if the fee applies, then tick **Fee paid** and **Contacts shared**.
4. **Reports** tab: look into each report. Use **Change status → Removed** for scammers.
5. Forgotten password: open the profile → **Reset password** → send the new one on WhatsApp.
6. Married: open the profile → **Change status → Married**.

## Run it on your computer (no Firebase project needed)

```bash
cd backend/functions && npm ci && npm run serve        # starts local Firebase emulators
node scripts/seed-emulator.mjs                         # in another terminal: sample data
cd app && flutter run -d chrome --dart-define=USE_EMULATOR=true
```

Logins: `coordinator` / `coordinator-pass-1` (Rishta Coordinator), `demo` / `demo-pass-1` (a family). Other sample families: `<name>` / `<name>-pass-1` (for example `ayesha` / `ayesha-pass-1`), and they are asked to set a new password.

## Tests

- Backend: `cd backend/functions && npm test` runs 13 checks of the rules and functions on the emulator (only the Rishta Coordinator creates logins, under-age profiles are refused, 5 interests a day, blocked families can't send interest, married logins are switched off, account deletion removes everything, and more).
- App: `cd app && flutter analyze && flutter test`.
- GitHub runs both, and builds a test APK, on every pull request (`.github/workflows/ci.yml`).

## Release build for the Play Store

1. Make an upload key once: `keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`. Keep it and its password safe; losing it is painful.
2. Create `app/android/key.properties` (never commit it):
   ```
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=/full/path/to/upload-keystore.jks
   ```
3. `flutter build appbundle` and upload `build/app/outputs/bundle/release/app-release.aab`.

See `docs/play-store-checklist.md` for the store listing, data safety answers and the reviewer login.
