# Wild Guard - Mobile Application

A cross-platform Flutter mobile application for wildlife protection and officer alert management. This app enables officers to report incidents, receive notifications, view real-time maps, and manage field operations.

## 🎯 Project Overview

Wild Guard is a comprehensive mobile solution designed for wildlife protection officers to:
- Receive and manage real-time alerts and notifications
- View incident locations on interactive maps
- Upload and manage incident data with images
- Track officer locations and operations
- Access protected area information

## 📱 Supported Platforms

- **iOS** - Native iOS implementation
- **Android** - Native Android implementation  
- **macOS** - Desktop support for macOS
- **Windows** - Desktop support for Windows
- **Linux** - Desktop support for Linux
- **Web** - Web platform support

## 📁 Project Structure

```
chanya app/
├── lib/                      # Main Flutter source code
│   ├── main.dart            # App entry point with Supabase initialization
│   ├── supabase_config.dart # Supabase configuration and authentication
│   ├── auth/                # Authentication logic (auth_recovery, etc.)
│   ├── screens/             # UI screens (splash, reset password, main screens)
│   ├── services/            # Business logic (notification service, API calls)
│   ├── models/              # Data models (user, incident, device data)
│   ├── widgets/             # Reusable UI components
│   ├── theme/               # App theming and styling (app_theme.dart)
│   └── utils/               # Utility functions and helpers
│
├── android/                 # Android native code
│   ├── app/build.gradle.kts # Android app configuration
│   └── build.gradle.kts     # Android project configuration
│
├── ios/                     # iOS native code
│   ├── Runner.xcodeproj     # Xcode project
│   └── Runner.xcworkspace   # Xcode workspace
│
├── macos/                   # macOS desktop implementation
├── windows/                 # Windows desktop implementation
├── linux/                   # Linux desktop implementation
├── web/                     # Web implementation
│
├── test/                    # Unit and widget tests
├── supabase/                # Supabase migrations and SQL files
├── pubspec.yaml            # Flutter dependencies and configuration
└── analysis_options.yaml   # Dart static analysis configuration
```

## 🔧 Key Dependencies

- **flutter** - UI framework
- **supabase_flutter** - Backend-as-a-service for authentication & data
- **flutter_map** / **latlong2** - Interactive maps and location services
- **image_picker** - Image capture and selection
- **file_picker** - File selection for uploads
- **fl_chart** - Data visualization
- **flutter_local_notifications** - Local push notifications
- **google_fonts** - Custom typography
- **shared_preferences** - Local storage
- **url_launcher** - External URL opening

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10.4 or higher
- Dart 3.10.4 or higher
- iOS: Xcode 14+ (for iOS development)
- Android: Android Studio with NDK (for Android development)
- Supabase account with configured database

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd "chanya app"
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Supabase**
   - Update `lib/supabase_config.dart` with your Supabase URL and API key

4. **Run the app**
   ```bash
   flutter run
   ```

### Building for Release

**Android:**
```bash
flutter build apk --release
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

**macOS/Windows/Linux:**
```bash
flutter build macos --release
flutter build windows --release
flutter build linux --release
```

## 🏗️ Architecture

- **Frontend**: Flutter UI with state management via built-in providers
- **Backend**: Supabase (PostgreSQL database, authentication, real-time updates)
- **Authentication**: Supabase Auth with PKCE flow
- **Location Services**: Google Maps integration via flutter_map
- **Notifications**: Firebase Cloud Messaging via flutter_local_notifications
- **Storage**: Local SQLite (via shared_preferences) + Supabase cloud storage

## 🔐 Authentication

- PKCE-based OAuth flow for secure authentication
- Session management via Supabase Auth
- Password recovery and reset functionality
- Multi-device session handling

## 📊 Database Schema

Managed through Supabase migrations in `supabase/migrations/` directory. Key tables include:
- `users` - Officer/admin user accounts
- `incidents` - Reported wildlife incidents
- `devices` - IoT sensor devices
- `locations` - GPS tracking data
- `notifications` - Alert history

## 🧪 Testing

```bash
flutter test
```

## 📝 Code Style & Analysis

```bash
flutter analyze
```

Follows Dart best practices and Google Dart style guide.

## 🤝 Contributing

1. Create a feature branch
2. Make your changes
3. Run `flutter analyze` and `flutter test`
4. Submit a pull request

## 📄 License

[Add your license here]

## 👨‍💻 Author

[Your Name/Organization]

## 🆘 Support

For issues, questions, or feature requests, please open an issue on the repository.
