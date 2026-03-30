# Drift: Minimalist Personal To-Do App

Drift is a stunning, minimalist task management ecosystem consisting of a highly responsive **React/Vite Progressive Web App (PWA)** and a native **Flutter Android App**. 

Designed with smooth gradients, glassmorphism UI elements, and frictionless UX, Drift helps you manage your day with perfect synchronization across your devices.

## 🚀 Features

- **📱 True Cross-Platform Capabilities**: Native Android app (via Flutter) and an installable PWA for desktop/iOS users.
- **⚡ Real-Time Bi-Directional Sync**: Uses Firebase Firestore to instantly sync tasks and lists between your phone and your browser. Change a task on the web, watch it immediately complete on your phone.
- **💾 Offline-First Architecture**: Built reliably on Dexie (IndexedDB) for the web and SQLite for Android, meaning Drift always works blazingly fast even without an internet connection.
- **🤖 Built-in AI Parsing**: Type exactly what you want (e.g., "Schedule dentist checkup tomorrow at 2 PM high priority") and watch the AI seamlessly format your task metadata.
- **🎉 Gamified Productivity**: Tracks completion streaks and shoots confetti across the screen when you get things done.

## 🛠 Tech Stack

### Web App (PWA)
- **Frontend**: React 18, Vite
- **Global State**: Zustand
- **Local Database**: Dexie (IndexedDB wrappers)
- **Animations**: Framer Motion, Dnd-Kit (Drag & Drop)

### Android Native App
- **Framework**: Flutter (Dart)
- **State Management**: Riverpod
- **Local Database**: sqflite

### Backend & Infrastructure
- **Authentication**: Firebase Google Sign-In
- **Database**: Cloud Firestore
- **Hosting**: Firebase Hosting

## 💻 Running the Web App Locally

1. Install dependencies:
   ```bash
   npm install
   ```
2. Start the Vite development server:
   ```bash
   npm run dev
   ```
3. To build for production locally:
   ```bash
   npm run build
   ```

## 📱 Running the Android App

1. Navigate to the Android sub-project:
   ```bash
   cd drift_android
   ```
2. Fetch Flutter packages:
   ```bash
   flutter pub get
   ```
3. Boot up your Android Emulator or connect a device, then run:
   ```bash
   flutter run
   ```

## ☁️ Deployment

The web app is configured to deploy directly to Firebase Hosting. If you have the Firebase CLI installed and authenticated:
```bash
npm run build
firebase deploy --only hosting
```

---
*Created with simplicity and productivity in mind.*
