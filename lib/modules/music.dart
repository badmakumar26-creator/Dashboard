import 'dart:async';
import 'dart:typed_data';
import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:photo_manager/photo_manager.dart';
import '../core/panel.dart';
import '../core/service_module.dart';

class Song {
  const Song(this.path, this.title, this.artist, this.cover);
  final String path, title, artist;
  final Uint8List? cover;
}

/// Plays the songs saved on the phone.
class MusicModule extends ServiceModule {
  AudioPlayer? _player;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  final _cache = <String, Future<Song?>>{};
  List<AssetEntity> _songs = [];
  Song? _current;
  int _index = 0;
  int _request = 0;
  bool _loading = false;
  bool _disposed = false;
  String? _message;

  @override
  bool get docked => true;

  bool get _playing => _player?.playing ?? false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<void> _loadSongs() async {
    if (_loading) return;
    _loading = true;
    _message = null;
    notifyListeners();
    try {
      final permission = await PhotoManager.requestPermissionExtend(
        requestOption: const PermissionRequestOption(
          androidPermission: AndroidPermission(type: RequestType.audio, mediaLocation: false),
        ),
      );
      if (!permission.hasAccess) {
        _message = 'Allow access to music to see your songs';
      } else {
        final albums =
            await PhotoManager.getAssetPathList(type: RequestType.audio, onlyAll: true);
        _songs = albums.isEmpty ? [] : await albums.first.getAssetListPaged(page: 0, size: 200);
        if (_songs.isEmpty) _message = 'No songs found on this phone';
      }
    } catch (_) {
      _message = 'Could not read your music';
    }
    _loading = false;
    notifyListeners();
  }

  /// Reads the title, artist and cover from the file itself.
  Future<Song?> _read(AssetEntity asset) => _cache.putIfAbsent(asset.id, () async {
        final file = await asset.file;
        if (file == null) return null;
        var title = asset.title ?? 'Unknown song';
        var artist = 'Unknown artist';
        Uint8List? cover;
        try {
          final tags = readMetadata(file, getImage: true);
          if (tags.title?.trim().isNotEmpty ?? false) title = tags.title!;
          if (tags.artist?.trim().isNotEmpty ?? false) artist = tags.artist!;
          if (tags.pictures.isNotEmpty) cover = tags.pictures.first.bytes;
        } catch (_) {
          // Some files have no readable tags. The file name is used instead.
        }
        return Song(file.path, title, artist, cover);
      });

  AudioPlayer _createPlayer() {
    final player = AudioPlayer();
    _subscriptions.add(player.playingStream.listen((_) => notifyListeners()));
    _subscriptions.add(player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) _skip(1);
    }));
    return player;
  }

  Future<void> _play(int index) async {
    final request = ++_request;
    try {
      final song = await _read(_songs[index]);
      if (_disposed || request != _request) return;
      if (song == null) throw StateError('Missing file');
      final player = _player ??= _createPlayer();
      _index = index;
      _current = song;
      _message = null;
      notifyListeners();
      await player.setFilePath(song.path);
      if (!_disposed && request == _request) unawaited(player.play());
    } catch (_) {
      _message = 'This song could not be played';
      notifyListeners();
    }
  }

  void _toggle() {
    final player = _player;
    if (player == null) return;
    player.playing ? player.pause() : player.play();
  }

  void _skip(int step) {
    if (_songs.isNotEmpty) _play((_index + step) % _songs.length);
  }

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _player?.dispose();
    super.dispose();
  }

  Widget _controls() => Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
            tooltip: 'Previous',
            color: Colors.white,
            icon: const Icon(Icons.skip_previous),
            onPressed: () => _skip(-1)),
        IconButton(
            tooltip: _playing ? 'Pause' : 'Play',
            color: taxiYellow,
            iconSize: 36,
            icon: Icon(_playing ? Icons.pause_circle : Icons.play_circle),
            onPressed: _toggle),
        IconButton(
            tooltip: 'Next',
            color: Colors.white,
            icon: const Icon(Icons.skip_next),
            onPressed: () => _skip(1)),
      ]);

  void _openLibrary(BuildContext context) {
    if (_songs.isEmpty) _loadSongs();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: ink,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.9,
        child: ListenableBuilder(listenable: this, builder: (_, __) => _library()),
      ),
    );
  }

  Widget _library() {
    final song = _current;
    const white = TextStyle(color: Colors.white);
    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: Column(children: [
          if (song != null) ...[
            _Artwork(song.cover, size: 200),
            const SizedBox(height: 12),
            Text(song.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            Text(song.artist, style: const TextStyle(color: Colors.white70)),
            StreamBuilder<Duration>(
              stream: _player!.positionStream,
              builder: (_, snapshot) {
                final total = _player?.duration?.inMilliseconds ?? 0;
                final now = snapshot.data?.inMilliseconds ?? 0;
                return Slider(
                  activeColor: taxiYellow,
                  max: total > 0 ? total.toDouble() : 1,
                  value: total > 0 ? now.clamp(0, total).toDouble() : 0,
                  onChanged: (v) => _player?.seek(Duration(milliseconds: v.round())),
                );
              },
            ),
            _controls(),
          ],
          if (_loading)
            const Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
          if (_message != null) ...[
            Padding(padding: const EdgeInsets.all(16), child: Text(_message!, style: white)),
            FilledButton(onPressed: _loadSongs, child: const Text('Try again')),
            const TextButton(onPressed: PhotoManager.openSetting, child: Text('Open settings')),
          ],
        ]),
      ),
      SliverList.builder(
        itemCount: _songs.length,
        itemBuilder: (_, i) => FutureBuilder<Song?>(
          future: _read(_songs[i]),
          builder: (_, snapshot) {
            final item = snapshot.data;
            final selected = _current != null && i == _index;
            return ListTile(
              textColor: selected ? taxiYellow : Colors.white,
              leading: _Artwork(item?.cover),
              title: Text(item?.title ?? _songs[i].title ?? 'Unknown song',
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(item?.artist ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: selected ? const Icon(Icons.graphic_eq, color: taxiYellow) : null,
              onTap: () => _play(i),
            );
          },
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final song = _current;
    return Material(
      color: ink,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        textColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        onTap: () => _openLibrary(context),
        leading: _Artwork(song?.cover),
        title: Text(song?.title ?? 'Choose a song', maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
            song == null
                ? 'Music on this phone'
                : '${song.artist}, ${_playing ? 'playing' : 'paused'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        trailing: song == null
            ? const Icon(Icons.library_music, color: taxiYellow)
            : _controls(),
      ),
    );
  }
}

/// Shows the song's own cover, or a simple one when it has none.
class _Artwork extends StatelessWidget {
  const _Artwork(this.cover, {this.size = 48});
  final Uint8List? cover;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [seaTeal, taxiYellow])),
      child: Icon(Icons.music_note, color: Colors.white, size: size / 2),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 6),
      child: cover == null
          ? fallback
          : Image.memory(cover!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => fallback),
    );
  }
}
