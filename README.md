# My Day

This is my Flutter app for the "Unified Service Dashboard" task. The idea is simple: you shouldn't have to open four apps just to know if your cab is near, if someone needs a reply, or if it's going to rain. So I put all of it on one home screen.

## Screenshots

| Home | Inbox | Weather |
|---|---|---|
| <img src="screenshots/home.jpeg" width="240" alt="Home screen with greeting and ride card"> | <img src="screenshots/inbox.jpeg" width="240" alt="Inbox with filters and unread messages"> | <img src="screenshots/weather.jpeg" width="240" alt="Live weather card with hourly forecast"> |

| Song list | Now playing |
|---|---|
| <img src="screenshots/songs.jpeg" width="240" alt="Songs saved on the phone"> | <img src="screenshots/player.jpeg" width="240" alt="Player with artwork and controls"> |

## What's in the app

**Top header** - greeting, date and three quick chips (cab, unread count, weather). Tap a chip and it takes you to that card.

**Ride** - shows how many minutes until the cab arrives, a little car that moves along a line, driver and car details, and the last trip.

**Inbox** - unread count, message previews, All / Mail / Chat / Alert filters, swipe or tap to mark as read, and "Mark all as read".

**Weather** - live weather for wherever you are. It asks for location when the app opens. Shows temperature, feels like, an hourly forecast and an umbrella reminder if rain is likely. The card colour changes with the sky.

**Music** - plays songs saved on your phone. There's a mini player at the bottom, and tapping it opens the song list with artwork, a seek bar and play / pause / next / previous.

## What's real and what's sample data

- Weather is real (Open-Meteo, no key needed).
- Music is real, from phone storage.
- Ride and inbox are sample data. The task said real integrations aren't required.
- "Call driver" is only a demo button.

## Running it

    flutter pub get
    flutter run

Allow location and music access when the app asks.




## Why I designed it this way

- The cab is the most urgent thing, so it comes first and gets the bright yellow card.
- If an important message is unread, the inbox moves above the weather.
- Weather tells you what to do (take an umbrella) and not just numbers.
- Music stays at the bottom so it's easy to reach with your thumb.
- One column on phones, two on wider screens. Light and dark mode both work with the system setting.

## Code structure

    lib/
      main.dart            app theme and list of services
      home_screen.dart     header and card layout
      config.dart          API url and key
      core/                base module, data, location, shared card
      modules/             ride, inbox, weather, music

Every service is a `ServiceModule`. To add a new one (calendar, for example), write the class and add it to `createModules()` in `main.dart`. The home screen doesn't need big changes.

Packages used: http, geolocator, geocoding, photo_manager, just_audio, audio_metadata_reader.

## Things I'd improve next

- Connect real ride and mail APIs.
- Remember which messages were read after restarting the app.
- Keep music playing with notification controls when the app is in the background.
- Music is Android only for now, and loads the first 200 songs.
