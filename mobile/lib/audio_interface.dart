import 'dart:typed_data';

// 1. The conditional exports
export 'audio_interface.dart' 
    if (dart.library.js_interop) 'audio_web.dart' 
    if (dart.library.io) 'audio_mobile.dart';

abstract class AudioPlayerInterface {
  Future<void> playBytes(Uint8List bytes);
  Future<void> pause();
  Future<void> resume();
  Future<void> seek(double progress);
  Future<void> setVolume(double volume);
  Future<void> setSpeed(double speed);
  void download(Uint8List bytes, String? url);
  
  Stream<Duration> get onPositionChanged;
  Stream<Duration> get onDurationChanged;
  Stream<void> get onPlayerComplete;
  
  void dispose();
}

// 2. This factory/method will be OVERRIDDEN by the other files
// as long as they implement the same function signature.
AudioPlayerInterface getAudioPlayer() => throw UnsupportedError('Platform not supported');