# Google Sign-In Integration Guide

## Overview
The Google Sign-In integration connects to the backend API at `POST /google-login` after obtaining the Google ID token.

## Flow
1. User clicks Google Sign-In button
2. iOS app authenticates with Google and gets ID token
3. App sends ID token + Client ID to backend at `/google-login`
4. Backend validates token and returns user data + JWT access token
5. App saves access token to Keychain and marks user as authenticated

## Backend API

**Endpoint:** `POST http://localhost:8080/google-login`

**Request Body:**
```json
{
  "credential": "eyJhbGciOiJSUzI1NiIsImtpZCI6...",
  "clientId": "609851888135-lfnb0msjcvnnb661n9lbd9d0l27oln8a.apps.googleusercontent.com"
}
```

**Response:**
```json
{
  "accessToken": "eyJhbGciOiJSUzI1NiIsInR5cCI6...",
  "email": "user@example.com",
  "name": "John Doe",
  "username": "johndoe",
  "roles": "USER"
}
```

## Implementation Files

### 1. GoogleLoginResponse.swift
Model for the API response:
```swift
struct GoogleLoginResponse: Codable {
    let accessToken: String
    let email: String
    let name: String
    let username: String
    let roles: String
}
```

### 2. GoogleSignInService.swift
Service that handles Google authentication and backend API call:
- Gets Google ID token using GoogleSignIn SDK
- Sends token to backend `/google-login` endpoint
- Returns `GoogleLoginResponse` with user data and JWT

Key method:
```swift
func signIn(presenting viewController: UIViewController) async throws -> GoogleLoginResponse
```

### 3. GoogleSignInButton.swift
SwiftUI button component:
```swift
GoogleSignInButton { response in
    // Handle successful login
    authVM.loginWithGoogle(response: response)
} onError: { error in
    // Handle error
    print(error.localizedDescription)
}
```

### 4. AuthViewModel.swift
Added method to handle Google login:
```swift
@MainActor
func loginWithGoogle(response: GoogleLoginResponse) {
    // Saves access token to Keychain
    // Marks user as authenticated
}
```

## Usage Example

In your login view:
```swift
struct LoginView: View {
    @StateObject private var authVM = AuthViewModel()

    var body: some View {
        VStack {
            // ... other login fields

            GoogleSignInButton { response in
                authVM.loginWithGoogle(response: response)
            } onError: { error in
                // Show error to user
                print("Error: \(error.localizedDescription)")
            }
        }
        .onChange(of: authVM.isAuthenticated) { isAuth in
            if isAuth {
                // Navigate to main app
            }
        }
    }
}
```

## Configuration

- **Client ID:** `609851888135-lfnb0msjcvnnb661n9lbd9d0l27oln8a.apps.googleusercontent.com`
- **URL Scheme:** Configured in `Info.plist`
- **API Base URL:** Read from `API_BASE_URL` in `Info.plist` (defaults to `http://localhost:8080`)

## Error Handling

The service handles these error cases:
- `invalidURL` - URL configuration error
- `serverError(Int, Data?)` - Backend API error with status code
- `decodingError(Error)` - JSON parsing error
- `noIDToken` - Failed to get Google ID token
- `unknown(Error)` - Other errors

## Testing

1. Ensure backend is running at `http://localhost:8080`
2. Run iOS app on simulator or device
3. Click "Registrate con Google"
4. Sign in with Google account
5. App should receive JWT and authenticate user

## Notes

- The backend creates a new user if the email doesn't exist
- Access token is stored in Keychain for persistent authentication
- On logout, both Keychain and Google session are cleared
