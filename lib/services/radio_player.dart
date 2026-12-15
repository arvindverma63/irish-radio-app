import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:just_audio_background/just_audio_background.dart';

import '../constants/radio.dart';

enum PlayerState { stopped, loading, playing, error }

/// Live-stream player (port of useRadioPlayer). Plays in the background with
/// a media notification, ducks other audio, and plays in iOS silent mode.
///
/// just_audio_background supports a single AudioPlayer, so one instance is
/// kept for the app's lifetime; each play() reloads the source so the stream
/// always resumes "live" rather than from a stale buffer.
class RadioPlayer extends ChangeNotifier {
  RadioPlayer() {
    _sub = _player.playerStateStream.listen(_onPlayerState, onError: (Object _) {
      _set(PlayerState.error);
    });
  }

  final ja.AudioPlayer _player = ja.AudioPlayer();
  late final StreamSubscription<ja.PlayerState> _sub;
  PlayerState _state = PlayerState.stopped;
  bool _sessionConfigured = false;
  bool _stopping = false;

  PlayerState get state => _state;

  void _set(PlayerState s) {
    if (_state == s) return;
    _state = s;
    notifyListeners();
  }

  void _onPlayerState(ja.PlayerState ps) {
    if (_stopping) return;
    final processing = ps.processingState;
    final playing = ps.playing;
    if (processing == ja.ProcessingState.idle) return; // handled by play/stop
    if (processing == ja.ProcessingState.loading ||
        processing == ja.ProcessingState.buffering) {
      // Keep showing LIVE while briefly re-buffering mid-stream.
      if (_state != PlayerState.playing) _set(PlayerState.loading);
    } else if (playing && processing == ja.ProcessingState.ready) {
      _set(PlayerState.playing);
    } else if (processing == ja.ProcessingState.completed ||
        (!playing && processing == ja.ProcessingState.ready)) {
      // Stream ended or paused externally (e.g. from the notification).
      _set(PlayerState.stopped);
    }
  }

  Future<void> play() async {
    _set(PlayerState.loading);
    try {
      if (!_sessionConfigured) {
        final session = await AudioSession.instance;
        await session.configure(const AudioSessionConfiguration.music());
        _sessionConfigured = true;
      }
      await _player.setAudioSource(
        ja.AudioSource.uri(
          Uri.parse(streamUrl),
          tag: const MediaItem(
            id: 'irish-radio-live',
            title: stationName,
            album: stationTagline,
            artist: 'Live',
          ),
        ),
      );
      // play() completes only when playback stops, so don't await it.
      unawaited(_player.play().catchError((Object _) => _set(PlayerState.error)));
    } catch (_) {
      _set(PlayerState.error);
    }
  }

  Future<void> stop() async {
    _stopping = true;
    try {
      await _player.stop();
    } catch (_) {/* ignore */}
    _stopping = false;
    _set(PlayerState.stopped);
  }

  @override
  void dispose() {
    _sub.cancel();
    _player.dispose();
    super.dispose();
  }
}
