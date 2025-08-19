# Vent - iOS App

A simple iOS app that helps users vent their frustrations by providing a dedicated space to express their emotions while tracking the time spent venting.

## Features

- **Simple Interface**: Clean, minimalist design with a large circular button in the center
- **Vent Button**: Large, prominent button that users can press when they need to vent
- **Time Tracking**: Records the duration of each venting session
- **Session History**: Keeps track of recent venting sessions with timestamps and durations
- **Visual Feedback**: Button changes color and shows a stop icon while venting
- **Beautiful UI**: Modern SwiftUI design with gradients and smooth animations

## How It Works

1. **Open the App**: Users launch the Vent app when they feel frustrated or angry
2. **Press the Button**: Tap the large circular button in the center to start venting
3. **Vent**: The button turns red/orange and shows a stop icon while recording time
4. **Stop**: Tap the button again to stop venting and save the session
5. **View History**: See recent venting sessions with timestamps and durations

## Technical Details

- **Platform**: iOS 17.0+
- **Framework**: SwiftUI
- **Language**: Swift
- **Architecture**: MVVM with @State properties
- **Target Devices**: iPhone and iPad

## Project Structure

```
Vent/
├── Vent.xcodeproj/          # Xcode project file
├── Vent/
│   ├── VentApp.swift        # Main app entry point
│   ├── ContentView.swift    # Main UI and logic
│   ├── Info.plist          # App configuration
│   └── Assets.xcassets/    # App icons and assets
└── README.md               # This file
```

## Getting Started

1. Open the project in Xcode 15.0 or later
2. Select your development team in the project settings
3. Build and run on a simulator or device
4. The app will launch with the main vent interface

## App Store Deployment

To deploy to the App Store:

1. Update the bundle identifier in project settings
2. Configure your development team and signing
3. Set up App Store Connect
4. Archive and upload the build
5. Submit for review

## Customization

The app can be easily customized by:

- Changing colors in the gradient backgrounds
- Modifying the button size and appearance
- Adding haptic feedback
- Implementing data persistence for vent history
- Adding sound effects or animations
- Including mood tracking or journaling features

## Privacy

This app:
- Does not record audio or video
- Only tracks time spent venting
- Stores data locally on the device
- Does not collect personal information
- Respects user privacy

## Support

For questions or support, please refer to the project documentation or contact the development team.

---

**Vent** - Because everyone needs a moment to let it out.


