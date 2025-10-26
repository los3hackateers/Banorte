# Gemini Insights Implementation

## Overview
This implementation provides a complete integration with the Banorte API's Gemini insights endpoint to display personalized consumption insights, recommendations, and rewards to users.

## Files Created

### 1. `GeminiResponseModel.swift`
- Defines the `GeminiInsightsResponse` struct that matches the API response structure
- Contains: `insights`, `recommendations`, and `reward` fields
- Implements `Codable` protocol for easy JSON parsing

### 2. `GeminiAPIService.swift`
- Network service for making API calls to the Gemini insights endpoint
- Base URL: `https://api-banorte-production.up.railway.app`
- Handles POST requests to `/gemini_insights`
- Includes error handling via `APIError` enum
- Methods: `fetchGeminiInsights(userId:)`

### 3. `GeminiViewModel.swift`
- View model that manages state for the GeminiView
- Uses `@MainActor` for thread safety
- Published properties: `response`, `isLoading`, `errorMessage`
- Main method: `loadInsights()` - fetches data from API
- Currently uses placeholder `userId = 1` (TODO: connect to actual user session)

### 4. `GeminiView.swift` (Updated)
- Main view that displays insights, recommendations, and rewards
- Includes loading, error, and empty states
- Pull-to-refresh functionality
- Refresh button in navigation bar
- Custom sections:
  - `RecommendationsSection`: Shows numbered recommendations
  - `InsightsSection`: Shows insights with lightbulb icons
  - `RewardSection`: Highlights rewards with special styling
  - `EmptyStateView`: Shows when no data is available
  - `ErrorView`: Displays errors with retry functionality

## API Integration

The endpoint expects:
- **Method**: POST
- **URL**: `{baseURL}/gemini_insights`
- **Body**: `{ "user_id": <integer> }`
- **Response**: JSON with structure:
  ```json
  {
    "insights": ["insight1", "insight2"],
    "recommendations": ["rec1", "rec2"],
    "reward": "reward description or null"
  }
  ```

## Features

1. **Automatic loading** on view appear
2. **Pull-to-refresh** capability
3. **Manual refresh** via button
4. **Error handling** with retry option
5. **Empty state** handling
6. **Loading state** with spinner
7. **Brand-consistent** styling using Banorte brand colors and typography

## TODO

1. Replace placeholder `userId = 1` in `GeminiViewModel.swift` with actual user ID from `SessionManager`
2. Consider adding user ID to `User` struct in `SessionManager.swift`
3. Implement persistent storage of insights to reduce API calls
4. Add analytics/tracking for insights views

## Usage

The GeminiView is automatically displayed in the TabView in `ContentView.swift` as the third tab with icon "star".

To use it:
1. Navigate to the Gemini tab
2. View automatically loads insights
3. Pull down to refresh
4. Tap refresh button to reload

## Error Handling

- Network errors are caught and displayed
- User can retry failed requests
- Empty states handled gracefully
- Loading states prevent multiple simultaneous requests

