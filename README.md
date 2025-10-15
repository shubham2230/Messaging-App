# Vartalap - Real-time Messaging App

A modern, real-time messaging application built with Flutter and Firebase. Vartalap provides seamless communication with features like user authentication, real-time messaging, user search, and contact management.

## 🚀 Features

- **User Authentication**: Secure login and registration with Firebase Auth
- **Real-time Messaging**: Instant message delivery using Cloud Firestore
- **User Search**: Find and connect with other users by name or email
- **Contact Management**: Save frequently contacted users for quick access
- **Modern UI**: Clean, intuitive interface with Material Design 3
- **Dark/Light Theme**: Adaptive theme support for better user experience
- **Cross-platform**: Runs on Android, iOS, Web, Windows, macOS, and Linux

## 📱 Screenshots

The app includes the following main screens:
- **Welcome Screen**: Animated app introduction with login/register options
- **Login/Registration**: Secure authentication with Firebase
- **Chat Screen**: User search and contact management
- **Messaging Screen**: Real-time chat interface with message bubbles
- **Profile Screen**: User profile management

## 🛠️ Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase
  - Authentication (Firebase Auth)
  - Database (Cloud Firestore)
  - Messaging (Firebase Messaging)
- **State Management**: Flutter StatefulWidget
- **UI Components**: Material Design 3

## 📦 Dependencies

Key packages used in this project:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  animated_text_kit: ^4.2.3
  rounded_loading_button_plus: ^3.0.1
  firebase_auth: ^6.1.0
  firebase_core: ^4.1.1
  cloud_firestore: ^6.0.2
  firebase_messaging: ^16.0.2
  modal_progress_hud_nsn: ^0.5.1
  shared_preferences: ^2.5.3
  flutter_slider_drawer: ^3.0.2
  sidebarx: ^0.17.2
  adaptive_theme: ^3.7.2
  chat_bubbles: ^1.7.0
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.9.0 or higher)
- Dart SDK
- Firebase project setup
- Android Studio / VS Code
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/shubham2230/Messaging-App.git
   cd Messaging-App
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Enable Authentication and Firestore Database
   - Download `google-services.json` for Android and place it in `android/app/`
   - Download `GoogleService-Info.plist` for iOS and place it in `ios/Runner/`
   - Update Firebase configuration in `lib/shared/const.dart`

4. **Run the app**
   ```bash
   flutter run
   ```

## 📁 Project Structure

```
lib/
├── component/           # Reusable UI components
│   ├── rounded_button.dart
│   └── search_bar.dart
├── constant.dart        # App constants and styling
├── helper/             # Helper functions
│   └── helper_function.dart
├── screens/            # App screens
│   ├── chat_screen.dart
│   ├── circleAvater_screen.dart
│   ├── login_screen.dart
│   ├── messaging_screen.dart
│   ├── registration_screen.dart
│   └── welcome_screen.dart
├── service/           # Business logic services
│   ├── auth_service.dart
│   └── database_service.dart
├── shared/           # Shared constants
│   └── const.dart
├── widgets/          # Custom widgets
│   └── widget.dart
└── main.dart         # App entry point
```

## 🔧 Configuration

### Firebase Configuration

Update the Firebase configuration in `lib/shared/const.dart`:

```dart
class Const {
  static String apiKey = "YOUR_API_KEY";
  static String appId = "YOUR_APP_ID";
  static String messagingSenderId = "YOUR_SENDER_ID";
  static String projectId = "YOUR_PROJECT_ID";
}
```

### Android Configuration

Ensure your `android/app/build.gradle` has the correct package name and Firebase configuration.

### iOS Configuration

Make sure your `ios/Runner/Info.plist` includes the necessary permissions and Firebase configuration.

## 🎨 Customization

### Themes
The app uses adaptive themes. You can customize colors and styles in the `main.dart` file:

```dart
AdaptiveTheme(
  light: ThemeData.light(useMaterial3: true),
  dark: ThemeData.dark(useMaterial3: true),
  initial: AdaptiveThemeMode.light,
  builder: (theme, darkTheme) => MaterialApp(...)
)
```

### UI Components
Customize UI components in the `component/` directory:
- `rounded_button.dart`: Custom button styling
- `search_bar.dart`: Search functionality

## 📱 Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Shubham**
- GitHub: [@shubham2230](https://github.com/shubham2230)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase team for backend services
- The open-source community for various packages used

## 📞 Support

If you have any questions or need help, please:
- Open an issue on GitHub
- Contact the author

---

**Happy Coding! 🚀**