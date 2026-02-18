import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class ArticulationExercisesScreen extends StatefulWidget {
  const ArticulationExercisesScreen({super.key});

  @override
  State<ArticulationExercisesScreen> createState() =>
      _ArticulationExercisesScreenState();
}

class _ArticulationExercisesScreenState
    extends State<ArticulationExercisesScreen> {
  final List<bool> _completed = List.generate(5, (_) => false);
  final AudioPlayer _player = AudioPlayer();

  int? _currentPlayingIndex;
  bool _isPlaying = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Articulation Exercises"),
        centerTitle: true,
        foregroundColor: Colors.white,
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2A52BE), Color(0xFF4F7CFF)],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _exercise(
            index: 0,
            title: "Lip Exercise",
            desc: "Smile widely, hold for 5 seconds.",
            img: "assets/articulation/lips.png",
            audio: "audio/lips_instruction.mp3",
          ),
          _exercise(
            index: 1,
            title: "Tongue Exercise",
            desc: "Move tongue left and right slowly.",
            img: "assets/articulation/tongue.png",
            audio: "audio/tongue_instruction.mp3",
          ),
          _exercise(
            index: 2,
            title: "Sound Practice",
            desc: "Repeat clearly: Ba, Pa, Ma.",
            img: "assets/articulation/sounds.png",
            audio: "audio/ba_pa_ma.mp3",
          ),
          _exercise(
            index: 3,
            title: "Word Practice",
            desc: "Practice: Ball, Cat, Sun.",
            img: "assets/articulation/words.png",
            audio: "audio/words_practice.mp3",
          ),
          _exercise(
            index: 4,
            title: "Sentence Practice",
            desc: "Say: I like to speak clearly.",
            img: "assets/articulation/sentence.png",
            audio: "audio/sentence_practice.mp3",
          ),
        ],
      ),
    );
  }

  Widget _exercise({
    required int index,
    required String title,
    required String desc,
    required String img,
    required String audio,
  }) {
    final bool isThisPlaying = _currentPlayingIndex == index && _isPlaying;

    return Card(
      elevation: 6,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2A52BE),
                    ),
                  ),
                ),
                if (_completed[index])
                  const Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
            const SizedBox(height: 8),
            Text(desc, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(img, height: 150, fit: BoxFit.cover),
            ),
            const SizedBox(height: 12),

            /// 🔊 PLAY / PAUSE BUTTON
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(
                    isThisPlaying
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_fill,
                    size: 36,
                    color: const Color(0xFF2A52BE),
                  ),
                  onPressed: () async {
                    if (isThisPlaying) {
                      await _player.pause();
                      setState(() => _isPlaying = false);
                    } else {
                      await _player.stop();
                      await _player.play(AssetSource(audio));
                      setState(() {
                        _currentPlayingIndex = index;
                        _isPlaying = true;
                      });

                      _player.onPlayerComplete.listen((_) {
                        setState(() {
                          _isPlaying = false;
                          _currentPlayingIndex = null;
                        });
                      });
                    }
                  },
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() => _completed[index] = true);
                  },
                  child: const Text("Done"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
