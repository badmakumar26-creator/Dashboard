import 'dart:convert';
import 'dart:io';

// Must match AppConfig.apiKey in lib/config.dart.
const apiKey = 'my-demo-key';

Future<void> main() async {
  var tick = 0;
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
  print('Mock API running on port 8080');

  await for (final request in server) {
    Object? body;
    if (request.headers.value('authorization') != 'Bearer $apiKey') {
      request.response.statusCode = HttpStatus.unauthorized;
      body = {'error': 'Wrong API key'};
    } else if (request.uri.path == '/ride') {
      body = {
        'eta': 6 - (tick++ % 7),
        'destination': 'Chennai Central',
        'driver': 'Karthik',
        'car': 'White Dzire, TN 09 BX 4821',
        'pickup': 'Main gate',
        'lastTrip': 'Yesterday, T. Nagar to Airport, ₹412',
      };
    } else if (request.uri.path == '/inbox') {
      // Edit this list and save, then restart the server.
      body = [
        {'id': 1, 'from': 'Priya', 'text': 'Can you approve the budget by 5 PM?', 'source': 'Mail', 'minutesAgo': 8, 'important': true},
        {'id': 2, 'from': 'Arjun', 'text': 'Shared the new mockups with you', 'source': 'Chat', 'minutesAgo': 25, 'important': false},
        {'id': 3, 'from': 'Calendar', 'text': 'Sprint review moved to 3:30 PM', 'source': 'Alert', 'minutesAgo': 60, 'important': false},
      ];
    } else {
      request.response.statusCode = HttpStatus.notFound;
      body = {'error': 'Not found'};
    }
    print('${request.method} ${request.uri.path} -> ${request.response.statusCode}');
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(body));
    await request.response.close();
  }
}
