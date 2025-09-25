import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ToxicityPage extends StatefulWidget {
  const ToxicityPage({Key? key}) : super(key: key);

  @override
  State<ToxicityPage> createState() => _ToxicityPageState();
}

class _ToxicityPageState extends State<ToxicityPage> {
  final TextEditingController _controller = TextEditingController();
  String _displayedText = "";

  Future<bool> containsHateSpeech(BuildContext context, String input) async {
    final response = await http.post(
      Uri.parse("http://192.168.1.69:8000/predict"), // use 10.0.2.2 for emulator
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'text': input}),
    );

    try {
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result != null && result['toxicity_scores'] != null) {
          final scores = result['toxicity_scores'];
          final toxicScore = scores['toxic'] ?? 0.0;


          final isHate = toxicScore > 0.7;

          if (isHate && context.mounted) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("Toxic Content Detected"),
                content: const Text("Please avoid using hateful or toxic language."),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text("OK"),
                  ),
                ],
              ),
            );
          }

          return isHate;
        } else {
          print("Unexpected response structure: $result");
          return false;
        }
      } else {
        print("Error: ${response.statusCode} -> ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error parsing response: $e");
      return false;
    }
  }

  void _handleSubmit() async {
    final input = _controller.text.trim();
    if (input.isEmpty) return;

    final isToxic = await containsHateSpeech(context, input);

    if (!isToxic) {
      setState(() {
        _displayedText = input;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Toxicity Check")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Enter your text",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _handleSubmit,
              child: const Text("Submit"),
            ),
            const SizedBox(height: 20),
            Text(
              _displayedText.isNotEmpty ? "Your text: $_displayedText" : "No text submitted yet",
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
