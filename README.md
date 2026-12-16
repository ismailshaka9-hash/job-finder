# ShaqoHel

A modern Flutter job finder application with seeker and administrator workflows.

## Run

```bash
flutter pub get
flutter run
```

## Demo login

Use any valid email format and a password of at least 6 characters. Enable **Sign in as administrator** to open the admin dashboard.

## Firebase setup

The app includes Firebase-ready dependencies and secure Firestore/Storage rules. To connect a real project:

1. Run `flutterfire configure`.
2. Add `firebase_options.dart` and initialize Firebase in `main.dart`.
3. Deploy `firestore.rules` and `storage.rules` with Firebase CLI.
4. Create an `admins/{uid}` document only from trusted backend code or an admin provisioning process.

Before production, replace demo authentication switching and seeded local data with Firebase Authentication and Firestore repositories.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
