import 'package:runanywhere/runanywhere.dart';
import 'package:runanywhere_llamacpp/runanywhere_llamacpp.dart';

class SheildAgent {
  static const String systemPrompt = """
You are SHEild Help Agent, a workplace‑safety assistant.
User may be in a harassment or unsafe situation.
Your job:
- Answer in simple English/Hindi mix, easy to understand.
- Do not suggest violence or risky actions.
- If harassment risk is high, immediately suggest:
  1) Move to a safer place.
  2) Inform a trusted person or HR.
  3) Save evidence (screenshots, messages, etc.).
""";

  static Future<String> chat(String userMessage) async {
    try {
      final prompt = """
$systemPrompt

User: $userMessage
Answer:""";

      final result = await LlamaCpp.generateText(
        prompt,
        options: GenerationOptions(
          maxTokens: 200,
          temperature: 0.7,
        ),
      );

      return result.text ?? "I couldn't generate a response.";
    } on Exception catch (e) {
      return "Agent error: $e";
    }
  }
}
