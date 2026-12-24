# Architect Planner

A Flutter mobile app for architects and land owners to plan building blueprints.

## Features

- Enter land size in acres (auto-converts to square meters)
- Specify number of rooms and floors
- Choose building type (Duplex, Bungalow, Flat, Office)
- Generate a blueprint plan with:
  - Total land area
  - Recommended building footprint
  - Remaining space for parking/garden
  - Estimated room sizes
  - Simple 2D blueprint drawing (CustomPainter)
- Save plans and view history (local storage)
- Clean modern UI with dark blue and white theme

## Screens

- **Home**: Land & building inputs, "Generate Blueprint Plan" button, view saved plans
- **Result**: Calculations, 2D blueprint drawing, room sizes, save/unsave plan
- **History**: List of saved plans with option to view or delete

## Download the APK from GitHub Actions

A release APK is built automatically on every push to the `main` branch via GitHub Actions.

1. Go to your repository on GitHub: `https://github.com/michael86242486/ArchitectApp`
2. Click the **Actions** tab at the top of the page.
3. On the left sidebar, click the **Build Release APK** workflow.
4. Click the most recent run (the one with a green checkmark / success status).
5. Scroll down to the **Artifacts** section.
6. Click **app-release.apk** to download the APK file.
7. Transfer the APK to your Android device and install it (enable "Install from unknown sources" if prompted).

## Project Structure

```
lib/
  main.dart                 # App entry point, theme, routing
  models/plan_model.dart    # Plan & RoomSize data models
  services/local_storage.dart  # Local storage (shared_preferences)
  screens/home_screen.dart  # Input form screen
  screens/result_screen.dart # Blueprint result screen
  screens/history_screen.dart # Saved plans history screen
  widgets/blueprint_painter.dart # CustomPainter 2D blueprint drawing
android/
  app/build.gradle          # App-level Gradle config (release APK)
  ...
.github/workflows/build-apk.yml  # CI workflow that builds & uploads APK
```

## Technical Requirements

- Flutter, null safety, Material 3
- `shared_preferences` for local storage
- CustomPainter for the 2D blueprint drawing
- Dark blue (`#0A1128`) and white theme
- `android/app/build.gradle` configured for release APK builds

## License

MIT
