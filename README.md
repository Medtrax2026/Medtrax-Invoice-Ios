# MedTrax

MedTrax is an iOS application for managing invoices, clients, reimbursements, mileage, per diem, invoice statuses, and PDF invoice exports.

---

## Requirements

Before running the project, make sure you have:

- macOS
- Xcode installed
- iOS Simulator or a physical iPhone
- Apple Developer account for signing and device testing
- Firebase project access, if Firebase is enabled

Recommended:

- Latest stable Xcode version
- iOS 16 or later

---

## How to Open in Xcode

1. Clone the repository:

```bash
git clone <repository-url>
```

2. Open the project folder.

3. Open the Xcode project file:

```bash
MedTrax.xcodeproj
```

If the project uses a workspace, open:

```bash
MedTrax.xcworkspace
```

4. Select the MedTrax app target.

5. Choose an iOS Simulator or connected iPhone.

6. Press:

```text
Cmd + R
```

to build and run the app.

---

## Required Packages

The project may use Swift Package Manager dependencies.

After opening the project in Xcode:

1. Go to:

```text
File > Packages > Resolve Package Versions
```

2. Wait for Xcode to download and resolve all packages.

If packages fail to load, try:

```text
File > Packages > Reset Package Caches
```

Then resolve packages again.

---

## Firebase Setup

If Firebase is enabled in the project, follow these steps:

1. Open the Firebase Console.
2. Create or select the Firebase project.
3. Add an iOS app using the same bundle identifier as the Xcode project.
4. Download the `GoogleService-Info.plist` file.
5. Add `GoogleService-Info.plist` to the Xcode project.
6. Make sure the file is included in the correct app target.

Firebase usually needs to be configured in the app startup flow:

```swift
FirebaseApp.configure()
```

Important checks:

- The Xcode bundle identifier must match the Firebase app bundle identifier.
- `GoogleService-Info.plist` must be added to the app target.
- Do not commit environment-specific Firebase files unless they are intended to be shared with the team.

---

## Apple Signing Notes

To run the app on a physical device or upload it to TestFlight/App Store:

1. Open the project in Xcode.
2. Select the app target.
3. Go to:

```text
Signing & Capabilities
```

4. Select the correct Apple Developer Team.
5. Confirm the bundle identifier is correct.
6. Make sure provisioning profiles and certificates are valid.

If signing errors appear:

- Enable `Automatically manage signing`
- Select the correct development team
- Clean the build folder
- Rebuild the project

Clean build shortcut:

```text
Shift + Cmd + K
```

---

## Build Instructions

### Run on Simulator

1. Open the project in Xcode.
2. Select an iOS Simulator.
3. Press:

```text
Cmd + R
```

### Run on Physical Device

1. Connect the iPhone to the Mac.
2. Trust the device if prompted.
3. Select the device from Xcode's device list.
4. Make sure signing is configured.
5. Press:

```text
Cmd + R
```

### Archive for TestFlight or App Store

1. Select a real iOS device or `Any iOS Device`.
2. Go to:

```text
Product > Archive
```

3. Wait for the archive to complete.
4. Xcode Organizer will open.
5. Validate and upload the archive to App Store Connect.

---

## Common Troubleshooting

### Packages Not Loading

Try:

```text
File > Packages > Reset Package Caches
File > Packages > Resolve Package Versions
```

### Signing Error

Check:

- Correct Apple Developer Team is selected
- Bundle identifier is correct
- Provisioning profile is valid
- Physical device is added to the Apple Developer account, if needed

### Firebase Error

Check:

- `GoogleService-Info.plist` exists in the project
- File is included in the app target
- Bundle identifier matches Firebase configuration
- Firebase initialization is present in the app startup flow

### Build Fails After Pulling Latest Code

Try:

```text
Product > Clean Build Folder
```

Then rebuild the app.

---

## Notes for Future Developers

- Keep business logic separated from UI code.
- Avoid committing local Xcode user files.
- Make sure Firebase and Apple signing are configured before testing.
- Update this README when new dependencies, configuration steps, or build requirements are added.

---

## Project Status

The project is ready for future maintenance and development. New developers should configure packages, Firebase, and Apple signing before running the app.
