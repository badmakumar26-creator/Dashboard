import 'package:flutter/material.dart';
import '../core/location.dart';
import '../core/panel.dart';
import '../core/service_module.dart';

class WeatherModule extends LiveModule {
  WeatherModule() : super('/weather', const Duration(minutes: 10));

  @override
  String? get summary => data == null ? null : '${data['temp']}° ${data['city']}';

  @override
  int get priority => 1;

  // Weather codes follow the WMO table used by Open-Meteo.
  (String, IconData) get _sky {
    final int code = data?['code'] ?? 2;
    final bool day = data?['day'] ?? true;
    if (code >= 95) return ('Thunderstorm', Icons.thunderstorm);
    if (code >= 51) return ('Rainy', Icons.water_drop);
    if (code >= 45) return ('Foggy', Icons.foggy);
    if (code >= 1) return ('Cloudy', Icons.cloud);
    return day ? ('Sunny', Icons.wb_sunny) : ('Clear night', Icons.nightlight_round);
  }

  // The card colour follows the sky, so the weather is readable at a glance.
  List<Color> get _colors {
    final int code = data?['code'] ?? 2;
    if (data?['day'] == false) return const [Color(0xFF0B1026), Color(0xFF2B3A67)];
    if (code >= 51) return const [Color(0xFF29384D), Color(0xFF4A6178)];
    if (code >= 1) return const [Color(0xFF2F5D7C), seaTeal];
    return const [Color(0xFF0B63B6), Color(0xFF117A8B)];
  }

  @override
  Widget build(BuildContext context) => Panel(
      title: data?['city'] ?? 'Weather',
      icon: Icons.location_on,
      note: data == null ? null : 'Live',
      gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _colors),
      textColor: Colors.white,
      child: super.build(context));

  @override
  Widget errorView(BuildContext context) {
    final off = error is LocationUnavailable;
    final message = off
        ? 'Turn on location to see your weather'
        : error is PositionNotFound
            ? 'Could not find your position. Try near a window.'
            : 'Could not reach the weather service. Check your internet.';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(message),
      if (!off)
        Text('$error',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Colors.white70)),
      const SizedBox(height: 12),
      FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: ink),
        icon: const Icon(Icons.refresh, color: ink),
        label: Text(off ? 'Turn on location' : 'Try again'),
        onPressed: () async {
          if (off) await askForLocation(context);
          await refresh();
        },
      ),
    ]);
  }

  @override
  Widget buildData(BuildContext context) {
    final List hours = data['hours'];
    final rainy = hours.where((h) => h['rain'] >= 60);
    final (label, icon) = _sky;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text('${data['temp']}°',
            style: const TextStyle(fontSize: 64, height: 1, fontWeight: FontWeight.w300)),
        const SizedBox(width: 12),
        Expanded(child: Text('$label\nFeels like ${data['feels']}°')),
        Icon(icon, size: 52, color: taxiYellow),
      ]),
      const SizedBox(height: 12),
      Text(
          rainy.isEmpty
              ? 'No heavy rain expected soon'
              : 'Carry an umbrella, rain likely around ${rainy.first['time']}',
          style: const TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 16),
      Row(children: [
        for (final h in hours)
          Expanded(
            child: Column(children: [
              FittedBox(child: Text('${h['time']}')),
              const SizedBox(height: 4),
              Text('${h['temp']}°', style: const TextStyle(fontWeight: FontWeight.w800)),
              FittedBox(child: Text('${h['rain']}% rain', style: const TextStyle(fontSize: 11))),
            ]),
          ),
      ]),
    ]);
  }
}
