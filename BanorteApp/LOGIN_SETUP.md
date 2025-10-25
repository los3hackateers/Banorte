# Banorte App - Login Integration

## Overview
The app now starts with a login screen and navigates to the main app after successful authentication.

## Testing the Login

### Simple Test Login
Since there's no backend yet, the app accepts **any non-empty email and password combination** for testing purposes.

**Test credentials:**
- Email: `test@example.com` (or any email format)
- Password: `password123` (or any non-empty password)

### Features Implemented

1. **SessionManager**: Handles authentication state and user persistence
2. **LoginView**: Beautiful login screen with gradient background
3. **RegisterView**: User registration screen (for future use)
4. **Navigation**: Automatic navigation between login and main app
5. **Persistence**: Login state persists across app restarts
6. **Logout**: Logout button in the main app toolbar

### How It Works

1. **App Launch**: Shows LoginView first
2. **Login**: Enter any email/password → automatically navigates to main app
3. **Persistence**: Login state is saved and restored on app restart
4. **Logout**: Tap "Logout" button to return to login screen

### File Structure

- `SessionManager.swift`: Authentication state management
- `LoginView.swift`: Login screen (modified)
- `RegisterView.swift`: Registration screen
- `ColorExtension.swift`: Hex color support
- `BanorteAppApp.swift`: Main app entry point (modified)
- `ContentView.swift`: Main app with tabs (modified)

### Future Backend Integration

When you're ready to integrate with a backend, simply modify the `login()` method in `SessionManager.swift` to make API calls instead of the current test implementation.

```swift
// Replace this test code:
if !email.isEmpty && !password.isEmpty {
    let user = User(email: email, name: email.components(separatedBy: "@").first ?? "User")
    self.currentUser = user
    self.isLoggedIn = true
}

// With actual API call:
// let result = await AuthService.shared.login(email: email, password: password)
// if result.success {
//     self.currentUser = result.user
//     self.isLoggedIn = true
// }
```
