# My Day

A single home screen for rides, inbox, weather and music.

## Run
    flutter create .
    flutter pub get
    flutter run
#Screenshort
- Added in  screenshot File in  directory 

## Design approach
- The header gives a glance at every service; tapping a chip jumps to its card.
- The most urgent card comes first. An important unread message outranks weather.
- The music player stays within thumb reach.

## Implementation
Each service is a ServiceModule, registered in createModules().
Weather is live from Open-Meteo for the phone's location. Music is simulated.
