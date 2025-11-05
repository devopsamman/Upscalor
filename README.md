# Upscalor AI

A modern Flutter app with glassmorphism design for AI image and video upscaling.

## Features

- 🎨 Modern glassmorphism UI design
- 🖼️ Image upscaling support (up to 25MB, 5000×5000px)
- 🎥 Video upscaling support (up to 1 minute runtime)
- 💳 Credit-based pricing system
- ⚙️ Comprehensive settings page
- 🎯 Beautiful 3D illustrations

## Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)

### Installation

1. Clone the repository
2. Install dependencies:

```bash
flutter pub get
```

3. Run the app:

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point with GoRouter setup
├── themes/
│   └── app_theme.dart       # Theme system with glassmorphism styles
├── screens/
│   ├── splash_screen.dart   # Animated splash screen
│   ├── home_screen.dart     # Main home screen with cards
│   ├── image_screen.dart    # Image upload and gallery
│   ├── video_screen.dart    # Video upload and gallery
│   ├── credit_screen.dart   # Pricing plans
│   └── settings_screen.dart # User settings and profile
└── widgets/
    ├── glass_button.dart         # Reusable glassmorphic button
    ├── glass_card.dart           # Glassmorphic card with backdrop filter
    ├── bottom_nav_bar.dart       # Custom bottom navigation bar
    ├── image_illustration.dart   # 3D image card illustration
    └── video_illustration.dart   # 3D video card illustration
```

## Design System

- **Primary Colors**: Violet (#A259FF) to Purple (#B57CFF)
- **Typography**: Poppins font family
- **Effects**: Glassmorphism with backdrop filters
- **Navigation**: GoRouter for declarative routing

## Dependencies

- `go_router` - Navigation
- `image_picker` - Image and video selection
- `video_player` - Video playback

## Fonts

- **Poppins** - Local font files included in `assets/fonts/`
  - Regular (400)
  - Medium (500)
  - SemiBold (600)
  - Bold (700)

## License

Created by Amman Khan

