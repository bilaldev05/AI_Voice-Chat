import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TTSHomePage extends StatefulWidget {
  const TTSHomePage({super.key});

  @override
  State<TTSHomePage> createState() => _TTSHomePageState();
}

class _TTSHomePageState extends State<TTSHomePage> {
  final TextEditingController _controller = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isLoading = false;

  /// Chat messages
  final List<ChatMessage> _messages = [];

  /// Fetch Text from Pollinations API (Text-to-Text)
  Future<String?> _fetchTextReply(String prompt) async {
    final url = "https://text.pollinations.ai/${Uri.encodeComponent(prompt)}";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return response.body.trim();
      } else {
        throw Exception("Text API failed: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error: $e");
      return null;
    }
  }

  /// Fetch TTS audio from Pollinations API (Text-to-Speech)
  Future<Uint8List?> _fetchAudio(String text, {String voice = "nova"}) async {
    final url =
        "https://text.pollinations.ai/${Uri.encodeComponent(text)}?model=openai-audio&voice=$voice";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        throw Exception("TTS API failed: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error: $e");
      return null;
    }
  }

  /// Send a new message and trigger AI + TTS
  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, type: MessageType.userText));
      _controller.clear();
      _isLoading = true;
    });

    // 1. Get AI text reply
    final aiText = await _fetchTextReply(text);

    if (aiText != null) {
      setState(() {
        _messages.add(ChatMessage(text: aiText, type: MessageType.aiText));
      });

      // 2. Convert AI text reply to speech
      final audioBytes = await _fetchAudio(aiText, voice: "nova");

      if (audioBytes != null) {
        setState(() {
          _messages.add(
            ChatMessage(
              text: "Voice note",
              audioBytes: audioBytes,
              type: MessageType.aiVoice,
            ),
          );
        });
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green[700],
        titleSpacing: 0,
        title: Row(
          children: const [
            CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.smart_toy, color: Colors.green),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "AI Assistant",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
                Text(
                  "online",
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];

                Widget bubble;
                switch (msg.type) {
                  case MessageType.userText:
                    bubble = Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green[600],
                        borderRadius: BorderRadius.circular(
                          16,
                        ).copyWith(bottomRight: const Radius.circular(0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 3,
                            offset: const Offset(1, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        msg.text,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    );
                    break;

                  case MessageType.aiText:
                    bubble = Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          16,
                        ).copyWith(bottomLeft: const Radius.circular(0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 3,
                            offset: const Offset(1, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        msg.text,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    );
                    break;

                  case MessageType.aiVoice:
                    bubble = Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          16,
                        ).copyWith(bottomLeft: const Radius.circular(0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 3,
                            offset: const Offset(1, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.play_arrow,
                              color: Colors.green,
                            ),
                            onPressed: () async {
                              if (msg.audioBytes != null) {
                                await _audioPlayer.play(
                                  BytesSource(msg.audioBytes!),
                                );
                              }
                            },
                          ),
                          const Text(
                            "Voice note",
                            style: TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    );
                    break;
                }

                return Align(
                  alignment: msg.type == MessageType.userText
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: msg.type == MessageType.userText
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      bubble,
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 2,
                          left: 6,
                          right: 6,
                        ),
                        child: Text(
                          "12:30 PM", // TODO: add real timestamp
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Input bar
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: "Type a message...",
                          border: InputBorder.none,
                        ),
                        minLines: 1,
                        maxLines: 5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  CircleAvatar(
                    backgroundColor: Colors.green[600],
                    child: _isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : IconButton(
                            icon: const Icon(Icons.send, color: Colors.white),
                            onPressed: _isLoading ? null : _sendMessage,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chat Message model
class ChatMessage {
  final String text;
  final Uint8List? audioBytes;
  final MessageType type;

  ChatMessage({required this.text, this.audioBytes, required this.type});
}

enum MessageType { userText, aiText, aiVoice }
