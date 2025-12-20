# 💊 MedBuddy - Smart Medicine Reminder App

A creative and smart Flutter medicine reminder application that helps you never miss your medication. Built with beautiful UI, custom widgets, local notifications, AI-powered medicine information, and cloud synchronization.

## ✨ Features

- 💊 **Multiple Medicine Types**: Support for Tablets, Syrups, Injections, and Drops with emoji icons
- ⏰ **Smart Reminders**: Daily notifications at scheduled times
- 🤖 **AI-Powered Medicine Information**: Get detailed medicine info (advantages, disadvantages, alternatives) using OpenAI
- 📊 **Statistics Dashboard**: Track total, active, and inactive reminders
- 🎨 **Beautiful UI**: Gradient designs, smooth animations, and modern Material Design
- 💾 **Local Storage**: Uses SharedPreferences for simple local data persistence
- 💬 **Health Quotes**: Motivational health messages on every screen
- 🔔 **Local Notifications**: Daily recurring reminders with sound and vibration
- 🌈 **Custom Widgets**: Reusable, modular components throughout the app
- 🔐 **Authentication**: Login system with MongoDB integration
- ☁️ **Cloud Sync**: Synchronize medicine data across devices

## 📱 Screens

1. **Splash Screen** - Animated welcome screen with health quotes
2. **Login Screen** - User authentication with MongoDB backend
3. **Home Screen** - Main dashboard showing all medicine reminders with statistics
4. **Add Reminder Screen** - Form to create new medicine reminders with AI-powered medicine information

## 🏗️ Project Structure

```
lib/
├── main.dart                      # App entry point
├── models/
│   └── medicine.dart             # Medicine data model
├── services/
│   ├── medicine_service.dart     # Local storage service (SharedPreferences)
│   └── notification_service.dart # Notification scheduling service
├── screens/
│   ├── splash_screen.dart        # Welcome screen with animation
│   ├── home_screen.dart          # Main screen with medicine list
│   └── add_reminder_screen.dart  # Add new reminder form
├── widgets/
│   └── custom_widgets.dart       # Reusable UI components
└── utils/
    └── constants.dart            # Colors, themes, medicine types, quotes
```

## 🎨 Custom Widgets

- **AppButton** - Styled button with icon support and loading state
- **AppInputField** - Custom text input with consistent styling
- **MedicineTypeSelector** - 4 emoji buttons for medicine type selection
- **MedicineCard** - Beautiful card displaying medicine details
- **HealthQuoteCard** - Gradient card showing motivational health quotes
- **EmptyStateWidget** - Friendly empty state with call-to-action

## 🔧 Technologies & Packages

- **Flutter SDK** ^3.9.2
- **shared_preferences** ^2.2.2 - Local data persistence
- **flutter_local_notifications** ^17.0.0 - Scheduling notifications
- **timezone** ^0.9.2 - Timezone support for notifications
- **intl** ^0.19.0 - Date and time formatting
- **http** ^1.2.2 - HTTP requests for API calls
- **flutter_dotenv** ^5.2.1 - Environment variable management
- **mongo_dart** ^0.10.4 - MongoDB database driver (mobile/desktop only)

## 🎯 Platform Support

✅ **Supported**: Android, iOS, macOS, Linux, Windows  
✅ **Supported (via Backend API)**: Web

> **Note (Web)**: The web build does not connect to MongoDB directly. Instead, it uses the Node/Express backend API (local or Railway) for user + medicine operations and cloud sync.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.9.2 or higher
- Dart 3.9.2 or higher
- Android Studio / VS Code with Flutter extensions
- Android device or emulator / iOS device or simulator

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/younissjaafil/mobile-project-one.git
   cd mobile-project-one
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Set up environment variables** (Optional - for OpenAI integration)

   Create a `.env` file in the root directory:

   ```
   OPENAI_API_KEY=your_openai_api_key_here
   # Native platforms (Android/iOS/desktop) only:
   MONGODB=your_mongodb_connection_string_here
   ```

   > **Note**: OpenAI integration is optional. The app works without it, but you won't get AI-powered medicine information.

4. **Run the app**
   ```bash
   flutter run
   ```

   For web:
   ```bash
   flutter run -d chrome
   ```

   Web uses the backend API defined in `HttpMongoDBService` (production Railway by default). For local web development, start the backend and switch the API base URL to `localUrl`.

## 📖 Beginner's Guide to the Code

### **1. Models (Data Structure)**

**`medicine.dart`** - Blueprint for medicine information:

```dart
Medicine {
  id: "123456"           // Unique identifier
  name: "Paracetamol"    // Medicine name
  dosage: "1 tablet"     // How much to take
  time: "09:00 PM"       // When to take
  type: Tablet 💊        // Type with emoji
  isActive: true         // Reminder enabled?
  medicineInfo: MedicineInfo {  // AI-generated information
    advantages: [...]    // Benefits and uses
    disadvantages: [...] // Side effects
    alternatives: [...]  // Alternative medicines
    generalInfo: "..."   // Description
  }
}
```

### **2. Services (Business Logic)**

#### **MedicineService** - Manages storage

- Saves/loads medicines using SharedPreferences
- Converts Medicine objects to/from JSON
- Handles add, update, delete operations

#### **NotificationService** - Manages reminders

