import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:async';
import 'audio_interface.dart'; // IMPORTANT: Relative import

class WebAudioPlayer implements AudioPlayerInterface {
  html.AudioElement? _audioElement;
  String? _currentUrl;

  final _posController = StreamController<Duration>.broadcast();
  final _durController = StreamController<Duration>.broadcast();
  final _compController = StreamController<void>.broadcast();

  @override
  Future<void> playBytes(Uint8List bytes) async {
    if (_currentUrl != null) html.Url.revokeObjectUrl(_currentUrl!);
    final blob = html.Blob([bytes], 'audio/mpeg');
    _currentUrl = html.Url.createObjectUrlFromBlob(blob);
    
    _audioElement = html.AudioElement(_currentUrl!);
    
    _audioElement!.onTimeUpdate.listen((_) {
      _posController.add(Duration(milliseconds: (_audioElement!.currentTime * 1000).toInt()));
      if (_audioElement!.duration > 0 && _audioElement!.duration.isFinite) {
        _durController.add(Duration(milliseconds: (_audioElement!.duration * 1000).toInt()));
      }
    });

    _audioElement!.onEnded.listen((_) => _compController.add(null));
    _audioElement!.play();
  }

  @override Future<void> pause() async => _audioElement?.pause();
  @override Future<void> resume() async => _audioElement?.play();
  @override
  Future<void> seek(double progress) async {
    if (_audioElement != null && _audioElement!.duration > 0) {
      _audioElement!.currentTime = progress * _audioElement!.duration;
    }
  }
  @override Future<void> setVolume(double volume) async => _audioElement?.volume = volume;
  @override Future<void> setSpeed(double speed) async => _audioElement?.playbackRate = speed;
  
  @override
  void download(Uint8List bytes, String? url) {
    final blob = html.Blob([bytes], 'audio/mpeg');
    final downloadUrl = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: downloadUrl)
      ..setAttribute("download", "gemini_tts.mp3")
      ..click();
    html.Url.revokeObjectUrl(downloadUrl);
  }

  @override Stream<Duration> get onPositionChanged => _posController.stream;
  @override Stream<Duration> get onDurationChanged => _durController.stream;
  @override Stream<void> get onPlayerComplete => _compController.stream;

  @override
  void dispose() {
    _audioElement?.pause();
    if (_currentUrl != null) html.Url.revokeObjectUrl(_currentUrl!);
    _posController.close();
    _durController.close();
    _compController.close();
  }
}

// THIS IS WHAT main.dart CALLS
AudioPlayerInterface getAudioPlayer() => WebAudioPlayer();