import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'audio_interface.dart'; // IMPORTANT: Relative import

class MobileAudioPlayer implements AudioPlayerInterface {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> playBytes(Uint8List bytes) async {
    await _player.play(BytesSource(bytes));
  }

  @override Future<void> pause() async => await _player.pause();
  @override Future<void> resume() async => await _player.resume();
  @override Future<void> seek(double progress) async {
    final duration = await _player.getDuration();
    if (duration != null) {
      final position = duration.inMilliseconds * progress;
      await _player.seek(Duration(milliseconds: position.toInt()));
    }
  }
  @override Future<void> setVolume(double volume) async => await _player.setVolume(volume);
  @override Future<void> setSpeed(double speed) async => await _player.setPlaybackRate(speed);
  
  @override
  void download(Uint8List bytes, String? url) {
    print("Mobile download requires extra plugins like path_provider.");
  }

  @override Stream<Duration> get onPositionChanged => _player.onPositionChanged;
  @override Stream<Duration> get onDurationChanged => _player.onDurationChanged;
  @override Stream<void> get onPlayerComplete => _player.onPlayerComplete;

  @override
  void dispose() => _player.dispose();
}

// THIS IS WHAT main.dart CALLS
AudioPlayerInterface getAudioPlayer() => MobileAudioPlayer();