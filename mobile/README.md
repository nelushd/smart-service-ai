# Smart Service Platform - Mobile App (Flutter)

## Project Structure

```
mobile/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── screens/
│   │   ├── home_screen.dart      # Main navigation screen
│   │   ├── dashboard_screen.dart # Dashboard with stats
│   │   ├── request_list_screen.dart # View all requests
│   │   └── create_request_screen.dart # Create new request
│   ├── services/
│   │   └── api_service.dart      # API integration with backend
│   ├── models/
│   │   └── service_request.dart  # Data models
│   ├── providers/
│   │   ├── request_provider.dart # State management for requests
│   │   └── dashboard_provider.dart # State management for dashboard
│   └── widgets/
│       ├── request_card.dart     # Request list item widget
│       ├── stat_card.dart        # Dashboard stat card
│       └── alert_item.dart       # Alert notification widget
├── android/                      # Android native code
├── ios/                          # iOS native code
├── pubspec.yaml                  # Dependencies and project config
└── README.md                      # This file
```

## Setup Instructions

### Prerequisites

- Flutter SDK (3.0+)
- Dart SDK (included with Flutter)
- Android Studio or Xcode
- A device or emulator

### 1. Install Flutter

Download from: https://flutter.dev/docs/get-started/install

### 2. Clone and Setup Project

```bash
cd mobile
flutter pub get
```

### 3. Generate JSON Serialization Code

```bash
flutter pub run build_runner build
```

### 4. Update Backend URL (Important!)

Edit `lib/services/api_service.dart` and change the `baseUrl`:

**For Testing Locally:**

```dart
// If running on Android emulator, use:
static const String baseUrl = 'http://10.0.2.2:8000';

// If running on iOS simulator or physical device on same network:
// Find your computer's IP (ipconfig on Windows)
static const String baseUrl = 'http://YOUR_IP:8000';
```

**For Deployment:**

```dart
static const String baseUrl = 'https://your-production-api.com';
```

### 5. Run the App

**On Android Emulator:**

```bash
flutter run
```

**On Physical Device:**

```bash
flutter run -v
```

**In Release Mode:**

```bash
flutter run --release
```

## Features

### Dashboard Screen

- Total requests count
- Requests by status (NEW, ASSIGNED, IN_PROGRESS, COMPLETED)
- Requests by priority distribution
- Recent alerts/notifications
- Real-time SLA breach tracking

### Request Management

- **Create Request** with:
  - Title
  - Description
  - Category (Auto-detect with AI)
  - Priority (Auto-predict with AI)
  - Location
  - Optional AI analysis

- **View Requests** with:
  - Filter by Status
  - Filter by Category
  - Filter by Priority
  - Assign to team members
  - Update status

### AI & GenAI Features

- **AI Prediction**: Automatically predict category and priority
- **AI Analysis**: Detailed request analysis with:
  - Confidence score
  - AI-generated summary
  - Suggested resolution steps
  - Recommended actions
- **Chat Interface**: Convert natural language to structured requests
  - Example: "Server is down and exams are happening"
  - AI extracts: Category (SOFTWARE), Priority (CRITICAL), etc.

### Real-time Updates

- Pull-to-refresh on all screens
- Automatic status updates
- Alert notifications
- SLA breach warnings

## Dependencies

### Core

- **flutter**: Flutter SDK
- **provider**: State management

### API & HTTP

- **dio**: HTTP client for API calls
- **http**: Alternative HTTP library

### UI/UX

- **google_fonts**: Google Fonts support
- **intl**: Internationalization (date/time formatting)

### Storage

- **shared_preferences**: Local data persistence

### JSON Serialization

- **json_annotation**: JSON annotations
- **json_serializable**: Code generation for JSON serialization

## API Integration

### Base URL Configuration

The app communicates with the backend FastAPI at `http://localhost:8000` (update as needed).

### API Endpoints Used

- `POST /requests` - Create new request
- `GET /requests` - List requests (with filters)
- `PUT /requests/{id}/status` - Update request status
- `PUT /requests/{id}/assign` - Assign request
- `GET /dashboard` - Get dashboard data
- `POST /ai/analyze` - Analyze request with AI
- `POST /ai/chat` - Convert chat to request

## State Management

### Provider Pattern

Using `ChangeNotifier` with Provider for reactive state management:

1. **RequestProvider** - Handles all request operations
   - Fetch requests
   - Create requests
   - Update status
   - Assign requests
   - AI analysis

2. **DashboardProvider** - Handles dashboard data
   - Fetch dashboard stats
   - Monitor alerts
   - Track SLA breaches

## Screens Overview

### 1. Home Screen

- Bottom navigation with 3 tabs
- Automatic data loading on startup
- Content switch between screens

### 2. Dashboard Screen

- Stats cards (Total, NEW, IN_PROGRESS, SLA Breaches)
- Priority distribution chart
- Recent alerts list
- Refresh indicator

### 3. Request List Screen

- Filterable request list
- Status filter
- Category filter
- Priority filter
- Request action buttons (Assign, Update Status)
- Pull-to-refresh

### 4. Create Request Screen

- Form for manual request creation
- AI analysis button
- AI suggestions display
- Chat-to-request converter
- Validation and error handling

## Building for Production

### Android Build

```bash
flutter build apk --release
# Or for App Bundle:
flutter build appbundle --release
```

Output: `build/app/outputs/apk/release/app-release.apk`

### iOS Build

```bash
flutter build ios --release
```

## Troubleshooting

### App can't connect to backend

1. Check if backend is running: `http://127.0.0.1:8000`
2. Update `baseUrl` in `api_service.dart`
3. For Android emulator: Use `10.0.2.2` instead of `127.0.0.1`
4. For physical device: Use your computer's local IP

### JSON Serialization errors

```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Dependencies issues

```bash
flutter clean
flutter pub get
flutter pub upgrade
```

### Run with verbose output

```bash
flutter run -v
```

## Development Tips

### Hot Reload

Save changes to see updates instantly:

```bash
# Press 'r' in terminal while app is running
# Or press Ctrl+\ (Cmd+\ on Mac)
```

### Debug Mode

- Set breakpoints in VS Code or Android Studio
- Run: `flutter run` and start debugging

### Performance Profiling

```bash
flutter run --profile
# Then use DevTools: flutter pub global run devtools
```

## Architecture

### Data Flow

1. **UI Layer** (Screens & Widgets)
   ↓
2. **Provider Layer** (State Management)
   ↓
3. **Service Layer** (API Communication)
   ↓
4. **Backend API** (FastAPI)

### Error Handling

- Network errors are caught and displayed to users
- Dio intercepts errors and provides meaningful messages
- SharedPreferences for offline fallback (can be implemented)

## Future Enhancements

1. **Offline Mode** - Cache requests locally
2. **Real-time Updates** - WebSocket for live notifications
3. **Push Notifications** - Firebase Cloud Messaging
4. **Map Integration** - Show request locations
5. **Dark Mode** - Theme switcher
6. **Biometric Auth** - Fingerprint/Face ID login
7. **File Attachments** - Upload screenshots
8. **RAG Integration** - Knowledge base search

## Testing

### Unit Tests

```bash
flutter test
```

### Widget Tests

```bash
flutter test test/widgets/
```

### Integration Tests

```bash
flutter drive --target=test_driver/app.dart
```

## Contributing

1. Create a new branch
2. Make changes
3. Test thoroughly
4. Submit pull request

## License

Same as main project
