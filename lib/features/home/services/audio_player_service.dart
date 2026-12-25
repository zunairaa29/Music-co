import 'dart:async';

import 'package:just_audio/just_audio.dart';

class AudioPlayerService {
  // Create the audio player.
  final AudioPlayer _player = AudioPlayer();

  // Get the current playback state.
  Stream<PlayerState> get playerStateStream =>
      _player.playerStateStream;

  // Get the current playback position.
  Stream<Duration> get positionStream =>
      _player.positionStream;

  // Get the total duration of the song.
  Stream<Duration?> get durationStream =>
      _player.durationStream;

  // Get the current position.
  Duration get currentPosition => _player.position;

  // Get the current duration.
  Duration? get currentDuration => _player.duration;

  // Check whether a song is playing.
  bool get isPlaying => _player.playing;

  // Load a song from an audio URL.
  Future<void> loadSong(String audioUrl) async {
    try {
      await _player.setUrl(audioUrl);
    } catch (error) {
      throw Exception('Unable to load the song: $error');
    }
  }

  // Start playing the loaded song.
  Future<void> play() async {
    await _player.play();
  }

  // Pause the current song.
  Future<void> pause() async {
    await _player.pause();
  }

  // Toggle between play and pause.
  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await pause();
    } else {
      await play();
    }
  }

  // Move to a particular position in the song.
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  // Stop playback.
  Future<void> stop() async {
    await _player.stop();
  }

  // Release player resources.
  Future<void> dispose() async {
    await _player.dispose();
  }
}