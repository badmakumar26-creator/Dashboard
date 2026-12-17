import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import 'location.dart';

/// Single place for data. Screens never know if it is real or sample data.
class Api {
  static int _rideTick = 0;

  static Future<dynamic> get(String path) async {
    if (path == '/weather') return _weather();
    if (AppConfig.baseUrl.isNotEmpty) {
      final data = await _request(Uri.parse('${AppConfig.baseUrl}$path'), AppConfig.apiKey);
      // Mock services often wrap a single object in a list.
      return path != '/inbox' && data is List ? data.first : data;
    }
    await Future.delayed(const Duration(milliseconds: 400));
    return path == '/ride' ? _ride() : _inbox;
  }

  static Future<dynamic> _request(Uri url, [String key = '']) async {
    final response = await http.get(url, headers: {
      if (key.isNotEmpty) 'Authorization': 'Bearer $key',
    }).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('Status ${response.statusCode}', url);
    }
    return jsonDecode(response.body);
  }

  // Live weather from Open-Meteo (no key needed) for the phone location.
  static Future<Map<String, dynamic>> _weather() async {
    final place = await currentPlace();
    final data = await _request(Uri.parse('https://api.open-meteo.com/v1/forecast'
        '?latitude=${place.latitude}&longitude=${place.longitude}'
        '&current=temperature_2m,apparent_temperature,weather_code,is_day'
        '&hourly=temperature_2m,precipitation_probability'
        '&forecast_hours=5&timezone=auto'));
    final hourly = data['hourly'];
    return {
      'temp': data['current']['temperature_2m'].round(),
      'feels': data['current']['apparent_temperature'].round(),
      'live': true,
      'city': place.name,
      'code': data['current']['weather_code'],
      'day': data['current']['is_day'] == 1,
      'hours': [
        for (var i = 0; i < 5; i++)
          {
            'time': hourly['time'][i].substring(11, 16),
            'temp': hourly['temperature_2m'][i].round(),
            'rain': hourly['precipitation_probability'][i] ?? 0,
          }
      ],
    };
  }

  static Map<String, dynamic> _ride() => {
        'eta': 6 - (_rideTick++ % 7),
        'destination': 'Chennai Central',
        'driver': 'Karthik',
        'car': 'White Dzire, TN 09 BX 4821',
        'pickup': 'Main gate',
        'lastTrip': 'Yesterday, T. Nagar to Airport, ₹412',
      };

  static const _inbox = [
    {'id': 1, 'from': 'Priya', 'text': 'Can you approve the budget by 5 PM?', 'source': 'Mail', 'minutesAgo': 8, 'important': true},
    {'id': 2, 'from': 'Arjun', 'text': 'Shared the new mockups with you', 'source': 'Chat', 'minutesAgo': 25, 'important': false},
    {'id': 3, 'from': 'Calendar', 'text': 'Sprint review moved to 3:30 PM', 'source': 'Alert', 'minutesAgo': 60, 'important': false},
  ];
}
