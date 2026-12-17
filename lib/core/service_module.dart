import 'dart:async';
import 'package:flutter/material.dart';
import 'api.dart';
import 'location.dart';

/// Base class for every service on the home screen.
abstract class ServiceModule extends ChangeNotifier {
  /// Higher numbers appear first.
  int get priority => 0;

  /// Docked modules stay at the bottom of the screen.
  bool get docked => false;

  /// Short text for the header chips.
  String? get summary => null;

  Widget build(BuildContext context);
}

/// A service that loads data and refreshes it on a timer.
abstract class LiveModule extends ServiceModule {
  LiveModule(this.path, Duration every) {
    refresh();
    _timer = Timer.periodic(every, (_) => refresh());
  }

  final String path;
  dynamic data;
  Object? error;
  int _latest = 0;
  bool _disposed = false;
  late final Timer _timer;
  Timer? _retry;

  Future<void> refresh() async {
    _retry?.cancel();
    final id = ++_latest;
    try {
      final result = await Api.get(path);
      if (_disposed || id != _latest) return;
      data = result;
      error = null;
    } catch (e) {
      if (_disposed || id != _latest) return;
      error = e;
      // Do not keep showing weather once location is switched off.
      if (e is LocationUnavailable) {
        data = null;
      } else {
        _retry = Timer(const Duration(seconds: 20), refresh);
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer.cancel();
    _retry?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (data != null) return buildData(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: error == null ? const LinearProgressIndicator() : errorView(context),
    );
  }

  Widget errorView(BuildContext context) =>
      TextButton(onPressed: refresh, child: const Text('Could not load. Tap to retry'));

  Widget buildData(BuildContext context);
}
