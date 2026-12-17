# My Day

A single home screen for rides, inbox, weather and music.

## Run
    flutter create .
    flutter pub get
    flutter run

## Mock API
1. Set baseUrl to http://localhost:8080 and apiKey to my-demo-key in lib/config.dart.
2. Run: dart run tool/mock_server.dart
3. For an Android phone on USB: adb reverse tcp:8080 tcp:8080

## Design approach
- The header gives a glance at every service; tapping a chip jumps to its card.
- The most urgent card comes first. An important unread message outranks weather.
- The music player stays within thumb reach.

## Implementation
Each service is a ServiceModule, registered in createModules().
Weather is live from Open-Meteo for the phone's location. Music is simulated.
