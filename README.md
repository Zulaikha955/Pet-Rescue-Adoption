# 🐾 Pet Rescue & Adoption

A Flutter + Firebase Android app that helps people **adopt pets** and **report stray animals** on a live map, so rescuers can find them fast.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)

---

## 📖 About

Many pets need homes and many strays need help, but there is no simple place that connects the people involved. This app brings both into one place:

- Owners list pets for adoption, and adopters send inquiries.
- Anyone who spots a stray can pin its exact location, and others can navigate to it or call the reporter.

Built as a project for the **Mobile Application Development Lab** at COMSATS University Islamabad.

---

## ✨ Features

### 🐶 Adoption
- Register, log in, reset password, and log out (Firebase Authentication)
- List a pet with details and up to 3 photos
- Browse available pets with search and filters
- Pet detail screen with a photo gallery
- Send an adoption inquiry (one per pet per user)
- Owners see the inquiries on each of their listings
- "My Listings" screen to manage your own pets and their status

### 🚨 Stray Rescue
- Report a stray by pinning its location on an OpenStreetMap map (a pin is required)
- Browse all stray reports with their status
- Open the location in Google Maps, get directions, or call the reporter
- The reporter can update the rescue status and delete the report

### 🏠 Home Dashboard
- Live counters for available pets, adopted pets and rescued strays
- Quick-access menu cards and an Emergency banner
- Pull-to-refresh

### 🔐 Security
- Firestore security rules so users can edit only their own data
- Adoption inquiries cannot be changed after sending, and statuses are restricted to valid values

---

## 🛠️ Tech Stack

| Area | Technology |
|---|---|
| Framework | Flutter (Material 3), Dart |
| Authentication | Firebase Authentication (email and password) |
| Database | Cloud Firestore (live `snapshots()` streams) |
| Maps | `flutter_map` with OpenStreetMap tiles (no billing needed) |
| Location | `geolocator` |
| Images | `image_picker`, stored as compressed base64 in Firestore |
| Links and calls | `url_launcher` |

> **Why base64 photos?** Firebase Storage needs a paid plan, so photos are compressed (max width 700, quality 50) and stored inside the Firestore document, which keeps the project free.

---

## 🧱 Architecture

```
lib/
├── main.dart                  # Firebase init, login check (StreamBuilder)
├── main_shell.dart            # Bottom navigation: Home, Adopt, Strays, Profile
├── login_screen.dart          # Register, login, reset password
├── home_screen.dart           # Dashboard and live counters
├── adopt_screen.dart          # Pet list with search and filters
├── pet_detail_screen.dart     # Pet details and photo gallery
├── list_pet_screen.dart       # Add a pet for adoption
├── inquiry_screen.dart        # Send an adoption inquiry
├── pet_inquiries_screen.dart  # Inquiries received by an owner
├── my_listings_screen.dart    # Manage your own listings
├── strays_screen.dart         # List of stray reports
├── report_stray_screen.dart   # Report a stray with a map pin
├── location_picker_screen.dart# Map to choose a location
├── stray_detail_screen.dart   # Map preview, directions, call, status
├── profile_screen.dart        # Account info and logout
├── app_utils.dart             # Helpers, photo picker, gallery
├── status_chip.dart           # Pet status chip
└── stray_status_chip.dart     # Stray status chip
```

**Firestore collections**

| Collection | Purpose |
|---|---|
| `pets` | Pets listed for adoption |
| `adoption_inquiries` | Inquiries (document id is `petId_userId`) |
| `stray_reports` | Reported stray animals with coordinates |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.x) and Android Studio with the Android SDK
- A Firebase project with **Email/Password** sign-in and **Cloud Firestore** enabled
- Node.js, then `npm install -g firebase-tools`, then `dart pub global activate flutterfire_cli`

### Setup

```bash
# 1. Clone the repository
git clone https://github.com/[your-username]/pet_rescue_adoption.git
cd pet_rescue_adoption

# 2. Install packages
flutter pub get

# 3. Connect your own Firebase project
flutterfire configure

# 4. Run on a connected phone or emulator
flutter run
```

### Android permissions
Make sure `android/app/src/main/AndroidManifest.xml` contains:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

### Firestore rules
Publish the rules in `firestore.rules` from the Firebase console (**Firestore → Rules**).

### Build the APK

```bash
flutter build apk --release
```

The file is created at `build/app/outputs/flutter-apk/app-release.apk`.

---

## 🔮 Future Improvements
- Rescue organization profiles
- Contact and About pages
- Public browsing without login
- Push notifications for new inquiries

---

## 👩‍💻 Author

**Zulaikha Ghaffar**
BS Artificial Intelligence, COMSATS University Islamabad
GitHub: Zulaikha955(https://github.com/Zulaikha955)

---

## 📄 License

This project was made for educational purposes.
