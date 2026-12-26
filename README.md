# Cartographer

Open `Cartographer.xcodeproj` in Xcode with an iOS 26.5 or newer SDK. Resolve Firebase packages and run the Cartographer scheme. A fresh checkout needs its Firebase configuration at `Cartographer/GoogleService-Info.plist` for bundle ID `com.pruthvi.Cartographer`. Enable email/password sign-in in the matching Firebase project.

## Using a map

1. Sign in and create a named map from Maps. Choose a cover or select a photo.
2. Tap a location and choose Add Place, or search inside a map and select a result. Add a category, icon, color, notes and an optional photo.
3. Tap a pin to view or edit it. Address lookup needs a connection. The app caches successful lookups locally.
4. Open Routes and add waypoints in order. Saved lines connect the waypoints directly. Open a route to get walking or driving directions, distance, time and individual steps. Start Navigation opens a selected leg in Apple Maps.
5. Use the share button on the map to share an image of the viewport, an Apple Maps link to the center or a complete JSON-based `.cartographer` file. The file includes photos, notes and every route. Use the import button on Maps to create a separate copy. The file limit is 40 MB.

## Local storage

Firebase handles authentication. Each account has a separate SwiftData store on the device. Signing out preserves the local library. There is no cloud sync. Previously shared, unowned records in the old default store are left untouched. Clear All Data applies to the active account only. Keep exported copies private if they include sensitive locations.

## Checks

With a single iOS simulator running, use `bash Tests/run.sh` for local checks or `bash Tests/run.sh booted --live` to include Apple Maps search, geocoding and directions. Replace `booted` with a simulator UDID to select a specific device. Tests use synthetic records and temporary stores.

Before distribution, test account creation, password reset, sign-out and account switching with dedicated Firebase test users. Verify permission prompts, photo selection, file sharing and navigation on a physical device.
