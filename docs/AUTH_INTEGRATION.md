# Authentication Integration Documentation

This document describes the implementation of authentication features, including login, logout, and change password, using the `Provider` state management and the Django backend.

## Architecture

The authentication system is built on three layers:
1.  **API Integration Layer**: Low-level HTTP requests to the backend.
2.  **Service Layer (`UserService`)**: A singleton that manages local storage (JWT tokens, user data) and provides global access to user state.
3.  **Provider Layer (`AuthProvider`)**: A `ChangeNotifier` that coordinates API calls and notifies the UI of state changes.

## Features

### 1. Login
- **Endpoint**: `POST /api/users/login/`
- **Implementation**: `AuthProvider.login(username, password)`
- **Workflow**:
    1.  Calls `auth_api.login`.
    2.  If successful, saves access and refresh tokens via `UserService.setAuthResponse`.
    3.  Fetches initial application data (jobs, customers).
    4.  Notifies listeners to update the UI (e.g., redirect to home).

### 2. Logout (Clears Local + Server Tokens)
- **Endpoint**: `POST /api/users/logout/`
- **Implementation**: `AuthProvider.logout()`
- **Workflow**:
    1.  Calculates the current refresh token from `UserService`.
    2.  Calls `logoutApi()` which sends the refresh token to the server's blacklist endpoint.
    3.  Calls `UserService.logout()` to clear all local storage, tokens, and cached data.
    4.  Notifies listeners to redirect the user to the login page.

### 3. Change Password
- **Endpoint**: `POST /api/users/change-password/`
- **Implementation**: `AuthProvider.changePassword(...)`
- **Workflow**:
    1.  Requires `old_password`, `new_password`, and `new_password_confirm`.
    2.  Sends an authenticated request (Bearer/Token) to the server.
    3.  Returns a `PasswordChangeResponse` with success or error details.

## State Management usage

To use authentication in your widgets:

```dart
// Access AuthProvider
final authProvider = Provider.of<AuthProvider>(context);

// Logout
await authProvider.logout();

// Login
bool success = await authProvider.login(username, password);
```

## Setup in Main

The `AuthProvider` is registered at the root of the application in `main.dart`:

```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (context) => LanguageProvider()),
    ChangeNotifierProvider(create: (context) => AuthProvider()),
  ],
  child: ...
)
```

## API Compatibility

The integration is compatible with the Django backend at `https://django-backend-wocs.onrender.com/`. 
- **Logout URL**: `/api/users/logout/`
- **Change Password URL**: `/api/users/change-password/`
- **Authentication Header**: `Bearer <token>` (or `Token <token>` depending on backend configuration, handled automatically by `UserService`).
