import 'package:flutter/material.dart';
import 'core/panel.dart';
import 'core/service_module.dart';
import 'home_screen.dart';
import 'modules/inbox.dart';
import 'modules/music.dart';
import 'modules/ride.dart';
import 'modules/weather.dart';

/// Add new services to this list.
List<ServiceModule> createModules() =>
    [RideModule(), InboxModule(), WeatherModule(), MusicModule()];

void main() => runApp(const DashboardApp());

class DashboardApp extends StatelessWidget {
  const DashboardApp({super.key});

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: seaTeal, brightness: brightness)
        .copyWith(surface: dark ? const Color(0xFF1B2335) : Colors.white);
    return ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: dark ? const Color(0xFF0E131F) : const Color(0xFFEEF1F5));
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'My Day',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: const HomeScreen(createModules: createModules),
      );
}
