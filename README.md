# 💊 MedBuddy - Smart Medicine Reminder App

A creative and smart Flutter medicine reminder application that helps you never miss your medication. Built with beautiful UI, custom widgets, and local notifications - **no database required!**

## ✨ Features

- 💊 **Multiple Medicine Types**: Support for Tablets, Syrups, Injections, and Drops with emoji icons
- ⏰ **Smart Reminders**: Daily notifications at scheduled times
- 📊 **Statistics Dashboard**: Track total, active, and inactive reminders
- 🎨 **Beautiful UI**: Gradient designs, smooth animations, and modern Material Design
- 💾 **No Database Needed**: Uses SharedPreferences for simple local storage
- 💬 **Health Quotes**: Motivational health messages on every screen
- 🔔 **Local Notifications**: Daily recurring reminders with sound and vibration
- 🌈 **Custom Widgets**: Reusable, modular components throughout the app

## 📱 Screens

1. **Splash Screen** - Animated welcome screen with health quotes
2. **Home Screen** - Main dashboard showing all medicine reminders with statistics
3. **Add Reminder Screen** - Form to create new medicine reminders with time picker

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

3. **Run the app**
   ```bash
   flutter run
   ```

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

### **3. Screens (User Interface)**

- **SplashScreen**: Animated intro with fade & scale effects
- **HomeScreen**: Lists all medicines, shows stats, refresh quotes
- **AddReminderScreen**: Form with validation, time picker, type selector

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
User fills form → Creates Medicine object →
Saves to SharedPreferences → Schedules notification →
Shows success message → Returns to Home
```

### Loading Medicines:

```
Open Home → Read from SharedPreferences →
Convert JSON to Medicine objects → Display in list
```

### Notification Flow:

```
Set time "9:00 PM" → Schedule daily notification →
At 9 PM daily → Phone shows reminder with sound/vibration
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

✅ **No Database** - Simple SharedPreferences storage  
✅ **Emoji System** - Visual medicine type identification  
✅ **Health Quotes** - Random motivational messages  
✅ **Beautiful UI** - Gradients, animations, shadows  
✅ **Statistics** - Real-time active/inactive tracking  
✅ **Smart Scheduling** - Automatic daily notifications  
✅ **Modular Design** - Reusable widget components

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
