import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'audio_player_interface.dart';

class MobileAudioPlayer implements AudioPlayerInterface {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> playBytes(Uint8List bytes) async {
    await _player.stop(); // stop previous
    await _player.play(BytesSource(bytes));
  }

  @override
  Future<void> pause() async => await _player.pause();

  @override
  Future<void> resume() async => await _player.resume();

  @override
  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume);
  }

  @override
  Future<void> setSpeed(double speed) async {
    await _player.setPlaybackRate(speed);
  }

  @override
  void download(Uint8List bytes, String? filename) {
    print("Mobile download requires extra plugins like path_provider.");
  }

  @override
  void dispose() => _player.dispose();
}

AudioPlayerInterface getAudioPlayer() => MobileAudioPlayer();