import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

/// Service for Text-to-Speech
class TTSService {
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> speak(String text, {String voice = "alloy"}) async {
    final url =
        "https://text.pollinations.ai/${Uri.encodeComponent(text)}?model=openai-audio&voice=$voice";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        Uint8List audioBytes = response.bodyBytes;

        // Play audio directly from memory
        await _audioPlayer.play(BytesSource(audioBytes));
      } else {
        throw Exception("TTS API failed: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("TTS Error: $e");
    }
  }
}

/// Service for Text-to-Text
class TextService {
  Future<String?> fetchText(String prompt) async {
    final url = "https://text.pollinations.ai/${Uri.encodeComponent(prompt)}";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return response.body.trim(); // plain text
      } else {
        throw Exception("Text API failed: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Text API Error: $e");
      return null;
    }
  }
}
