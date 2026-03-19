import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/event_provider.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Controllers to capture user input
  final _durationController = TextEditingController();
  final _budgetController = TextEditingController();
  final _participantsController = TextEditingController();

  // Variables for dropdowns
  String? _selectedTheme;
  String? _selectedLocation;

  final List<String> _themes = [
    'Tech Talk',
    'Gaming Night',
    'Charity Event',
    'Music Fest',
  ];
  final List<String> _locations = [
    'Hall',
    'Classroom',
    'Outdoor Area',
    'Auditorium',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Event Planner AI'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Configure Event Parameters',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),

              // Event Duration (hours)
              TextField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Event Duration (hours)',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),

              // Event Budget (RM)
              TextField(
                controller: _budgetController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Event Budget (RM)',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),

              // Expected Number of Participants
              TextField(
                controller: _participantsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Expected Number of Participants',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),

              // Event Theme Dropdown
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Event Theme',
                  border: OutlineInputBorder(),
                ),
                initialValue: _selectedTheme,
                items: _themes
                    .map(
                      (theme) =>
                          DropdownMenuItem(value: theme, child: Text(theme)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _selectedTheme = value),
              ),
              SizedBox(height: 16),

              // Event Location Dropdown
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Event Location',
                  border: OutlineInputBorder(),
                ),
                initialValue: _selectedLocation,
                items: _locations
                    .map(
                      (loc) => DropdownMenuItem(value: loc, child: Text(loc)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _selectedLocation = value),
              ),
              SizedBox(height: 32),

              // Listen to the provider to check if it's loading
              Consumer<EventProvider>(
                builder: (context, provider, child) {
                  return provider.isLoading
                      ? const Center(
                          child: CircularProgressIndicator(),
                        ) // Show loading spinner
                      : ElevatedButton(
                          onPressed: () async {
                            // 1. Validation
                            if (_durationController.text.isEmpty ||
                                _budgetController.text.isEmpty ||
                                _participantsController.text.isEmpty ||
                                _selectedTheme == null ||
                                _selectedLocation == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please fill in all fields!'),
                                ),
                              );
                              return;
                            }

                            // 2. Call the upgraded AI method
                            await Provider.of<EventProvider>(
                              context,
                              listen: false,
                            ).generateEventPlan(
                              duration: int.parse(_durationController.text),
                              budget: double.parse(_budgetController.text),
                              participants: int.parse(
                                _participantsController.text,
                              ),
                              theme: _selectedTheme!,
                              location: _selectedLocation!,
                            );

                            // 3. Navigate to the Result Screen
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ResultScreen(),
                              ),
                            );
                          },
                          child: const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Text(
                              'Generate AI Event Plan',
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                        );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
