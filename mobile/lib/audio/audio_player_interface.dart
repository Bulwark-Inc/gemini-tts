import 'dart:typed_data';

abstract class AudioPlayerInterface {
  Future<void> playBytes(Uint8List bytes);
  Future<void> pause();
  Future<void> resume();
  Future<void> setVolume(double volume);
  Future<void> setSpeed(double speed);
  void download(Uint8List bytes, String? filename);
  void dispose();
}