- Schedules daily notifications
- Cancels notifications when medicines are deleted
- Handles permission requests

#### **OpenAIService** - AI-powered medicine information

- Integrates with OpenAI GPT-3.5 Turbo
- Fetches medicine advantages, disadvantages, and alternatives
- Returns structured medicine information in JSON format

#### **AuthService** - User authentication

- Username-based login: if the username exists, it logs in; otherwise it creates the username then logs in
- Manages authentication state
- Works with MongoDB backend

#### **MongoDBService** - Cloud database

- Connects directly to MongoDB on native platforms (via `mongo_dart`)
- Uses the backend API on web (via `http`)
- Stores user data and medicine records
- Enables cross-device synchronization

#### **SyncService** - Data synchronization

- Syncs local data with cloud database
- Handles conflict resolution
- Works automatically when user is logged in

### **3. Screens (User Interface)**

- **SplashScreen**: Animated intro with fade & scale effects
- **LoginScreen**: Username login / create
- **HomeScreen**: Lists all medicines, shows stats, refresh quotes
- **AddReminderScreen**: Form with validation, time picker, type selector, and AI-powered medicine info

### **4. Key Dart Concepts**

#### **Async/Await** (Waiting for operations)

```dart
// Wait for data to load before using it
var medicines = await getMedicines();
```

#### **StatefulWidget** (Dynamic content)

```dart
// Screen that changes when data updates
class HomeScreen extends StatefulWidget { ... }
```

#### **setState()** (Trigger UI update)

```dart
setState(() {
  _medicines = newMedicines;  // Update data and redraw screen
});
```

## 🎯 How Data Flows

### Adding a Medicine:

```
User fills form → (Optional) Fetch AI info from OpenAI →
Creates Medicine object → Saves to SharedPreferences →
(Optional) Sync to MongoDB → Schedules notification →
Shows success message → Returns to Home
```

### Loading Medicines:

```
Open Home → Read from SharedPreferences →
(Optional) Sync with MongoDB if logged in →
Convert JSON to Medicine objects → Display in list
```

### Notification Flow:

```
Set time "9:00 PM" → Schedule daily notification →
At 9 PM daily → Phone shows reminder with sound/vibration
```

### AI Medicine Information Flow:

```
User types medicine name → Debounced API call to OpenAI →
GPT-3.5 returns structured JSON → Parse and display
advantages, disadvantages, alternatives → Saved with medicine
```

## 🎨 Design System

### Colors

- Primary: `#6C63FF` (Purple)
- Secondary: `#4CAF50` (Green)
- Accent: `#FF6B6B` (Red)
- Background: `#F5F7FA` (Light Gray)

### Medicine Types

- 💊 **Tablet** - Purple
- 🧴 **Syrup** - Pink
- 💉 **Injection** - Red
- 👁️ **Drops** - Blue

### Health Quotes

- "Your health is your wealth. 💰"
- "Small pills, big health. 💊"
- "The greatest wealth is health. 🌟"
- And 7 more motivational messages!

## 🔔 Notification Setup

The app automatically:

- Requests notification permissions on first run
- Schedules daily recurring notifications
- Shows notifications even when app is closed
- Includes medicine emoji, name, and dosage in notification

## 💡 What Makes It Creative?

✅ **AI Integration** - OpenAI-powered medicine information with advantages, disadvantages, and alternatives  
✅ **Hybrid Storage** - Local storage with optional cloud sync  
✅ **Smart Architecture** - Separation of concerns with multiple service layers  
✅ **Emoji System** - Visual medicine type identification  
✅ **Health Quotes** - Random motivational messages  
✅ **Beautiful UI** - Gradients, animations, shadows  
✅ **Statistics** - Real-time active/inactive tracking  
✅ **Smart Scheduling** - Automatic daily notifications  
✅ **Modular Design** - Reusable widget components  
✅ **Cross-Platform** - Works on mobile, desktop, and web (with limitations)

## 🐛 Troubleshooting

### Common Issues

**Issue**: Web app can't log in / sync (server not available)  
**Solution**:
1. Ensure the backend is running and reachable (check `/health`)
2. If developing locally, start the backend (`npm start` in `medpill_backend`) and set `HttpMongoDBService.baseUrl` to `localUrl`
3. If using Railway, confirm the deployed backend URL is correct and CORS allows your web origin

**Issue**: OpenAI medicine information not loading  
**Solution**: 
1. Check if your `.env` file exists and contains a valid `OPENAI_API_KEY`
2. Ensure you have internet connectivity
3. Verify your OpenAI API key has credits available

**Issue**: Notifications not appearing  
**Solution**: 
1. Check app notification permissions in device settings
2. Ensure the app is not in battery optimization mode
3. Verify notification permissions were granted when prompted

**Issue**: `flutter pub get` shows package version conflicts  
**Solution**: Run `flutter pub outdated` to see available updates, or use the versions specified in `pubspec.yaml`

## 📱 Screenshots

_Coming soon!_

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

## 📄 License

This project is open source and available under the MIT License.

## 👨‍💻 Author

**Younis Jaafil**

- GitHub: [@younissjaafil](https://github.com/younissjaafil)

## 📚 Learning Resources

If you're new to Flutter:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)
- [Flutter Documentation](https://docs.flutter.dev/)

---

**Made with ❤️ By Youniss**
