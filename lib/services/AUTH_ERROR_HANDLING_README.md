# Centralized Authentication Error Handling

## Overview

This application implements centralized authentication error handling that automatically detects when a user's session has expired or their authentication token is invalid, then performs a complete logout and redirects them to the login screen.

## How It Works

### 1. Automatic Detection

The system automatically detects authentication errors in **all** API responses through a Dio HTTP interceptor. No changes are needed to individual API calls.

**Detection Triggers:**

- **HTTP 401 Status Code**: Any API response with a 401 status code is treated as an authentication error.

- **JSON Response Error Messages**: The system checks the response body for specific error phrases (case-insensitive):
  - "please authenticate"
  - "jwt expired"
  - "token expired"
  - "jwt malformed"
  - "invalid token"
  - "authentication failed"
  - "unauthorized"
  - "not authenticated"
  - "session expired"
  - "token invalid"

### 2. Response Detection Examples

The following API responses will trigger automatic logout:

**Example 1: HTTP 401**
```json
{
  "success": false,
  "error": "Unauthorized"
}
```
Status: `401`

**Example 2: JWT Expired**
```json
{
  "success": false,
  "error": "Please authenticate",
  "details": "jwt expired"
}
```
Status: `200` or any

**Example 3: Token Expired**
```json
{
  "success": false,
  "message": "Token expired",
  "error": "Authentication failed"
}
```
Status: `200` or any

**Example 4: Invalid Token**
```json
{
  "success": false,
  "error": "Invalid token"
}
```
Status: `200` or any

### 3. Centralized Logout Process

When an auth error is detected, the system:

1. **Prevents Duplicate Runs**: Uses a flag to ensure logout only runs once even if multiple API calls fail simultaneously

2. **Clears All User Data**:
   - SharedPreferences (auth token, user data)
   - All provider states (AuthProvider, BannerProvider, BookingProvider, etc.)
   - In-memory authentication state
   - DioClient auth token

3. **Cancels Active Resources**:
   - Timer-based operations (like BookingStatusProvider's periodic updates)
   - Any active listeners

4. **Navigates to Login**:
   - Uses `Navigator.pushNamedAndRemoveUntil('/login', (route) => false)`
   - Clears entire navigation stack so user cannot go back
   - Shows a user-friendly "Session expired. Please login again." message

## Implementation Details

### Files Modified/Created

1. **`lib/services/auth_error_handler.dart`** (NEW)
   - Main service that handles auth error detection and logout
   - `isAuthError()`: Checks if a response indicates an auth error
   - `handleAuthError()`: Performs the centralized logout

2. **`lib/utils/dio_client.dart`** (MODIFIED)
   - Added auth error detection in both `onResponse` and `onError` interceptors
   - Calls `AuthErrorHandler` when auth errors are detected

3. **`lib/providers/*.dart`** (MODIFIED)
   - Added `resetState()` method to all providers:
     - `AuthProvider`
     - `BannerProvider`
     - `BookingProvider`
     - `BookingStatusProvider`
     - `FarmProvider`
     - `NotificationProvider`
     - `AnalyticsProvider`

4. **`lib/main.dart`** (MODIFIED)
   - Initialize `AuthErrorHandler` with app context in MaterialApp builder

## Usage

**No changes needed to existing API calls!**

The system works automatically. All API calls made through `DioClient.instance` are automatically monitored for authentication errors.

### Example API Call (No Changes Required)

```dart
// This code remains unchanged
final response = await DioClient.instance.get(
  ApiConfig.FARMS_ENDPOINT,
);

// If the response indicates an auth error, the user is automatically logged out
```

## Testing Auth Error Detection

To test the auth error handling:

1. **Manually Trigger**: Use an expired/invalid token
2. **Backend Simulation**: Have the backend return a 401 or JWT expired message
3. **Observe Behavior**:
   - Console logs show "🚨 Authentication error detected..."
   - User is redirected to login screen
   - All navigation history is cleared
   - All providers are reset

## Console Logs

When an auth error is detected, you'll see logs like:

```
🚨 Auth error detected: HTTP 401 Unauthorized
🔐 Starting centralized logout process...
✅ AuthProvider cleared
✅ BannerProvider reset
✅ BookingProvider reset
✅ BookingStatusProvider reset
✅ FarmProvider reset
✅ NotificationProvider reset
✅ AnalyticsProvider reset
✅ Navigated to login screen
✅ Centralized logout completed successfully
```

## Benefits

1. **Consistency**: All auth errors are handled the same way
2. **No Code Duplication**: Logout logic is in one place
3. **Automatic**: No need to check auth errors in every API call
4. **Complete Cleanup**: Ensures all user data is cleared
5. **Better UX**: User gets a clear message about session expiry
6. **Security**: Prevents stale data from being displayed after logout

## Maintenance

When adding new providers:

1. Add a `resetState()` method to clear the provider's data
2. Add the provider to `AuthErrorHandler.handleAuthError()` in the logout sequence

## Error Handling Edge Cases

- **Multiple Simultaneous API Failures**: The logout process runs only once
- **Context Not Available**: Logs error and skips navigation
- **Provider Error**: Logs warning but continues logout process
- **Network Offline**: Only handles auth errors when responses are received

