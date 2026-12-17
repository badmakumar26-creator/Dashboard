import 'package:flutter/material.dart';
import '../core/panel.dart';
import '../core/service_module.dart';

class RideModule extends LiveModule {
  RideModule() : super('/ride', const Duration(seconds: 5));

  @override
  String? get summary => data == null ? null : data['eta'] == 0 ? 'Cab arrived' : 'Cab in ${data['eta']} min';

  @override
  int get priority => 3;

  @override
  Widget build(BuildContext context) =>
      Panel(title: 'Your ride', note: 'Uber', icon: Icons.local_taxi, color: taxiYellow, textColor: ink, child: super.build(context));

  @override
  Widget buildData(BuildContext context) {
    final int eta = data['eta'];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(eta == 0 ? 'Arrived' : '$eta min',
          style: const TextStyle(fontSize: 52, height: 1, fontWeight: FontWeight.w900)),
      Text('To ${data['destination']}, pickup at ${data['pickup']}'),
      const SizedBox(height: 16),
      // The car moves along the line as the driver gets closer.
      Stack(alignment: Alignment.center, children: [
        const Divider(color: ink, thickness: 3),
        AnimatedAlign(
          duration: const Duration(milliseconds: 600),
          alignment: Alignment(1 - (eta.clamp(0, 6) / 3), 0),
          child: const CircleAvatar(
              radius: 16, backgroundColor: ink, child: Icon(Icons.local_taxi, size: 18, color: taxiYellow)),
        ),
      ]),
      const SizedBox(height: 12),
      Text('${data['driver']}, ${data['car']}', style: const TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: ink, foregroundColor: Colors.white),
        icon: const Icon(Icons.call, color: Colors.white),
        label: const Text('Call driver'),
        onPressed: () => ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Calling is not available in this demo'))),
      ),
      const Divider(color: ink, height: 24),
      Text('Last trip: ${data['lastTrip']}'),
    ]);
  }
}
