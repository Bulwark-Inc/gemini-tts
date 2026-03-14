import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'audio/audio_player.dart';
import 'audio/audio_player_interface.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini TTS Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0C29),
        primaryColor: Colors.cyanAccent,
      ),
      home: const TTSPage(),
    );
  }
}

class TTSPage extends StatefulWidget {
  const TTSPage({super.key});

  @override
  State<TTSPage> createState() => _TTSPageState();
}

class _TTSPageState extends State<TTSPage> with TickerProviderStateMixin {
  final TextEditingController textController = TextEditingController();
  final TextEditingController styleController = TextEditingController(
    text: "Professional career coach, Warm, Confident, Clear articulation, Conversational tone",
  );

  // API Parameters
  String selectedAccent = "English (US)";
  String selectedVoice = "Zephyr";
  double apiSpeed = 1.0;
  double apiGain = 0.0;

  // Audio player
  late AudioPlayerInterface player;
  Uint8List? audioBytes;
  bool isLoading = false;
  bool isPlaying = false;

  double progress = 0;
  double localPlaybackSpeed = 1.0;
  double localVolume = 1.0;
  Duration duration = Duration.zero;
  Duration position = Duration.zero;

  late AnimationController glowController;

  final Map<String, String> voices = {
    "Zephyr": "Female",
    "Puck": "Male",
    "Charon": "Male",
    "Kore": "Female",
    "Fenrir": "Male",
    "Leda": "Female",
    "Orus": "Male",
    "Aoede": "Female",
    "Schedar": "Male",
    "Sulafat": "Female",
    "Achird": "Male",
    "Gacrux": "Female",
  };

  @override
  void initState() {
    super.initState();
    player = getAudioPlayer();
    glowController = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    textController.dispose();
    styleController.dispose();
    glowController.dispose();
    player.dispose();
    super.dispose();
  }

  Future<void> generateAudio() async {
    if (textController.text.trim().isEmpty) return;
    setState(() => isLoading = true);
    try {
      final response = await http.post(
        Uri.parse("http://127.0.0.1:8080/generate"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "accent": selectedAccent,
          "voice": selectedVoice,
          "speed": apiSpeed,
          "gain": apiGain,
          "style": styleController.text,
          "content": textController.text,
        }),
      );

      if (response.statusCode == 200) {
        audioBytes = response.bodyBytes;
        await player.playBytes(audioBytes!);
        setState(() => isPlaying = true);
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget _buildGlassmorphicContainer({required Widget child, double blur = 10}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E).withOpacity(0.95),
        border: Border(right: BorderSide(color: Colors.white.withOpacity(0.1))),
      ),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const DrawerHeader(
              child: Center(
                  child: Text("STUDIO CONFIG",
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyanAccent)))),
          DropdownButtonFormField<String>(
            value: selectedAccent,
            decoration: const InputDecoration(labelText: "Accent"),
            items: ["English (US)", "English (UK)", "English (India)"]
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => setState(() => selectedAccent = v!),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: selectedVoice,
            decoration: const InputDecoration(labelText: "Voice"),
            items: voices.keys
                .map((v) => DropdownMenuItem(value: v, child: Text("$v (${voices[v]})")))
                .toList(),
            onChanged: (v) => setState(() => selectedVoice = v!),
          ),
          const SizedBox(height: 30),
          Text("Gen Speed: ${apiSpeed.toStringAsFixed(2)}x",
              style: const TextStyle(fontSize: 12)),
          Slider(
              value: apiSpeed, min: 0.5, max: 2.0, onChanged: (v) => setState(() => apiSpeed = v)),
          Text("Gen Gain: ${apiGain.toStringAsFixed(1)} dB", style: const TextStyle(fontSize: 12)),
          Slider(
              value: apiGain, min: -10.0, max: 10.0, onChanged: (v) => setState(() => apiGain = v)),
          const SizedBox(height: 20),
          const Text("Style Instructions", style: TextStyle(fontSize: 12, color: Colors.grey)),
          TextField(
              controller: styleController,
              maxLines: 4,
              decoration: const InputDecoration(border: OutlineInputBorder())),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 900;
    return Scaffold(
      appBar: isMobile
          ? AppBar(
              backgroundColor: Colors.transparent, elevation: 0, title: const Text("TTS Studio"))
          : null,
      drawer: isMobile ? Drawer(child: _buildSidebar()) : null,
      body: Row(
        children: [
          if (!isMobile) _buildSidebar(),
          Expanded(
            child: Stack(
              children: [
                Positioned(
                  top: -100,
                  right: -100,
                  child: AnimatedBuilder(
                    animation: glowController,
                    builder: (context, _) => Container(
                      width: 400,
                      height: 400,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.cyanAccent.withOpacity(
                                  0.1 * glowController.value),
                              blurRadius: 100)
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      if (!isMobile)
                        const Text("🎙️ Gemini TTS Studio",
                            style:
                                TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      Expanded(
                        child: _buildGlassmorphicContainer(
                          child: TextField(
                            controller: textController,
                            maxLines: null,
                            expands: true,
                            decoration: const InputDecoration(
                                hintText: "Enter script...", border: InputBorder.none),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (isLoading)
                        const CircularProgressIndicator()
                      else
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.cyanAccent,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 40, vertical: 15),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30))),
                          onPressed: generateAudio,
                          child: const Text("GENERATE AUDIO",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      if (audioBytes != null) _buildPlaybackControls(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: _buildGlassmorphicContainer(
        blur: 20,
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                    icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle,
                        color: Colors.cyanAccent, size: 40),
                    onPressed: () async {
                      if (isPlaying) {
                        await player.pause();
                      } else {
                        await player.resume();
                      }
                      setState(() => isPlaying = !isPlaying);
                    }),
                Expanded(
                  child: Slider(
                    value: progress.clamp(0.0, 1.0),
                    onChanged: (v) {
                      // TODO: Implement seek once streams are added
                    },
                  ),
                ),
                Text("${position.inSeconds}s", style: const TextStyle(fontSize: 12)),
              ],
            ),
            const Divider(color: Colors.white10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _compactSlider(Icons.volume_up, localVolume, (v) async {
                  setState(() => localVolume = v);
                  await player.setVolume(v);
                }, 0, 1),
                _compactSlider(Icons.speed, localPlaybackSpeed, (v) async {
                  setState(() => localPlaybackSpeed = v);
                  await player.setSpeed(v);
                }, 0.5, 2.0),
                IconButton(
                    icon: const Icon(Icons.download, size: 20),
                    onPressed: () {
                      if (audioBytes != null) player.download(audioBytes!, null);
                    }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _compactSlider(
      IconData icon, double value, Function(double) onChanged, double min, double max) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        SizedBox(
          width: 80,
          child: SliderTheme(
            data: SliderTheme.of(context)
                .copyWith(trackHeight: 2, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6)),
            child: Slider(value: value, min: min, max: max, onChanged: onChanged),
          ),
        ),
      ],
    );
  }
}