# BEACON - Disaster Response Communication App

<div align="center">

**A peer-to-peer disaster response application for offline emergency communication and resource coordination**

[![Flutter](https://img.shields.io/badge/Flutter-3.9.2-02569B?logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart)](https://dart.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

</div>

---

## Introduction

BEACON is a revolutionary disaster response application designed to enable communication and resource coordination when traditional infrastructure fails. Built with Flutter, it leverages peer-to-peer (P2P) connectivity through Nearby Connections API, allowing users to create ad-hoc communication networks without requiring internet or cellular connectivity.

In disaster scenarios where communication infrastructure is compromised, BEACON provides a lifeline for:
- **Emergency Communication**: Text, voice, and location sharing
- **Resource Management**: Coordinate offers and requests for critical supplies
- **Network Formation**: Create and join emergency response rooms
- **Offline Operation**: Full functionality without internet connectivity
- **Voice Commands**: Hands-free operation for accessibility

---

## Contributors

This project was developed by a dedicated team of five contributors:

## Team Members  
> - [Seif Yasser](https://github.com/Seif-Yasser-Ahmed)
> - [Ahmed Nezar](https://github.com/Ahmed-Nezar)
> - [Kirollos Ehab](https://github.com/KirollosEMH)
> - [AbdulRahman Hesham](https://github.com/AHKSASE2002)
> - [Omar Ahmed](https://github.com/Omarbayom) 

---

## System Features

### Peer-to-Peer Communication
- **Room Creation**: Host emergency response rooms discoverable by nearby devices
- **Room Discovery**: Automatically detect and join available rooms
- **Multi-Device Support**: Connect multiple devices in a mesh network
- **Connection Management**: Handle device joins, leaves, and disconnections gracefully

### Real-Time Messaging
- **Text Messages**: Send and receive text-based communications
- **Voice Messages**: Record and share audio messages
- **Image Sharing**: Share photos and visual information
- **Location Sharing**: Broadcast GPS coordinates with accuracy indicators
- **Message History**: Persistent chat history stored locally

### Resource Management
- **Offer Resources**: Share available supplies (medical, food, shelter, communication)
- **Request Resources**: Broadcast needs to connected devices
- **Resource Matching**: View offers linked to specific requests
- **Quantity Tracking**: Update and track resource availability in real-time
- **Categories**: Organized by Medical, Food, Shelter, Communication, and Other

### Emergency Features
- **Emergency Alerts**: Broadcast urgent SOS messages to all connected devices
- **Emergency Contacts**: Store and quickly access critical contacts
- **Quick Actions**: One-tap calling of emergency contacts
- **Alert History**: Track all emergency notifications

### Voice Command System
- **Hands-Free Navigation**: Navigate the app using voice commands
- **Smart Parsing**: Natural language understanding for intuitive control
- **Multiple Command Types**: Navigation, room actions, resource actions, messaging
- **Accessibility**: Enables operation in hands-busy or limited-visibility scenarios

### Notification System
- **In-App Notifications**: Real-time alerts for messages, resources, and emergencies
- **System Notifications**: Background notifications when app is not active
- **Notification History**: Track all alerts and messages
- **Unread Badges**: Visual indicators for pending notifications

### Location Services
- **GPS Integration**: Share precise location coordinates
- **Accuracy Indicators**: Display location accuracy in meters
- **Map Support**: Open shared locations in external map applications
- **Offline Caching**: Store location data locally

### Persistent Storage
- **SQLite Database**: Robust local data storage
- **Chat History**: Preserve message history across sessions
- **Resource History**: Track offers and requests over time
- **Room History**: Maintain records of joined rooms
- **Secure Storage**: Encrypted storage for sensitive data

---

## System Overview

### Architecture
BEACON follows the **MVVM (Model-View-ViewModel)** architecture pattern with **Provider** for state management:

```
┌─────────────────────────────────────────────┐
│              User Interface                 │
│         (Views & Widgets)                   │
└────────────────┬────────────────────────────┘
                 │
                 │ Provider
                 ▼
┌─────────────────────────────────────────────┐
│            ViewModels                       │
│  (RoomViewModel, NotificationViewModel)     │
└────────────────┬────────────────────────────┘
                 │
                 │ Business Logic
                 ▼
┌─────────────────────────────────────────────┐
│             Services                        │
│  (NearbyConnections, VoiceCommand, etc.)    │
└────────────────┬────────────────────────────┘
                 │
                 │ Data Layer
                 ▼
┌─────────────────────────────────────────────┐
│      Models & Repositories                  │
│    (Database, Local Storage)                │
└─────────────────────────────────────────────┘
```

### Technology Stack

| Layer                 | Technology                    |
| --------------------- | ----------------------------- |
| **Framework**         | Flutter 3.9.2+                |
| **Language**          | Dart 3.0+                     |
| **P2P Networking**    | Nearby Connections API 4.3.0  |
| **Database**          | SQLite (sqflite_sqlcipher)    |
| **State Management**  | Provider (ChangeNotifier)     |
| **Voice Recognition** | Speech-to-Text                |
| **Location Services** | location 6.0.2                |
| **Notifications**     | flutter_local_notifications   |
| **Media**             | image_picker, audio_waveforms |
| **Security**          | flutter_secure_storage        |

### Core Components

#### 1. **NearbyConnectionsService**
Handles all P2P communication using Nearby Connections API:
- Device advertising (room hosting)
- Device discovery (room joining)
- Connection lifecycle management
- Message transmission and receipt
- Permission handling (Bluetooth, Location, Nearby WiFi)

#### 2. **RoomViewModel**
Central state management for all room operations:
- Room creation and joining
- Message handling (text, voice, image, location)
- Resource management (offers and requests)
- Connected device tracking
- Emergency alert broadcasting

#### 3. **VoiceCommandService**
Enables voice-controlled navigation and actions:
- Speech-to-text conversion
- Command parsing and execution
- Natural language understanding
- Multi-command support

#### 4. **Repository Pattern**
Data persistence layer with dedicated repositories:
- `ChatHistoryRepository`: Message storage
- `SavedResourceRepository`: Resource tracking
- `EmergencyAlertRepository`: Alert history
- `RoomHistoryRepository`: Room session records

---

## UI Overview

Watch a complete walkthrough of BEACON's user interface:

https://github.com/user-attachments/assets/2bdf85f4-64ed-4601-be3f-041158b43241

### Key Screens
- **Landing Page**: Entry point with room creation/joining options
- **Room Chat**: Real-time messaging interface with multimedia support
- **Resources Screen**: Browse and manage resource offers/requests
- **Profile Page**: User settings and emergency contacts
- **Network Screen**: Discover and connect to nearby rooms
- **My Resources**: Personal dashboard for tracking offers and requests

---

## Directory Structure

```
lib/
├── main.dart                          # Application entry point
│
├── database/                          # Data layer
│   ├── models/                        # Data models
│   │   ├── chat_history_model.dart
│   │   ├── emergency_alert_model.dart
│   │   ├── emergency_contact_model.dart
│   │   ├── notification_model.dart
│   │   ├── resource_model.dart
│   │   ├── room_history_model.dart
│   │   └── saved_resource_model.dart
│   │
│   ├── repositories/                  # Database access layer
│   │   ├── chat_history_repository.dart
│   │   ├── emergency_alert_repository.dart
│   │   ├── room_history_repository.dart
│   │   └── saved_resource_repository.dart
│   │
│   └── viewmodels/                    # State management
│       ├── room_viewmodel.dart        # Core room & messaging logic
│       └── notification_viewmodel.dart # Notification handling
│
├── services/                          # Business logic services
│   ├── nearby_connections_service.dart # P2P networking
│   ├── voice_command_service.dart      # Voice control
│   ├── local_notification_service.dart # System notifications
│   └── database_helper.dart            # SQLite helper
│
├── views/                             # UI screens
│   ├── landing.dart                   # Home screen
│   ├── create_room.dart               # Room creation flow
│   ├── network.dart                   # Room discovery
│   ├── room_chat.dart                 # Chat interface
│   ├── profile.dart                   # User profile
│   ├── resources.dart                 # Available resources
│   ├── my_resources_screen.dart       # Personal resources
│   ├── available_resources_screen.dart # Browse all resources
│   ├── requested_resources_screen.dart # View requests
│   ├── offer_resource.dart            # Create offer
│   ├── request_resource.dart          # Create request
│   └── debug_database.dart            # Development tools
│
├── widgets/                           # Reusable UI components
│   ├── bottom_nav_bar.dart            # Navigation bar
│   ├── in_app_notification.dart       # Toast notifications
│   ├── voice_command_dialog.dart      # Voice input UI
│   └── ...                            # Other widgets
│
└── theme/                             # Design system
    └── app_theme.dart                 # Colors, styles, constants
```

### Key Directories Explained

- **database/**: Complete data persistence layer with models, repositories, and ViewModels
- **services/**: Business logic separated from UI, including P2P networking and voice commands
- **views/**: Full-screen UI components representing app pages
- **widgets/**: Reusable UI components and custom widgets
- **theme/**: Centralized design system for consistent styling

---

## Testing Overview

BEACON includes comprehensive integration tests to ensure reliability in critical disaster scenarios.

### Testing Strategy

- **Integration Tests**: End-to-end testing of complete user workflows
- **Scenario-Based Testing**: Real-world disaster response simulations
- **Device Interaction**: Multi-device coordination testing
- **State Persistence**: Database and storage validation
- **Performance Testing**: Resource usage and response time monitoring

### Test Scenarios

#### **Scenario 1: App Launch & Initialization**
```dart
// scenario_1_app_launch.dart
```
- App launches successfully
- Permissions requested properly
- Database initialized
- UI renders correctly

#### **Scenario 2: Navigation Flow**
```dart
// scenario_2_navigation.dart
```
- Navigate between all screens
- Bottom navigation functions
- Back navigation works
- Deep linking support

#### **Scenario 3: Resource Management**
```dart
// scenario_3_resources.dart
```
- Create resource offers
- Create resource requests
- Browse available resources
- Accept and manage resources
- Delete resources

#### **Scenario 4: Performance Testing**
```dart
// scenario_4_performance.dart
```
- App startup time < 3 seconds
- Room creation time monitoring
- Message delivery latency
- Memory usage tracking
- Frame rate monitoring

#### **Scenario 5: Room Creation & Joining**
```dart
// scenario_5_create_join_room.dart
```
- Host creates room
- Room advertises successfully
- Peer discovers room
- Successful connection established
- Multiple device connections

#### **Scenario 6: Resource Request Flow**
```dart
// scenario_6_resource_request_flow.dart
```
- User requests resource
- Request broadcasts to room
- Other users see request
- Offer submitted for request
- Request-offer matching works

#### **Scenario 7: Resource Offer Flow**
```dart
// scenario_7_offer_resource_flow.dart
```
- User offers resource
- Offer broadcasts to room
- Other users see offer
- Offer quantity updates
- Offer accepted successfully

#### **Scenario 8: Profile Management**
```dart
// scenario_8_profile_management.dart
```
- View profile information
- Edit emergency contacts
- Add new contacts
- Delete contacts
- Call emergency contact

#### **Scenario 9: Emergency Alerts & Notifications**
```dart
// scenario_9_emergency_alert_notifications.dart
```
- Send emergency alert
- Alert broadcasts to all
- In-app notification shows
- System notification triggers
- Notification history updates

### Running Tests

```bash
# Run all integration tests
flutter test integration_test

# Run specific scenario
flutter test integration_test/scenario_1_app_launch.dart

# Run with device
flutter test integration_test --device-id=<device_id>

# Generate test reports
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

### Test Reports

Test results and recordings are stored in:
```
test_results/
├── logs/              # Test execution logs
├── recordings/        # Screen recordings of test runs
└── reports/           # HTML test reports
```

---

## Quick Start and Usage

### Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK**: Version 3.9.2 or higher
  ```bash
  flutter --version
  ```
- **Dart SDK**: Version 3.0 or higher
- **Android Studio** or **VS Code** with Flutter extensions
- **Android SDK**: API Level 21 or higher (for Android builds)
- **Physical Android Device**: Required for P2P testing (emulators don't support Nearby Connections)

### Installation Steps

1. **Clone the Repository**
   ```bash
   git clone https://github.com/yourusername/BEACON.git
   cd BEACON/beacon_app
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Check Flutter Setup**
   ```bash
   flutter doctor
   ```
   Resolve any issues reported by Flutter Doctor.

4. **Build the Application**
   
   For Android:
   ```bash
   flutter build apk --release
   ```
   
   For development:
   ```bash
   flutter run
   ```

### First-Time Setup

1. **Install APK on Device**
   ```bash
   # Find the APK in build/app/outputs/flutter-apk/
   adb install build/app/outputs/flutter-apk/app-release.apk
   ```

2. **Grant Permissions**
   - Location (Fine & Coarse)
   - Bluetooth
   - Nearby WiFi
   - Notifications
   - Microphone (for voice messages)
   - Camera (for image sharing)
   - Storage (for media)

3. **Configure Profile**
   - Navigate to Profile page
   - Add your emergency contacts
   - Set up your user information

### Basic Usage

#### Creating a Room
1. Launch BEACON app
2. Tap **"Create Room"** on landing page
3. Enter room name
4. Wait for nearby devices to discover your room
5. Approve connection requests

#### Joining a Room
1. Launch BEACON app
2. Tap **"Join Room"** on landing page
3. Wait for room discovery
4. Select a room from the list
5. Wait for host approval

#### Sending Messages
1. Enter an active room
2. Type message in text field
3. Tap send icon
4. Or tap microphone for voice message
5. Or tap image icon for photo sharing

#### Sharing Location
1. In room chat, tap location icon
2. Grant location permission if prompted
3. Wait for GPS lock
4. Location shared with accuracy indicator

#### Managing Resources
1. Navigate to Resources screen
2. **To Offer**: Tap "+" → Fill form → Submit
3. **To Request**: Switch to Requests tab → Tap "+" → Fill form
4. **To Browse**: View available resources from all users
5. **To Accept**: Tap on offer → "Accept"

#### Using Voice Commands
1. Tap microphone icon in bottom nav bar
2. Wait for "Listening..." prompt
3. Say command (e.g., "Go to profile", "Join a room")
4. App executes command automatically

### Advanced Features

#### Emergency Alerts
- Long-press emergency button
- Confirm alert
- Broadcasts to all connected devices
- Triggers system notifications

#### Offline Resource Coordination
- Create offers/requests even when alone
- Resources saved locally
- Automatically broadcast when devices connect

#### Multi-Device Testing
- Install on 2+ devices
- Create room on Device A
- Join from Device B
- Test message exchange

---

## Links and Resources

### Documentation
- [Flutter Documentation](https://docs.flutter.dev/)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Nearby Connections API](https://developers.google.com/nearby/connections/overview)
- [Provider Package](https://pub.dev/packages/provider)

### Key Dependencies
- [nearby_connections](https://pub.dev/packages/nearby_connections) - P2P networking
- [sqflite_sqlcipher](https://pub.dev/packages/sqflite_sqlcipher) - Encrypted database
- [provider](https://pub.dev/packages/provider) - State management
- [speech_to_text](https://pub.dev/packages/speech_to_text) - Voice recognition
- [location](https://pub.dev/packages/location) - GPS services
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) - Notifications
- [image_picker](https://pub.dev/packages/image_picker) - Camera/gallery access
- [url_launcher](https://pub.dev/packages/url_launcher) - External URLs

### Development Tools
- [Flutter DevTools](https://docs.flutter.dev/development/tools/devtools/overview)
- [Android Debug Bridge (ADB)](https://developer.android.com/studio/command-line/adb)
- [Logcat Viewer](https://developer.android.com/studio/debug/am-logcat)

### Related Projects
- [Disaster Response Systems](https://www.humanitarian-ict.org/)
- [Mesh Networking Solutions](https://www.meshnetworking.org/)
- [Emergency Communication Apps](https://emergency-communications.info/)

---

## Future Improvements

### Planned Features

#### Advanced Messaging
- [ ] **End-to-End Encryption**: Secure all communications
- [ ] **Message Reactions**: Emoji reactions to messages
- [ ] **Message Threads**: Reply to specific messages
- [ ] **File Transfer**: Share documents and large files
- [ ] **Read Receipts**: Track message delivery and reading
- [ ] **Typing Indicators**: Show when users are typing

#### Resource Enhancements
- [ ] **Resource Categories Expansion**: Add more specific categories
- [ ] **Priority Levels**: Urgent, high, medium, low priority
- [ ] **Expiration Times**: Auto-remove outdated resources
- [ ] **Resource Photos**: Attach images to offers/requests
- [ ] **Delivery Coordination**: Arrange resource handoff locations
- [ ] **Resource History**: Track fulfilled requests over time

#### Location Features
- [ ] **Offline Maps**: Download maps for offline use
- [ ] **Route Planning**: Navigate to resource locations
- [ ] **Geofencing**: Alert when devices enter/leave areas
- [ ] **Crowd Mapping**: Visualize resource distribution
- [ ] **Safe Zone Marking**: Designate and share safe locations

#### Voice Improvements
- [ ] **Multiple Languages**: Support for non-English commands
- [ ] **Custom Commands**: User-defined voice shortcuts
- [ ] **Voice Feedback**: Audible confirmations and responses
- [ ] **Continuous Listening**: "Hey BEACON" wake word
- [ ] **Voice-to-Text Translation**: Real-time message translation

#### Notification System
- [ ] **Custom Notification Sounds**: Per-category sounds
- [ ] **Notification Channels**: Granular notification control
- [ ] **Smart Notifications**: ML-based priority sorting
- [ ] **Notification Bundling**: Group related notifications
- [ ] **Scheduled Notifications**: Reminders and alerts

#### Medical Features
- [ ] **Medical ID**: Emergency medical information
- [ ] **First Aid Guide**: Built-in emergency procedures
- [ ] **Medical Alerts**: Share medical emergencies
- [ ] **Medication Tracking**: Log and share medication needs
- [ ] **Injury Documentation**: Photo and text injury reports

#### User Experience
- [ ] **Dark Mode**: Full dark theme support
- [ ] **Accessibility**: Screen reader optimization
- [ ] **Customizable Themes**: Color scheme options
- [ ] **Tutorial System**: Interactive onboarding
- [ ] **Offline Help**: Built-in documentation
- [ ] **Multi-Language UI**: Internationalization

#### Analytics & Monitoring
- [ ] **Usage Statistics**: Track app performance
- [ ] **Network Health**: Monitor connection quality
- [ ] **Resource Analytics**: Track resource flow
- [ ] **Performance Metrics**: Response time monitoring
- [ ] **Crash Reporting**: Automatic error reporting

#### Security Enhancements
- [ ] **User Authentication**: Verify user identity
- [ ] **Device Whitelisting**: Trust specific devices
- [ ] **Message Signing**: Verify message authenticity
- [ ] **Secure Backup**: Encrypted cloud backup
- [ ] **Data Expiration**: Auto-delete old data

#### Platform Expansion
- [ ] **iOS Support**: Build for iPhone/iPad
- [ ] **Web Version**: Browser-based interface
- [ ] **Desktop Apps**: Windows/Mac/Linux support
- [ ] **Smartwatch Integration**: Wear OS support
- [ ] **IoT Integration**: Connect emergency devices

### Community Features
- [ ] **Public Room Discovery**: Browse global emergency rooms
- [ ] **Skill Sharing**: List and request specialized skills
- [ ] **Community Guidelines**: Moderation and safety
- [ ] **Volunteer Coordination**: Organize response teams
- [ ] **Donation Tracking**: Coordinate resource donations


---

## License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for details.

```
MIT License

Copyright (c) 2025 BEACON Team

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## Acknowledgments

- **Flutter Team**: For the amazing cross-platform framework
- **Google Nearby Team**: For the Nearby Connections API
- **Open Source Community**: For the excellent packages and libraries
- **Disaster Response Organizations**: For inspiration and use case insights
- **Beta Testers**: For valuable feedback and bug reports

---

## Contact & Support

For questions, feedback, or support:

- **GitHub Issues**: [Report bugs or request features](https://github.com/Seif-Yasser-Ahmed/BEACON/issues)
- **Discussions**: [Join community discussions](https://github.com/Seif-Yasser-Ahmed/BEACON/discussions)
- **Email**: seiffyasserr@gmail.com

---

<div align="center">

**Built with ❤️ for disaster resilience and community safety**

[⬆ Back to Top](#beacon---disaster-response-communication-app)

</div>
