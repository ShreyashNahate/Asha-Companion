import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:speech_to_text/speech_to_text.dart' as stt;

import 'package:flutter_tts/flutter_tts.dart';

import 'package:http/http.dart' as http;

class AshaChatbotScreen extends StatefulWidget {
  final String ashaUid;
  const AshaChatbotScreen({super.key, required this.ashaUid});

  @override
  State<AshaChatbotScreen> createState() => _AshaChatbotScreenState();
}

class _AshaChatbotScreenState extends State<AshaChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  bool _isNightMode = true;

  late stt.SpeechToText _speech;
  bool _listening = false;
  String _lastWords = '';

  final FlutterTts _flutterTts = FlutterTts();

  // Language settings
  String? _selectedLanguage;
  final Map<String, Map<String, String>> _languages = {
    'English': {
      'locale': 'en-US',
      'ttsCode': 'en-US',
      'systemPrompt':
          'You are a helpful health assistant. Respond in English with clear, concise answers.',
      'welcomeMsg':
          'Hello! I\'m your health assistant. How can I help you today?',
    },
    'Hindi': {
      'locale': 'hi-IN',
      'ttsCode': 'hi-IN',
      'systemPrompt':
          'आप एक सहायक स्वास्थ्य सहायक हैं। हिंदी में स्पष्ट और संक्षिप्त उत्तर दें।',
      'welcomeMsg':
          'नमस्ते! मैं आपका स्वास्थ्य सहायक हूं। मैं आपकी कैसे मदद कर सकता हूं?',
    },
    'Marathi': {
      'locale': 'mr-IN',
      'ttsCode': 'mr-IN',
      'systemPrompt':
          'तुम्ही एक सहाय्यक आरोग्य सहाय्यक आहात. मराठीत स्पष्ट आणि संक्षिप्त उत्तरे द्या.',
      'welcomeMsg':
          'नमस्कार! मी तुमचा आरोग्य सहाय्यक आहे. मी तुम्हाला कशी मदत करू शकतो?',
    },
    'Hinglish': {
      'locale': 'en-IN',
      'ttsCode': 'en-IN',
      'systemPrompt':
          'You are a helpful health assistant. Respond in Hinglish (mix of Hindi and English) with clear, concise answers. Use Roman script for Hindi words.',
      'welcomeMsg':
          'Hello! Main aapka health assistant hoon. Main aapki kaise madad kar sakta hoon?',
    },
  };

  // Qwen API
  final String _apiKey = "";
  final String _apiUrl = "https://api.groq.com/openai/v1/chat/completions";

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
    // Show language selection dialog when chat opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showLanguageSelectionDialog();
    });
  }

  Future<void> _initSpeech() async {
    bool available = await _speech.initialize();
    if (!available) print("Speech recognition not available");
  }

  void _showLanguageSelectionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Language / भाषा चुनें'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _languages.keys.map((language) {
              return ListTile(
                title: Text(language, style: const TextStyle(fontSize: 18)),
                onTap: () {
                  _setLanguage(language);
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _setLanguage(String language) {
    setState(() {
      _selectedLanguage = language;
      _messages.clear();
      // Add welcome message in selected language
      _messages.add({
        "role": "assistant",
        "content": _languages[language]!['welcomeMsg']!,
      });
    });
    // Speak welcome message
    _speak(_languages[language]!['welcomeMsg']!);
  }

  void _changeLanguage() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Change Language / भाषा बदलें'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _languages.keys.map((language) {
              bool isSelected = language == _selectedLanguage;
              return ListTile(
                title: Text(
                  language,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected ? Colors.teal : null,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check, color: Colors.teal)
                    : null,
                onTap: () {
                  _setLanguage(language);
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _toggleTheme() {
    setState(() => _isNightMode = !_isNightMode);
  }

  void _startListening() async {
    if (_selectedLanguage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a language first')),
      );
      return;
    }

    bool available = await _speech.initialize();
    if (!available) return;

    setState(() => _listening = true);

    String localeId = _languages[_selectedLanguage]!['locale']!;

    _speech.listen(
      onResult: (val) {
        setState(() {
          _lastWords = val.recognizedWords;
          _controller.text = _lastWords;
        });

        if (val.finalResult) {
          _speech.stop();
          setState(() => _listening = false);
          _sendMessage(_lastWords);
        }
      },
      localeId: localeId,
    );
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    if (_selectedLanguage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a language first')),
      );
      return;
    }

    setState(() {
      _messages.add({"role": "user", "content": text});
      _isLoading = true;
      _messages.add({"role": "assistant", "content": ""}); // placeholder
    });
    _controller.clear();

    try {
      final request = http.Request("POST", Uri.parse(_apiUrl));
      request.headers.addAll({
        "Content-Type": "application/json",
        "Authorization": "Bearer $_apiKey",
      });

      // Build conversation history for better context
      List<Map<String, String>> conversationHistory = [];
      conversationHistory.add({
        "role": "system",
        "content": _languages[_selectedLanguage]!['systemPrompt']!,
      });

      // Add recent messages (last 5 exchanges)
      int startIndex = _messages.length > 11 ? _messages.length - 11 : 0;
      for (int i = startIndex; i < _messages.length - 1; i++) {
        if (_messages[i]['content']!.isNotEmpty) {
          conversationHistory.add({
            "role": _messages[i]['role']!,
            "content": _messages[i]['content']!,
          });
        }
      }

      conversationHistory.add({"role": "user", "content": text});

      request.body = jsonEncode({
        "model": "llama-3.3-70b-versatile",
        "messages": conversationHistory,
        "temperature": 0.7,
        "max_tokens": 1024,
        "top_p": 1,
        "stream": true,
      });

      final streamedResponse = await request.send();
      String botReply = "";
      String buffer = "";

      // Listen to the stream and parse SSE format
      await for (String chunk in streamedResponse.stream.transform(
        utf8.decoder,
      )) {
        buffer += chunk;

        List<String> lines = buffer.split('\n');
        buffer = lines.removeLast();

        for (String line in lines) {
          line = line.trim();

          if (line.isEmpty || line.startsWith(':')) continue;
          if (line == 'data: [DONE]') continue;

          if (line.startsWith('data: ')) {
            String jsonStr = line.substring(6);
            try {
              Map<String, dynamic> data = jsonDecode(jsonStr);

              if (data['choices'] != null && data['choices'].isNotEmpty) {
                var delta = data['choices'][0]['delta'];
                if (delta != null && delta['content'] != null) {
                  String content = delta['content'];
                  botReply += content;

                  String cleanReply = _cleanResponse(botReply);

                  setState(() {
                    _messages[_messages.length - 1]["content"] = cleanReply;
                  });
                }
              }
            } catch (e) {
              print("Error parsing JSON: $e");
            }
          }
        }
      }

      String finalReply = _cleanResponse(botReply);
      setState(() {
        _messages[_messages.length - 1]["content"] = finalReply;
        _isLoading = false;
      });

      if (finalReply.isNotEmpty) {
        _speak(finalReply);
      }
    } catch (e) {
      setState(() {
        _messages[_messages.length -
            1]["content"] = _selectedLanguage == 'English'
            ? "Sorry, I couldn't connect. Please try again."
            : _selectedLanguage == 'Hindi'
            ? "क्षमा करें, मैं कनेक्ट नहीं हो सका। कृपया पुनः प्रयास करें।"
            : _selectedLanguage == 'Marathi'
            ? "क्षमस्व, मी कनेक्ट होऊ शकलो नाही. कृपया पुन्हा प्रयत्न करा."
            : "Sorry, connect nahi ho saka. Please phir se try karein.";
        _isLoading = false;
      });
      print("Error: $e");
    }
  }

  String _cleanResponse(String text) {
    text = text.replaceAll(RegExp(r'<think>.*?</think>', dotAll: true), '');
    text = text.replaceAll(RegExp(r'<\/?think>'), '');
    text = text.trim();
    text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    text = text.replaceAll(RegExp(r'\*\*(.+?)\*\*'), r','); // Bold **text**
    text = text.replaceAll(RegExp(r'\*(.+?)\*'), r','); // Italic *text*
    text = text.replaceAll(RegExp(r'__(.+?)__'), r','); // Bold __text__
    text = text.replaceAll(RegExp(r'_(.+?)_'), r','); // Italic _text_
    text = text.replaceAll(RegExp(r'~~(.+?)~~'), r','); // Strikethrough
    text = text.replaceAll(RegExp(r'`(.+?)`'), r','); // Inline code
    text = text.replaceAll(
      RegExp(r'```.*?```', dotAll: true),
      '',
    ); // Code blocks
    text = text.replaceAll(RegExp(r'^#+\s+', multiLine: true), ''); // Headers
    text = text.replaceAll(
      RegExp(r'^\*\s+', multiLine: true),
      '',
    ); // Bullet points
    text = text.replaceAll(
      RegExp(r'^\-\s+', multiLine: true),
      '',
    ); // Bullet points
    text = text.replaceAll(
      RegExp(r'^\d+\.\s+', multiLine: true),
      '',
    ); // Numbered lists
    text = text.replaceAll(
      RegExp(r'\[(.+?)\]\(.+?\)'),
      r'$1',
    ); // Links [text](url)

    // Clean up extra whitespace
    text = text.trim();
    text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    text = text.replaceAll(
      RegExp(r'\s+'),
      ' ',
    ); // Multiple spaces to single space

    return text;
  }

  Future<void> _speak(String text) async {
    if (_selectedLanguage != null) {
      String ttsCode = _languages[_selectedLanguage]!['ttsCode']!;
      await _flutterTts.setLanguage(ttsCode);
      await _flutterTts.speak(text);
    }
  }

  Widget _buildMessageBubble(
    Map<String, String> msg,
    Map<String, dynamic> theme,
  ) {
    final isUser = msg["role"] == "user";
    final content = msg["content"] ?? "";

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? theme['userChatColor'] : theme['botChatColor'],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser
                ? const Radius.circular(16)
                : const Radius.circular(0),
            bottomRight: isUser
                ? const Radius.circular(0)
                : const Radius.circular(16),
          ),
        ),
        child: Text(
          content,
          style: TextStyle(
            color: isUser
                ? theme['userChatTextColor']
                : theme['botChatTextColor'],
            fontSize: 16,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = _isNightMode
        ? {
            'scaffoldBgColor': Colors.black,
            'appBarColor': Colors.teal.shade800,
            'userChatColor': Colors.teal.shade700,
            'userChatTextColor': Colors.white,
            'botChatColor': Colors.grey.shade900,
            'botChatTextColor': Colors.white,
            'inputFillColor': Colors.grey.shade900,
            'sendButtonColor': Colors.teal,
            'textColor': Colors.white,
          }
        : {
            'scaffoldBgColor': Colors.white,
            'appBarColor': Colors.teal,
            'userChatColor': Colors.teal,
            'userChatTextColor': Colors.white,
            'botChatColor': Colors.grey.shade200,
            'botChatTextColor': Colors.black,
            'inputFillColor': Colors.grey.shade200,
            'sendButtonColor': Colors.teal,
            'textColor': Colors.black,
          };

    return Scaffold(
      backgroundColor: theme['scaffoldBgColor'],
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("ASHA Health Chatbot"),
            if (_selectedLanguage != null)
              Text(_selectedLanguage!, style: const TextStyle(fontSize: 12)),
          ],
        ),
        backgroundColor: theme['appBarColor'],
        actions: [
          if (_selectedLanguage != null)
            IconButton(
              icon: const Icon(Icons.language),
              onPressed: _changeLanguage,
              tooltip: 'Change Language',
            ),
          IconButton(
            icon: Icon(_isNightMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: _toggleTheme,
            tooltip: 'Toggle Theme',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Text(
                      _selectedLanguage == null
                          ? "Please select a language"
                          : _selectedLanguage == 'English'
                          ? "Start a conversation!"
                          : _selectedLanguage == 'Hindi'
                          ? "बातचीत शुरू करें!"
                          : _selectedLanguage == 'Marathi'
                          ? "संभाषण सुरू करा!"
                          : "Conversation shuru karein!",
                      style: TextStyle(color: theme['textColor'], fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: _messages.length,
                    itemBuilder: (ctx, i) =>
                        _buildMessageBubble(_messages[i], theme),
                  ),
          ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme['sendButtonColor'],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _selectedLanguage == 'English'
                        ? "Bot is typing..."
                        : _selectedLanguage == 'Hindi'
                        ? "बॉट टाइप कर रहा है..."
                        : _selectedLanguage == 'Marathi'
                        ? "बॉट टाइप करत आहे..."
                        : "Bot type kar raha hai...",
                    style: TextStyle(color: theme['textColor']),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: theme['inputFillColor'],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: _selectedLanguage == null
                          ? "Select language first..."
                          : _selectedLanguage == 'English'
                          ? "Type a message..."
                          : _selectedLanguage == 'Hindi'
                          ? "संदेश टाइप करें..."
                          : _selectedLanguage == 'Marathi'
                          ? "संदेश टाइप करा..."
                          : "Message type karein...",
                      border: InputBorder.none,
                    ),
                    style: TextStyle(color: theme['botChatTextColor']),
                    onSubmitted: (text) => _sendMessage(text),
                    enabled: _selectedLanguage != null,
                  ),
                ),
                IconButton(
                  icon: Icon(_listening ? Icons.mic_off : Icons.mic),
                  onPressed: (_listening || _selectedLanguage == null)
                      ? null
                      : _startListening,
                  color: theme['sendButtonColor'],
                  tooltip: 'Voice Input',
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: (_isLoading || _selectedLanguage == null)
                      ? null
                      : () => _sendMessage(_controller.text),
                  color: theme['sendButtonColor'],
                  tooltip: 'Send',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _speech.stop();
    _flutterTts.stop();
    super.dispose();
  }
}
