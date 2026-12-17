import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class Place {
  const Place(this.name, this.latitude, this.longitude);
  final String name;
  final double latitude, longitude;
}

/// Location is off or the app is not allowed to use it.
class LocationUnavailable implements Exception {}

/// Location is on, but the phone could not get a position.
class PositionNotFound implements Exception {}

bool _isAllowed(LocationPermission p) =>
    p == LocationPermission.whileInUse || p == LocationPermission.always;

/// Asks for permission, then asks the user to switch location on.
Future<void> askForLocation(BuildContext context) async {
  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (!context.mounted) return;
    if (permission == LocationPermission.deniedForever) {
      await _prompt(context, 'Allow location', 'Turn on location permission for this app.',
          Geolocator.openAppSettings);
    } else if (_isAllowed(permission) && !await Geolocator.isLocationServiceEnabled()) {
      if (!context.mounted) return;
      await _prompt(context, 'Turn on location', 'This is needed to show weather where you are.',
          Geolocator.openLocationSettings);
    }
  } catch (_) {
    // The weather card still offers a button to try again.
  }
}

Future<void> _prompt(
    BuildContext context, String title, String message, Future<bool> Function() open) {
  return showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Not now')),
        FilledButton(
          onPressed: () {
            Navigator.pop(dialog);
            open();
          },
          child: const Text('Open settings'),
        ),
      ],
    ),
  );
}

/// Reads the current position. It never shows a popup.
Future<Place> currentPlace() async {
  if (!await Geolocator.isLocationServiceEnabled() ||
      !_isAllowed(await Geolocator.checkPermission())) {
    throw LocationUnavailable();
  }
  // A recent saved position is used if a fresh one takes too long (common indoors).
  Position? position;
  try {
    position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 20)),
    );
  } catch (_) {
    position = await Geolocator.getLastKnownPosition();
  }
  if (position == null) throw PositionNotFound();
  var name = 'Current location';
  try {
    final places =
        await Geocoding().placemarkFromCoordinates(position.latitude, position.longitude);
    if (places.isNotEmpty) {
      final area = places.first.subLocality;
      final city = places.first.locality;
      if (area != null && area.isNotEmpty) {
        name = area;
      } else if (city != null && city.isNotEmpty) {
        name = city;
      }
    }
  } catch (_) {
    // Keep the general name if the lookup fails.
  }
  return Place(name, position.latitude, position.longitude);
}
