# Flutter Firebase E-Learning Base App Plan

## Summary
- Add a simple Android-first Flutter app foundation that replaces the default counter app with Firebase-backed authentication and profile management.
- Use `FirebaseAuth` for login, register, logout, and password changes.
- Use `Cloud Firestore` for user profile data.
- Use `Firebase Storage` for profile pictures.
- Use a `Drawer`-based authenticated home screen with `My Account`, `Edit Profile`, and `Logout`.

## Key Changes
### Project setup
- Add required packages: `firebase_core`, `cloud_firestore`, `firebase_storage`, `image_picker`, and keep `firebase_auth`.
- Configure Firebase for Android only.
- Keep the Android application id as `com.example.e_learningapp` and register that app in Firebase.
- Add the Android Google Services plugin wiring.
- Add placeholder Firebase options and an example `google-services.json` template so real credentials can be dropped in later.
- Enable `Email/Password` sign-in in Firebase Authentication.
- Add Firestore and Storage rules so users can access only their own profile data and picture.

### App structure and navigation
- Replace the starter app with an auth-gated root.
- Unauthenticated users see login/register pages.
- Authenticated users see the home page and drawer menu.
- Keep state management simple through a small inherited service scope.
- Add pages for `LoginPage`, `RegisterPage`, `HomePage`, `MyAccountPage`, `EditProfilePage`, and a Firebase setup notice page.

### Feature behavior
- `LoginPage`: email/password form, validation, Firebase login, register link, and inline error feedback.
- `RegisterPage`: create account, validate passwords, and create a Firestore user profile document.
- `HomePage`: basic e-learning landing view plus drawer navigation.
- `MyAccountPage`: show account information and allow password changes after reauthentication.
- `EditProfilePage`: edit profile description, choose a gallery image, upload it to Firebase Storage, and persist the image URL and description in Firestore.

## Public Interfaces and Data Shape
### Firestore
- Collection: `users/{uid}`

Document shape:

```json
{
  "email": "user@example.com",
  "description": "Short profile description",
  "photoUrl": "https://...",
  "createdAt": "server timestamp",
  "updatedAt": "server timestamp"
}
```

### Storage
- Path: `profile_pictures/{uid}.jpg`

### Internal responsibilities
- `AuthService`: sign in, register, sign out, change password, and expose current auth state.
- `ProfileService`: create the initial profile, watch profile data, and save description/image changes.

## Test Plan
- Widget test the unauthenticated flow to confirm the login screen is shown.
- Widget test the authenticated flow to confirm the home screen is shown.
- Widget test the drawer to confirm it contains `My Account`, `Edit Profile`, and `Logout`.
- Run `flutter analyze`.
- Run `flutter test`.
- Manually verify registration, login, logout, password changes, description updates, and image uploads with a real Firebase project.

## Assumptions
- Use the existing top-level `Docs` folder.
- Scope is Android only.
- Authentication uses email/password only.
- `Cloud Firestore` is the database of record.
- `Firebase Storage` holds profile pictures.
- Real Firebase credentials still need to be added before live authentication and database operations can run.
