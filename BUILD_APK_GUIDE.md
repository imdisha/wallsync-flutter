# How to Build APK for Your Phone

## Step 1: Install Android Studio

1. **Download Android Studio** from: https://developer.android.com/studio
2. **Install Android Studio**:
   - Run the installer
   - Follow the setup wizard
   - When prompted, install:
     - Android SDK
     - Android SDK Platform
     - Android Virtual Device (optional - not needed for APK)

3. **Accept Android SDK licenses** (after installation):
   ```bash
   flutter doctor --android-licenses
   ```
   (Press 'y' to accept all licenses)

## Step 2: Build the APK

Open PowerShell/Terminal in your project folder and run:

```bash
# Make sure Flutter path is set
$env:Path += ";C:\src\flutter\bin"

# Build APK
flutter build apk --release
```

**Or build an App Bundle (smaller size, for Google Play):**
```bash
flutter build appbundle --release
```

The APK file will be created at:
```
build\app\outputs\flutter-apk\app-release.apk
```

## Step 3: Transfer APK to Your Phone

### Method 1: USB Cable
1. Connect your phone to laptop via USB
2. Enable **USB Debugging** on phone:
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
   - Go back to Settings → Developer Options
   - Enable "USB Debugging"
3. Copy `app-release.apk` to your phone's Download folder
4. Disconnect phone

### Method 2: Email/Cloud
1. Upload `app-release.apk` to Google Drive, Dropbox, or email
2. Download it on your phone

### Method 3: Share via WiFi (using ShareIt, Xender, etc.)
1. Use a file sharing app like ShareIt, Xender, or SendAnywhere
2. Send the APK file from laptop to phone

## Step 4: Install on Your Phone

1. On your phone, open **File Manager** (or Downloads folder)
2. Find `app-release.apk` file
3. **Tap on it** to install
4. If you see "Install blocked", go to:
   - Settings → Security → Enable "Install from Unknown Sources"
   - Or Settings → Apps → Special Access → Install Unknown Apps
5. Tap "Install" and wait
6. Tap "Open" to launch the app

## Quick Commands Summary

```bash
# Set Flutter path (PowerShell)
$env:Path += ";C:\src\flutter\bin"

# Check Android setup
flutter doctor

# Build APK
flutter build apk --release

# Find your APK
# Location: build\app\outputs\flutter-apk\app-release.apk
```

## Troubleshooting

### If "Android SDK not found" error:
1. Make sure Android Studio is installed
2. Run: `flutter config --android-sdk C:\Users\YourName\AppData\Local\Android\Sdk`
   (Replace YourName with your Windows username)

### If build fails:
- Make sure you accepted licenses: `flutter doctor --android-licenses`
- Check internet connection (downloads dependencies)

### If installation blocked on phone:
- Enable "Install from Unknown Sources" in phone settings
- Different Android versions have different menu locations

## File Size Note

The APK will be around 30-50 MB. This is normal for Flutter apps as they include the Flutter engine.


