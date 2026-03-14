import 'dart:typed_data';
import 'dart:html' as html;
import 'audio_player_interface.dart';

class WebAudioPlayer implements AudioPlayerInterface {
  html.AudioElement? _audioElement;
  String? _currentUrl;

  @override
  Future<void> playBytes(Uint8List bytes) async {
    // await _audioElement?.pause();

    if (_currentUrl != null) html.Url.revokeObjectUrl(_currentUrl!);

    final blob = html.Blob([bytes], 'audio/mpeg');
    _currentUrl = html.Url.createObjectUrlFromBlob(blob);

    _audioElement = html.AudioElement(_currentUrl!)..autoplay = true;
    await _audioElement!.play();
  }

  @override
  Future<void> pause() async => _audioElement?.pause();

  @override
  Future<void> resume() async => await _audioElement?.play();

  @override
  Future<void> setVolume(double volume) async {
    if (_audioElement != null) _audioElement!.volume = volume;
  }

  @override
  Future<void> setSpeed(double speed) async {
    if (_audioElement != null) _audioElement!.playbackRate = speed;
  }

  @override
  void download(Uint8List bytes, String? filename) {
    final blob = html.Blob([bytes], 'audio/mpeg');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute("download", filename ?? "tts.mp3")
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  @override
  void dispose() {
    _audioElement?.pause();
    if (_currentUrl != null) html.Url.revokeObjectUrl(_currentUrl!);
  }
}

AudioPlayerInterface getAudioPlayer() => WebAudioPlayer();