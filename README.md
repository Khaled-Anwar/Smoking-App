# QuitSmart AI - Smoking Cessation Flutter App

An AI-powered smoking cessation Flutter application designed to help users quit smoking through personalized support, craving tracking, and intelligent behavioral analysis.

## 🌟 Features

### Core Features
- **Material Design 3 UI** - Modern, accessible interface
- **Riverpod State Management** - Reactive state management
- **Local Storage with Hive** - Offline-first data persistence
- **Firebase Integration** - Cloud sync and authentication
- **Cross-platform** - Android & iOS support with emulator compatibility

### AI-Powered Features
- **Behavioral Analysis Engine** - Tracks smoking patterns and triggers
- **Cravings Prediction** - ML model for predicting high-risk moments
- **Conversational AI Support** - 24/7 AI counselor with OpenAI integration
- **Personalized Interventions** - Tailored coping strategies

### User Features
- **Progress Tracking** - Real-time smoke-free time, money saved, health benefits
- **Craving Logger** - Detailed craving tracking with intensity, triggers, and context
- **Achievement System** - Milestone-based gamification
- **Health Timeline** - Visual representation of health improvements
- **Trigger Analysis** - Pattern recognition for smoking triggers
- **Coping Strategies** - Personalized recommendations

## 🏗️ Architecture

### Project Structure
```
lib/
├── core/
│   ├── constants/          # App constants and configuration
│   ├── services/           # Core services (AI, Hive, Notifications)
│   └── theme/              # Material Design 3 theming
├── models/                 # Data models with Hive annotations
├── providers/              # Riverpod state management
├── screens/                # UI screens organized by feature
├── widgets/                # Reusable UI components
└── main.dart              # App entry point
```

### Key Technologies
- **Flutter 3.10+** - Cross-platform framework
- **Riverpod 2.4+** - State management
- **Hive 2.2+** - Local database
- **Firebase** - Backend services
- **OpenAI API** - AI conversational support
- **Material Design 3** - Design system
- **FL Chart** - Data visualization

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10.0 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / VS Code
- Android/iOS emulator or physical device

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd smoking-cessation-app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Configure Firebase** (Optional for emulator testing)
   - Add `google-services.json` for Android
   - Add `GoogleService-Info.plist` for iOS

5. **Run the app**
   ```bash
   flutter run
   ```

## 🧪 Testing

### Running Tests
```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# Widget tests
flutter test test/widget_test/
```

### Emulator Testing
The app is optimized for emulator development:
- Mock data for offline testing
- Fallback AI responses when API is unavailable
- Local notifications testing
- Hot reload support

## 📱 App Flow

### First Launch
1. **Splash Screen** - App initialization
2. **Onboarding** - User setup and personalization
3. **Main App** - Dashboard with navigation

### Main Navigation
- **Dashboard** - Progress overview and quick actions
- **Tracking** - Craving logging and history
- **AI Chat** - Conversational support
- **Profile** - User settings and achievements

### Key User Journeys
1. **Logging a Craving**
   - Intensity selection (1-10)
   - Trigger identification
   - Context capture (location, mood, stress)
   - Optional notes

2. **AI Support**
   - Quick action buttons for common needs
   - Contextual responses based on user data
   - Craving-specific coping strategies

3. **Progress Tracking**
   - Real-time smoke-free time
   - Money saved calculations
   - Health benefit timeline
   - Achievement unlocks

## 🔧 Configuration

### API Keys
Update `lib/core/constants/app_constants.dart`:
```dart
static const String openAiApiKey = 'your-openai-api-key';
```

### Firebase Setup
1. Create Firebase project
2. Enable Authentication and Firestore
3. Add configuration files to respective platforms

### Notifications
The app uses local notifications for:
- Daily motivation messages
- Craving reminders
- Milestone celebrations
- Check-in prompts

## 🎨 Customization

### Theming
Modify `lib/core/theme/app_theme.dart` for:
- Color schemes
- Typography
- Component themes
- Dark/light mode support

### AI Responses
Customize AI behavior in `lib/core/services/ai_service.dart`:
- System prompts
- Fallback responses
- Context-aware messaging

## 📊 Data Models

### User Model
- Personal information
- Quit date and smoking habits
- Motivations and triggers
- Progress calculations

### Craving Model
- Intensity and triggers
- Emotional and social context
- Coping strategies used
- Outcome tracking

### Achievement Model
- Milestone definitions
- Progress tracking
- Gamification elements

## 🔒 Privacy & Security

- **Local-first** - Data stored locally with Hive
- **Optional cloud sync** - Firebase integration for backup
- **No sensitive data** - Personal information stays on device
- **Secure API calls** - Encrypted communication with AI services

## 🚀 Future Enhancements

### Planned Features
- **TensorFlow Lite ML Models** - On-device craving prediction
- **Wearable Integration** - Smartwatch support for quick logging
- **Social Features** - Support groups and sharing
- **Advanced Analytics** - Deeper behavioral insights
- **Offline AI** - Local language model integration

### Technical Improvements
- **Performance optimization** - Lazy loading and caching
- **Accessibility** - Enhanced screen reader support
- **Internationalization** - Multi-language support
- **Advanced testing** - Automated UI testing

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

### Code Style
- Follow Dart/Flutter conventions
- Use meaningful variable names
- Add documentation for public APIs
- Maintain test coverage

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Check the documentation
- Review existing issues and discussions

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- OpenAI for AI capabilities
- Material Design team for design guidelines
- Smoking cessation research community for behavioral insights

---

**Note**: This app is designed to support smoking cessation efforts but should not replace professional medical advice. Users should consult healthcare providers for comprehensive quit-smoking programs.
