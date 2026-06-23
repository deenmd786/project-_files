import 'package:audioplayers/audioplayers.dart';

class SoundService {
  // Create a single instance of the player
  static final AudioPlayer _player = AudioPlayer();

  // Play Correct Sound
  static Future<void> playCorrect() async {
    await _player.stop(); // Stop previous sound if any
    await _player.play(AssetSource('audio/correct.mp3'));
  }

  // Play Wrong Sound
  static Future<void> playWrong() async {
    await _player.stop();
    await _player.play(AssetSource('audio/wrong.mp3'));
  }

  // Play Result Sound (Win/Pass)
  static Future<void> playSuccess() async {
    await _player.stop();
    await _player.play(AssetSource('audio/success.mp3'));
  }

  // Play Result Sound (Fail)
  static Future<void> playFail() async {
    await _player.stop();
    await _player.play(AssetSource('audio/fail.mp3'));
  }
}