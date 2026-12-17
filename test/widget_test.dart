import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_day/main.dart';

void main() {
  testWidgets('player asks the user to choose a song', (tester) async {
    await tester.pumpWidget(const DashboardApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Choose a song'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
