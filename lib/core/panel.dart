import 'package:flutter/material.dart';

const ink = Color(0xFF14213D);
const taxiYellow = Color(0xFFFFC300);
const seaTeal = Color(0xFF0F6E6A);

/// Shared card used by all services.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.note,
    this.color,
    this.gradient,
    this.textColor,
  });

  final String title;
  final Widget child;
  final IconData? icon;
  final String? note;
  final Color? color, textColor;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = textColor ?? scheme.onSurface;
    return Material(
      color: color ?? scheme.surface,
      elevation: 2,
      shadowColor: Colors.black45,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(gradient: gradient),
        padding: const EdgeInsets.all(20),
        child: ListTileTheme(
          data: ListTileThemeData(textColor: text, iconColor: text),
          child: IconTheme(
            data: IconThemeData(color: text),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: text),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                  Expanded(
                    child: Text(title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  if (note != null) Text(note!),
                ]),
                const SizedBox(height: 16),
                child,
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
