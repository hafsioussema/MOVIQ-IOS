# Google OAuth Implementation for iOS - MOVIQ App

## Overview
This document describes the Google OAuth implementation for the MOVIQ iOS app using `ASWebAuthenticationSession`.

## Implementation Details

### 1. Files Created/Modified

#### New Files:
- **`Services/GoogleAuthService.swift`**: Main service handling Google OAuth flow

#### Modified Files:
- **`Info.plist`**: Added URL scheme configuration for deep linking
- **`ViewModels/LoginViewModel.swift`**: Added `signInWithGoogle()` method
- **`Views/LoginView.swift`**: Wired up Google sign-in button

### 2. OAuth Flow

```
User taps "Sign in with Google"
    ↓
LoginViewModel.signInWithGoogle() called
    ↓
GoogleAuthService.initiateGoogleLogin() opens ASWebAuthenticationSession
    ↓
System browser opens with: 
    GET /auth/google?redirect_uri=moviq://auth/google/callback
    ↓
Backend redirects to Google OAuth
    ↓
User authenticates with Google
    ↓
Google redirects back to backend:
    GET /auth/google/callback?code=GOOGLE_AUTH_CODE
    ↓
Backend processes Google auth and redirects to app:
    HTTP 302 Redirect to: moviq://auth/google/callback?code=YOUR_AUTH_CODE
    ↓
iOS app receives deep link via ASWebAuthenticationSession
    ↓
GoogleAuthService.extractAuthCode() extracts code from URL
    ↓
GoogleAuthService.exchangeCodeForTokens() calls:
    POST /auth/google/exchange-code?code=YOUR_AUTH_CODE
    ↓
Backend returns LoginResponse with tokens:
{
  "message": "Google login successful",
  "userId": "xxx",
  "email": "user@gmail.com",
  "username": "username",
  "hasCompletedSetup": false,
  "accessToken": "eyJ...",
  "refreshToken": "uuid..."
}
    ↓
AuthService.shared.saveToken() saves access token
    ↓
AuthService.shared.getUserProfile() fetches user profile
    ↓
LoginViewModel notifies AppViewModel via onLoginSuccess callback
    ↓
AppViewModel updates authentication state and navigates user:
    - If hasCompletedSetup = true → Navigate to Home
    - If hasCompletedSetup = false → Navigate to Onboarding
```

### 3. Deep Link Configuration

**Info.plist** has been configured with:
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLName</key>
        <string>tn.esprit.MOVIQ</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>moviq</string>
        </array>
    </dict>
</array>
```

This allows the app to handle URLs with the `moviq://` scheme.

### 4. Key Components

#### GoogleAuthService
```swift
class GoogleAuthService: NSObject, ObservableObject {
    static let shared = GoogleAuthService()
    
    // Initiates OAuth flow with ASWebAuthenticationSession
    func initiateGoogleLogin() async throws -> String
    
    // Exchanges authorization code for access/refresh tokens
    func exchangeCodeForTokens(code: String) async throws -> LoginResponse
    
    // Extracts code from callback URL
    private func extractAuthCode(from url: URL) -> String?
}
```

