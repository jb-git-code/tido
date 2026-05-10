# Tido — Tasks organized. Life simplified.

> A clean, minimal task manager that keeps you organized and inspired, every single day.

Tido is a Flutter-based mobile app that helps you manage your daily tasks while keeping you motivated with a fresh quote every time you open the app. Built with Firebase under the hood, your tasks are always secure, synced, and instantly accessible.

---

## ✨ Key Features

### 🔐 Firebase Authentication
Tido keeps your data yours. Create an account or log in securely using **Firebase Authentication**. Every user gets their own private workspace — no mixing, no mess.

### ✅ Task Management with Cloud Firestore
Add, edit, delete, and complete tasks in real time powered by **Cloud Firestore**. Each task carries a title, description, due date, and status — so nothing slips through the cracks. Changes sync instantly across sessions.

### 💬 Daily Motivational Quote
Every time you open the app, Tido fetches a fresh motivational quote via a **REST API** call and displays it right at the top of your home screen — a small nudge to keep you moving forward.

### 🎨 Clean, Responsive UI
Designed with simplicity in mind. Tido features a distraction-free interface with smooth navigation, proper form validation, loading indicators, and graceful error handling — so the app always feels fast and reliable.

---

## 🏗️ How the App Works (Architecture & Data Flow)

Tido is built using a modern Flutter architecture, relying heavily on **Riverpod** for state management and **Firebase** as a backend service. Here is a thorough breakdown of how the different layers interact:

### 1. State Management (Riverpod)
The app uses Riverpod to manage global states and inject dependencies cleanly, avoiding tightly coupled code.
- **`authStateProvider`**: A `StreamProvider` that listens to `FirebaseAuth.instance.authStateChanges()`. This acts as the source of truth for the user's logged-in state.
- **`currentUserProvider`**: Extracts the current logged-in user from the `authStateProvider`.
- **`taskListStreamProvider`**: A `StreamProvider` that fetches tasks for the logged-in user. It reads the `currentUserProvider` to get the current user's email, and uses that to query Cloud Firestore for matching tasks. Because it's a stream, any updates in Firestore immediately reflect in the UI without requiring a manual refresh.

### 2. Data Layer (Services & Models)
- **`AuthService`**: Wraps the Firebase Authentication SDK. It handles `signInWithEmailAndPassword`, `createUserWithEmailAndPassword`, and `signOut`.
- **`FirestoreService`**: Manages the CRUD operations for tasks. It provides:
  - A real-time `getTasksStream(String userId)` that fetches tasks linked to a specific user and sorts them by date locally to avoid complex Firestore indexing requirements.
  - Write operations like `addTask`, `updateTask`, `deleteTask`, and `toggleComplete` which directly communicate with the `tasks` collection in Firestore.
- **`QuoteService`**: A simple service that makes an HTTP GET request to a public REST API (`api.quotable.io`) to fetch a random motivational quote.
- **`TaskModel`**: A Dart data class representing a task. It includes factory methods (`fromMap`, `toMap`) to seamlessly serialize and deserialize data to/from Cloud Firestore documents.

### 3. UI Layer (Routing & Screens)
The UI responds reactively to the state provided by Riverpod:
- **`main.dart`**: The entry point of the app. It watches `authStateProvider`. If a user is emitted, it routes them to `HomeScreen`. If `null` is emitted, it routes them to `LoginScreen`.
- **`LoginScreen` / `SignupScreen`**: Takes user input, calls the respective auth service methods, and handles loading/error states.
- **`HomeScreen`**: The central dashboard. It watches the `taskListStreamProvider` and gracefully handles the `loading` and `error` states. When `data` is available, it renders the list of `TaskCard` widgets.
- **`TaskFormScreen`**: A form for creating or editing tasks. When saved, it calls the appropriate method on `FirestoreService` (`addTask` or `updateTask`) passing in the authenticated user's email as the `userId`.

---

## 📁 Project Structure

```text
lib/
├── main.dart                 # App entry point, routing based on Auth state
├── firebase_options.dart     # Firebase configuration (auto-generated)
├── models/
│   ├── quote_model.dart      # Data model for the motivational quote
│   └── task_model.dart       # Data model for a task
├── providers/
│   ├── auth_provider.dart    # Riverpod providers for Authentication
│   ├── quote_provider.dart   # Riverpod providers for quotes
│   └── task_provider.dart    # Riverpod providers for Firestore tasks
├── screens/
│   ├── home_screen.dart      # Main dashboard displaying tasks and quote
│   ├── login_screen.dart     # User login interface
│   ├── progress_screen.dart  # Challenge progress screen
│   ├── signup_screen.dart    # User registration interface
│   └── task_form_screen.dart # Form to create/edit tasks
├── services/
│   ├── auth_service.dart       # Firebase Auth implementation
│   ├── firestore_service.dart  # Cloud Firestore implementation
│   └── quote_service.dart      # REST API client for quotes
├── theme/
│   └── app_theme.dart        # Global colors, typography, and theme definitions
└── widgets/                  # Reusable UI components (TaskCard, QuoteBanner, etc.)
```

---

## 🚀 Setup & Installation

1. **Clone the repository**
2. **Install dependencies**: run `flutter pub get`
3. **Firebase Setup**:
   - Create a project on the [Firebase Console](https://console.firebase.google.com/).
   - Enable **Email/Password Authentication**.
   - Enable **Cloud Firestore**.
   - Set up Firestore Rules to allow users to read/write their own documents:
     ```javascript
     rules_version = '2';
     service cloud.firestore {
       match /databases/{database}/documents {
         match /tasks/{taskId} {
           allow read, write: if request.auth != null && request.auth.token.email == resource.data.userId;
           allow create: if request.auth != null && request.auth.token.email == request.resource.data.userId;
         }
       }
     }
     ```
   - Initialize Firebase in your local project by running `flutterfire configure`.
4. **Run the app**: `flutter run`

---

## 🛠️ Built With

- **Flutter & Dart** — Cross-platform mobile development
- **Firebase Authentication** — Secure user login & signup
- **Cloud Firestore** — Real-time NoSQL database
- **Riverpod** — Clean, scalable state management
- **REST API** (`api.quotable.io`) — Daily motivational quotes