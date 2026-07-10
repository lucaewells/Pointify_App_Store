# Pointify for iOS

Pointify is a native iPhone SwiftUI app for tracking daily points across eating, exercise, and study habits.

This repository is the App Store version of Pointify. It is intentionally separate from the installable web app so the iOS submission can use native SwiftUI views, local file persistence, and Apple Charts.

## Features

- Create saved activities with point values.
- Log activities against any day.
- Track eating, exercise, and study categories.
- See personal best, today's total, seven-day average, and goal streak.
- View native charts for daily fluctuations and category mix.
- Store data locally on device.
- No accounts, ads, analytics, or subscriptions.

## Opening in Xcode

1. Clone this repository on a Mac.
2. Open `Pointify.xcodeproj`.
3. Select the `Pointify` target.
4. In Signing & Capabilities, choose your Apple Developer team.
5. Change the bundle identifier if needed.
6. Run on a simulator or iPhone.

## Uploading to App Store Connect

1. Join the Apple Developer Program.
2. Create a new App Store Connect app record named `Pointify`.
3. Use bundle ID `com.lucaewells.Pointify` or update the Xcode project to match your registered bundle ID.
4. In Xcode, choose `Any iOS Device`.
5. Select `Product > Archive`.
6. In Organizer, choose `Distribute App`.
7. Choose `App Store Connect`, then upload.
8. In App Store Connect, set the app price to Free.
9. Add screenshots, description, privacy policy URL, and app privacy answers.
10. Submit for review.

## Privacy

Pointify does not collect user data. See `PRIVACY.md`.

## Pipeline control

The repository includes a small GitHub Actions validation workflow. It lists the
Xcode project, lints the app plist files, and checks that the App Store metadata
file is present before changes are accepted on `main`.

## Notes

This project needs a Mac with Xcode to build, sign, archive, and upload. The code in this repository is ready to open in Xcode, but the final App Store upload must be done through your Apple Developer account.
