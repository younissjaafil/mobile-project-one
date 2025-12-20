# MedBuddy - System Architecture

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                         Mobile App (Flutter)                     │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐   ┌──────────────┐   ┌──────────────┐       │
│  │Splash Screen │───│Login Screen  │───│Home Screen   │       │
│  └──────────────┘   └──────────────┘   └──────────────┘       │
│                              │                  │                │
│                              └────┬─────────────┘                │
│                                   │                              │
│                       ┌───────────▼───────────┐                 │
│                       │Add Reminder Screen    │                 │
│                       └───────────┬───────────┘                 │
│                                   │                              │
├───────────────────────────────────┼──────────────────────────────┤
│                     Services Layer│                              │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │   │
│  │  │Auth Service  │  │Medicine      │  │OpenAI        │  │   │
│  │  │              │  │Service       │  │Service       │  │   │
│  │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  │   │
│  │         │                  │                  │          │   │
│  │         └──────────┬───────┴──────────────────┘          │   │
│  │                    │                                      │   │
│  │         ┌──────────▼───────────┐                         │   │
│  │         │MongoDB Service       │                         │   │
│  │         └──────────┬───────────┘                         │   │
│  └────────────────────┼──────────────────────────────────────┘  │
│                       │                                          │
└───────────────────────┼──────────────────────────────────────────┘
                        │
        ┌───────────────┴───────────────┐
        │                               │
┌───────▼────────┐              ┌──────▼────────┐
│   MongoDB      │              │   OpenAI API  │
│   (Cloud DB)   │              │   (GPT-3.5)   │
└────────────────┘              └───────────────┘
```

## 📊 Data Flow

### User Login Flow
```
1. User enters username
   ↓
2. AuthService checks MongoDB
   ↓
3. If exists → Update lastLogin
   If new → Create user
   ↓
4. Save session locally (SharedPreferences)
   ↓
5. Navigate to Home Screen
```

### Add Medicine Flow
```
1. User types medicine name
   ↓
2. After 2 seconds → OpenAI API call
   ↓
3. Fetch advantages, disadvantages, alternatives
   ↓
4. Display in UI
   ↓
5. User fills other details (dosage, time, type)
   ↓
6. Save to MongoDB (with username)
   ↓
7. Schedule local notification
   ↓
8. Return to Home Screen
```

### Load Medicines Flow
```
1. Get current username (AuthService)
   ↓
2. Query MongoDB for user's medicines
   ↓
3. Convert to Medicine objects
   ↓
4. Display in ListView
```

## 🗄️ Collections Structure

### 📁 users
- Stores user information
- Fields: username, createdAt, lastLogin
- Used for authentication and tracking

### 📁 medicines
- Stores medicine reminders
- Fields: id, username, name, dosage, time, type, isActive, medicineInfo
- Each document belongs to a specific user

## 🔐 Authentication Logic

```dart
// Simple username-based auth
1. Check if username exists in MongoDB
2. If yes → Login + update lastLogin
3. If no → Create new user + Login
4. Store username in SharedPreferences
5. Use username for all medicine operations
```

## 🌐 API Integration

### OpenAI API
- **Endpoint**: https://api.openai.com/v1/chat/completions
- **Model**: gpt-3.5-turbo
- **Purpose**: Fetch medicine information
- **Input**: Medicine name
- **Output**: JSON with advantages, disadvantages, alternatives

### MongoDB
- **Driver**: mongo_dart
- **Connection**: Via connection string from .env
- **Operations**: CRUD on users and medicines collections

## 📱 Screens

### 1. Splash Screen
- Initializes MongoDB connection
- Checks login status
- Routes to Login or Home

### 2. Login Screen
- Username input only
- Creates new user if needed
- Saves session locally

### 3. Home Screen
- Displays user's medicines
- Shows username in menu
- Logout option
- Clear all option

### 4. Add Reminder Screen
- Medicine name input
- Auto-fetch AI information
- Displays advantages/disadvantages/alternatives
- Save with user context

## 🔄 State Management

```
AuthService (Singleton)
├── currentUsername: String?
├── isLoggedIn: bool
└── Methods: login(), logout(), getDisplayName()

MedicineService (Singleton)
├── Uses AuthService for username
├── Fallback to SharedPreferences if offline
└── Methods: getMedicines(), addMedicine(), updateMedicine(), etc.

MongoDBService (Singleton)
├── Manages database connection
├── Collections: users, medicines
└── Methods: CRUD operations for both collections
```

## 🛡️ Security Features

1. **Environment Variables**: Sensitive data in .env file
2. **User Isolation**: Each user sees only their data
3. **No Password Storage**: Simple username authentication
4. **Secure Connection**: MongoDB connection uses authentication

## 📈 Scalability

- ✅ Multi-user support
- ✅ Cloud storage for data persistence
- ✅ API-based medicine information
- ✅ Offline fallback with SharedPreferences
- ✅ Session management

## 🎯 Future Enhancements

1. **Password Authentication**: Add password field for security
2. **Profile Management**: Edit user profile, preferences
3. **Medicine History**: Track taken/missed medicines
4. **Analytics**: Daily/weekly medicine adherence reports
5. **Multi-language Support**: Arabic/English interface
6. **Family Accounts**: Manage medicines for family members
7. **Doctor Integration**: Share medicine list with doctors
8. **Reminders History**: View past notifications

---

## 📚 Technology Stack

| Layer | Technology |
|-------|-----------|
| **Frontend** | Flutter (Dart) |
| **State Management** | StatefulWidget |
| **Local Storage** | SharedPreferences |
| **Cloud Database** | MongoDB |
| **AI Service** | OpenAI GPT-3.5 |
| **Notifications** | flutter_local_notifications |
| **HTTP Client** | http package |
| **Environment** | flutter_dotenv |

---

Built with 💙 Flutter
