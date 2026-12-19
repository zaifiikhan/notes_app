# Firebase Notes Application

A Flutter notes app with Firebase Authentication and Cloud Firestore, built as **Task 03 (Week 3)** of the **Devixo Solutions App Development Internship Program**. Users can securely register, log in and manage personal notes that are stored online and updated in real time.

## Student

- **Name:** Muhammad Huzaifa
- **Domain:** App Development
- **University:** Kohat University of Science & Technology (KUST)
- **Degree:** BS Computer Science (2022 - 2026)

## Features

### Authentication (Firebase Auth)
- Register with name, email and password
- Login with email and password
- Forgot password (reset email)
- Logout
- Friendly error messages for wrong credentials, weak passwords, etc.

### Notes Management (Cloud Firestore)
- Add notes
- Edit notes
- Delete notes (with confirmation dialog)
- Search notes by title or content
- Pin important notes to the top
- Colour-coded note cards
- Grid / list view toggle
- Notes stored online per user (`users/{uid}/notes`) with **real-time updates**

### UI
- Material Design 3, responsive layout
- **Dark mode** with a toggle in the app bar (preference saved on device)

### Bonus
- Attach an image to a note from the gallery (Firebase Storage, optional)

## Technologies Used

- Flutter, Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Storage (optional)
- `image_picker` and `shared_preferences` packages
- Android Studio, Git & GitHub

## Project Structure

```
lib/
  main.dart                        <- Firebase init + AuthGate
  models/note.dart                 <- Note model
  services/auth_service.dart       <- register / login / reset / logout
  services/notes_service.dart      <- Firestore CRUD + real-time stream
  screens/ (login, register, forgot_password, home, note_editor)
  widgets/ (note_card, auth_widgets)
  theme/app_theme.dart             <- light/dark themes + note colours
```

## Firebase Setup

1. Create a project at [console.firebase.google.com](https://console.firebase.google.com).
2. Add an Android app with package name `com.example.notes_app` and place the downloaded `google-services.json` in `android/app/`.
3. Enable **Authentication → Email/Password**.
4. Create **Cloud Firestore** and publish these rules so each user only accesses their own notes:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/notes/{noteId} {
      allow read, write: if request.auth != null
                         && request.auth.uid == userId;
    }
  }
}
```

5. Add the Google Services Gradle plugin (see `HOW_TO_RUN.txt` for the exact lines).

## Installation / Run Instructions

1. Make sure Flutter is installed and `flutter doctor` shows the Android toolchain.
2. Clone this repository and complete the Firebase setup above.
3. Run `flutter pub get`
4. Connect an Android phone (USB debugging ON) or start an emulator.
5. Run `flutter run`

## Screenshots

| Login | Register | Home (Notes) |
|---|---|---|
| <img src="screenshots/login.png" width="220"> | <img src="screenshots/register.png" width="220"> | <img src="screenshots/home.png" width="220"> |

| Note Editor | Search | Dark Mode |
|---|---|---|
| <img src="screenshots/editor.png" width="220"> | <img src="screenshots/search.png" width="220"> | <img src="screenshots/dark.png" width="220"> |