**Key Features:**
- Uses `ASWebAuthenticationSession` for secure OAuth (Apple's recommended approach)
- Implements `ASWebAuthenticationPresentationContextProviding` for proper UI presentation
- Uses `prefersEphemeralWebBrowserSession = true` for privacy (doesn't share cookies)
- Automatic session dismissal after callback
- Proper error handling for user cancellation and failures

#### LoginViewModel
```swift
@Published var isGoogleAuthenticating = false

func signInWithGoogle() async {
    // 1. Get authorization code via OAuth
    let authCode = try await GoogleAuthService.shared.initiateGoogleLogin()
    
    // 2. Exchange code for tokens
    let response = try await GoogleAuthService.shared.exchangeCodeForTokens(code: authCode)
    
    // 3. Save token
    AuthService.shared.saveToken(response.accessToken)
    
    // 4. Fetch user profile
    let profile = try await AuthService.shared.getUserProfile()
    
    // 5. Notify parent (AppViewModel)
    onLoginSuccess?(profile)
}
```

### 5. Backend Requirements

The backend must implement three endpoints:

#### GET `/auth/google`
- **Query Parameter**: `redirect_uri=moviq://auth/google/callback`
- **Response**: HTTP 302 redirect to Google OAuth URL
- **Purpose**: Initiate Google OAuth flow

#### GET `/auth/google/callback` (Google's callback)
- **Query Parameter**: `code` (from Google)
- **Actions**:
  1. Exchange Google code for Google access token
  2. Get user info from Google
  3. Create/update user in database
  4. Generate app authorization code
- **Response**: HTTP 302 redirect to `moviq://auth/google/callback?code=YOUR_AUTH_CODE`

#### POST `/auth/google/exchange-code`
- **Query Parameter**: `code` (app's authorization code)
- **Response Body** (JSON):
```json
{
  "message": "Google login successful",
  "userId": "6913bccf90ac6156cb7edfed",
  "email": "user@gmail.com",
  "username": "username",
  "hasCompletedSetup": false,
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "90cdd8be-88f5-4761-ad5a-5b5f6c2c53b3"
}
```

### 6. Error Handling

The implementation handles several error cases:

| Error | Handling |
|-------|----------|
| User cancellation | Silent (no error message shown) |
| Invalid URL | Shows "Invalid authentication URL" |
| Network error | Shows "Google sign-in failed" |
| Token exchange failure | Shows "Google sign-in failed" |
| Profile fetch failure | Shows specific error message |

### 7. Security Features

✅ **ASWebAuthenticationSession**: Apple's secure authentication API  
✅ **Ephemeral session**: No cookies/data shared between sessions  
✅ **Deep link validation**: Verifies callback URL format  
✅ **Token storage**: Uses `UserDefaults` (upgrade to Keychain recommended)  
✅ **HTTPS enforcement**: Backend must use HTTPS in production  

### 8. Testing

#### Local Testing:
1. Start backend server: `npm run start:dev`
2. Ensure backend is accessible from iOS simulator
3. Update `APIService.baseURL` if needed (e.g., `http://192.168.1.x:3000`)
4. Tap "Sign in with Google" in LoginView
5. Complete Google authentication
6. Verify redirection and token storage

#### Production Testing:
1. Backend must have valid HTTPS certificate
2. Google OAuth must be configured with production credentials
3. Redirect URI must match: `moviq://auth/google/callback`
4. Test on physical device (recommended for OAuth flows)

### 9. User Experience

**Loading States:**
- Button shows loading indicator during authentication
- Button is disabled while `isGoogleAuthenticating = true`
- Button opacity reduced to 0.6 when disabled

**Error States:**
- Errors shown via `errorMessage` in LoginViewModel
- User cancellation doesn't show error (expected behavior)
- Network/auth errors show user-friendly messages

**Navigation:**
- Successful auth → Check `hasCompletedSetup`
- If `true` → Navigate to Home screen
- If `false` → Navigate to Onboarding screens

### 10. Comparison with Android Implementation

| Feature | iOS | Android |
|---------|-----|---------|
| **Auth Component** | ASWebAuthenticationSession | Chrome Custom Tabs |
| **Deep Link** | moviq://auth/google/callback | moviq://auth/google/callback |
| **URL Scheme Config** | Info.plist | AndroidManifest.xml |
| **Auth Service** | GoogleAuthService.swift | GoogleAuthHelper.kt |
| **Token Exchange** | POST /auth/google/exchange-code | POST /auth/google/exchange-code |
| **Error Handling** | Swift async/await + throws | Kotlin coroutines + try/catch |

Both implementations follow the same OAuth flow and backend contract.

### 11. Future Improvements

- [ ] Move token storage from `UserDefaults` to iOS Keychain
- [ ] Add refresh token handling
- [ ] Implement token auto-refresh
- [ ] Add biometric authentication after OAuth
- [ ] Add analytics tracking for OAuth success/failure
- [ ] Implement sign out from Google on logout

### 12. Troubleshooting

**Issue**: "Failed to start authentication session"  
**Solution**: Ensure Info.plist has correct URL scheme configuration

**Issue**: "Invalid callback URL"  
**Solution**: Backend must redirect to `moviq://auth/google/callback?code=XXX`

**Issue**: Browser doesn't close after auth  
**Solution**: Backend must redirect correctly; check backend logs

**Issue**: Token exchange fails  
**Solution**: Check backend endpoint `/auth/google/exchange-code` is implemented

**Issue**: User sees JSON in browser  
**Solution**: Backend must redirect (HTTP 302), not return JSON

## Summary

The iOS Google OAuth implementation uses Apple's recommended `ASWebAuthenticationSession` API for secure authentication. The flow matches the Android implementation, ensuring consistent behavior across platforms. The backend must properly redirect to the app's deep link for the flow to complete successfully.

For backend implementation details, see: `../MOVIQ-api/GOOGLE_OAUTH_BACKEND_REQUIREMENTS.md`
