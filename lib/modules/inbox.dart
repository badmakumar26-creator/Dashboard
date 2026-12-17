import 'package:flutter/material.dart';
import '../core/panel.dart';
import '../core/service_module.dart';

class InboxModule extends LiveModule {
  InboxModule() : super('/inbox', const Duration(seconds: 15));

  final _read = <String>{};
  String _filter = 'All';

  List<dynamic> get _items => data ?? const [];
  bool _isUnread(dynamic m) => !_read.contains('${m['id']}');
  int get _unread => _items.where(_isUnread).length;

  void _markRead(Iterable<dynamic> messages) {
    _read.addAll(messages.map((m) => '${m['id']}'));
    notifyListeners();
  }

  @override
  String? get summary => data == null ? null : '$_unread unread';

  // Moves above the weather while something important is unread.
  @override
  int get priority => _items.any((m) => m['important'] == true && _isUnread(m)) ? 2 : 0;

  @override
  Widget build(BuildContext context) => Panel(
      title: 'Inbox',
      icon: Icons.mail,
      note: data == null ? null : '$_unread unread',
      child: super.build(context));

  @override
  Widget buildData(BuildContext context) {
    final shown = _items.where((m) => _filter == 'All' || m['source'] == _filter).take(3);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, children: [
        for (final name in const ['All', 'Mail', 'Chat', 'Alert'])
          ChoiceChip(
            label: Text(name),
            selected: _filter == name,
            onSelected: (_) {
              _filter = name;
              notifyListeners();
            },
          ),
      ]),
      if (shown.isEmpty)
        const Padding(padding: EdgeInsets.all(16), child: Text('Nothing here right now')),
      for (final m in shown)
        Dismissible(
          key: ValueKey('${m['id']}'),
          direction: DismissDirection.startToEnd,
          // Swiping marks the message as read and keeps it in the list.
          confirmDismiss: (_) async {
            _markRead([m]);
            return false;
          },
          background: const Align(
              alignment: Alignment.centerLeft, child: Icon(Icons.done_all, color: seaTeal)),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: m['important'] == true ? taxiYellow : seaTeal,
              foregroundColor: m['important'] == true ? ink : Colors.white,
              child: Text('${m['from']}'.characters.first),
            ),
            title: Text('${m['from']}',
                style: TextStyle(fontWeight: _isUnread(m) ? FontWeight.w800 : FontWeight.w400)),
            subtitle: Text('${m['text']}', maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: Text('${m['minutesAgo']}m'),
            onTap: () => _markRead([m]),
          ),
        ),
      if (_unread > 0)
        TextButton.icon(
          icon: const Icon(Icons.done_all),
          label: const Text('Mark all as read'),
          onPressed: () => _markRead(_items),
        ),
    ]);
  }
}
