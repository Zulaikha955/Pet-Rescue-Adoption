# Pet Rescue & Adoption – source files (rebuilt version)

This folder holds the app's Dart code (`lib/`) and the Firestore security rules (`firestore.rules`).
It does NOT contain the generated Android/iOS folders, `pubspec.yaml` or `firebase_options.dart`:
Flutter and FlutterFire create those for you.

## Set it up

1. Create a fresh project with the same package name as before:
   ```
   flutter create --org com.madlab.petrescue pet_rescue_adoption
   cd pet_rescue_adoption
   ```
2. Delete the generated `lib/main.dart`, then copy this folder's `lib/` files into the project's `lib/`.
3. Add the packages:
   ```
   flutter pub add firebase_core firebase_auth cloud_firestore image_picker flutter_map latlong2 geolocator url_launcher
   ```
4. Connect Firebase (use your existing Firebase project). This creates `lib/firebase_options.dart`:
   ```
   flutterfire configure
   ```
5. Open `android/app/src/main/AndroidManifest.xml` and add these lines inside `<manifest>`, above `<application>`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
   ```
   Optional: set `android:label="Pet Rescue"` on the `<application>` tag.
6. In the Firebase console, open Firestore Database > Rules, paste the contents of `firestore.rules`, and publish.
7. Run: `flutter run`

## Files in lib/

| File | What it does |
|---|---|
| main.dart | Starts Firebase; shows login or the app depending on the login state |
| login_screen.dart | Login, register, forgot password |
| main_shell.dart | Bottom navigation: Home, Adopt, Strays, Profile |
| home_screen.dart | Greeting, emergency banner, live counters, menu cards |
| adopt_screen.dart / pet_detail_screen.dart | Browse, search, filter pets; pet details and the Adopt button |
| list_pet_screen.dart | Form to list a pet with photos |
| inquiry_screen.dart / pet_inquiries_screen.dart | Send an adoption inquiry; owner reviews inquiries |
| my_listings_screen.dart | Owner's pets: change status, view inquiries, delete |
| report_stray_screen.dart / location_picker_screen.dart | Report a stray with a required map pin or GPS |
| strays_screen.dart / stray_detail_screen.dart | Stray list and details, Google Maps links, status update |
| profile_screen.dart | Account info, My listings, reset password, log out |
| app_utils.dart, status_chip.dart, stray_status_chip.dart | Shared helpers and status chips |

Collections used: `pets`, `adoption_inquiries`, `stray_reports`.
Rescue Organizations is not built yet (the Home card shows "coming soon").
