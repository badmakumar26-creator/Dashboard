import 'package:flutter/material.dart';
import 'core/location.dart';
import 'core/panel.dart';
import 'core/service_module.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.createModules});
  final List<ServiceModule> Function() createModules;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final List<ServiceModule> _modules = widget.createModules();

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Refresh when the user comes back from the settings screen.
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await askForLocation(context);
      if (mounted) await _refresh();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    for (final module in _modules) {
      module.dispose();
    }
    super.dispose();
  }

  Widget _live(ServiceModule module) => ListenableBuilder(
      key: ObjectKey(module),
      listenable: module,
      builder: (context, _) => module.build(context));

  Future<void> _refresh() =>
      Future.wait(_modules.whereType<LiveModule>().map((m) => m.refresh()));

  @override
  Widget build(BuildContext context) {
    final cards = _modules.where((m) => !m.docked).toList();
    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'Good morning' : now.hour < 17 ? 'Good afternoon' : 'Good evening';
    final date = MaterialLocalizations.of(context).formatFullDate(now);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                ListenableBuilder(
                  listenable: Listenable.merge(cards),
                  builder: (context, _) {
                    final sorted = [...cards]..sort((a, b) => b.priority.compareTo(a.priority));
                    return Column(children: [
                      _Header(greeting: greeting, date: date, modules: sorted),
                      const SizedBox(height: 12),
                    // Two columns on tablets and landscape, one on phones.
                    LayoutBuilder(builder: (context, box) {
                      final width = box.maxWidth >= 640 ? (box.maxWidth - 12) / 2 : box.maxWidth;
                      return Wrap(spacing: 12, runSpacing: 12, children: [
                        for (final m in sorted)
                          SizedBox(key: GlobalObjectKey(m), width: width, child: _FadeIn(child: _live(m))),
                      ]);
                    }),
                    ]);
                  },
                ),
              ]),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final m in _modules.where((m) => m.docked)) _live(m),
          ]),
        ),
      ),
    );
  }
}

/// Greeting with a one-line glance at each service. Tap a chip to jump to it.
class _Header extends StatelessWidget {
  const _Header({required this.greeting, required this.date, required this.modules});
  final String greeting, date;
  final List<ServiceModule> modules;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [ink, seaTeal]),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(greeting,
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
        Text(date, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final m in modules)
            if (m.summary != null)
              ActionChip(
                label: Text(m.summary!),
                labelStyle: const TextStyle(color: ink, fontWeight: FontWeight.w700),
                backgroundColor: Colors.white,
                onPressed: () {
                  final target = GlobalObjectKey(m).currentContext;
                  if (target != null) {
                    Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 400));
                  }
                },
              ),
        ]),
      ]),
    );
  }
}

/// Cards slide up gently when the screen first opens.
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        child: child,
        builder: (_, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
        ),
      );
}
