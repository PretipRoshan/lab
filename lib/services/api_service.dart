import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;


class ApiService {
  // 1. HUGGING FACE TOKEN GOES HERE (This makes the Image work!)
  static const hfToken = '';

  // --- Task 2: AI Image Generation (Hugging Face / Stability AI) ---
  static Future<Uint8List?> generateEventPoster({
    required String theme,
    required String location,
    required int participants,
  }) async {
    try {
      String prompt =
          "A high quality, professional event poster for a $theme taking place at a $location. Expecting $participants people. Vibrant, no text, stunning visual.";
      const apiUrl =
          'https://router.huggingface.co/hf-inference/models/stabilityai/stable-diffusion-xl-base-1.0';

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $hfToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'inputs': prompt}),
      );

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        print('Image Error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Image Exception: $e');
      return null;
    }
  }

  // --- Task 3: Text AI Logic Integration (Using Groq API for Stability) ---
  static Future<String?> generateEventSuggestions({
    required int duration,
    required double budget,
    required int participants,
    required String theme,
    required String location,
  }) async {
    try {
      // 👉 PUT YOUR GROQ API KEY HERE
      const groqApiKey =
          '';

      final prompt =
          '''
      You are a JSON-only API. Generate an event plan and return ONLY a valid JSON object matching this structure:
      {
        "eventTitle": "Creative Title Here",
        "schedule": ["09:00 AM - Registration", "10:00 AM - Opening"],
        "budgetBreakdown": ["Venue: RM 500", "Food: RM 300"],
        "tips": "One useful tip for the organizer"
      }
      Event Details: Theme is $theme, Location is $location, Duration is $duration hours, Budget is RM $budget, Participants: $participants.
      ''';

      final response = await http
          .post(
            Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
            headers: {
              "Authorization": "Bearer $groqApiKey",
              "Content-Type": "application/json",
            },
            body: jsonEncode({
              "model": "llama-3.1-8b-instant",
              "messages": [
                {"role": "user", "content": prompt},
              ],
              // This forces the AI to output JSON format!
              "response_format": {"type": "json_object"},
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["choices"] == null || data["choices"].isEmpty) {
          return null;
        }

        // Extract the text from Groq's response structure
        String generatedText = data["choices"][0]["message"]["content"];
        return generatedText;
      } else {
        print("Groq API Error: ${response.statusCode} - ${response.body}");
        return null;
      }
    } catch (e) {
      print("Groq Exception: $e");
      return null;
    }
  }
}
