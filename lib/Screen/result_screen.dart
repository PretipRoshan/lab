import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import '../models/event_provider.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  Widget buildList(List items) {
    if (items.isEmpty)
      return const Text("No items generated.", style: TextStyle(fontSize: 16));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Text(
                "• " + item.toString(),
                style: const TextStyle(fontSize: 16),
              ),
            ),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EventProvider>(context);

    // BULLETPROOF JSON PARSING
    Map<String, dynamic> decoded = {};
    String rawTextFallback = "";

    if (provider.suggestionsJson != null &&
        provider.suggestionsJson!.isNotEmpty) {
      try {
        decoded = jsonDecode(provider.suggestionsJson!);
      } catch (e) {
        print("JSON Decode Error: $e");
        // If the AI didn't use JSON, we catch the raw text to display it safely
        rawTextFallback = provider.suggestionsJson!;
      }
    }

    // Safely extract lists (This strictly prevents the Null subtype crash!)
    final String title = decoded['eventTitle'] ?? 'Your AI Event Plan';
    final List schedule = (decoded['schedule'] is List)
        ? decoded['schedule']
        : [];
    final List budget = (decoded['budgetBreakdown'] is List)
        ? decoded['budgetBreakdown']
        : [];
    final String tips = decoded['tips'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Event Plan Result'),
        backgroundColor: Colors.deepPurple,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- TASK 2: POSTER ---
                    if (provider.posterBytes != null)
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            provider.posterBytes!,
                            height: 350,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image, size: 50),
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),

                    // --- TASK 3: TEXT ---
                    // If JSON failed, just show the raw paragraph the AI wrote
                    if (rawTextFallback.isNotEmpty) ...[
                      const Text(
                        'AI Suggestions:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        rawTextFallback,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ]
                    // If JSON succeeded, show the nice lists from your lecturer's code
                    else ...[
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Event Schedule:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      buildList(schedule),
                      const SizedBox(height: 16),

                      const Text(
                        'Budget Breakdown:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      buildList(budget),
                      const SizedBox(height: 16),

                      if (tips.isNotEmpty) ...[
                        const Text(
                          'Pro Tip:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          tips,
                          style: const TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
