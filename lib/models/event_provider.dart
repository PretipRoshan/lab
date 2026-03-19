import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // NEW: Required for Uint8List
import '../services/api_service.dart';

class EventProvider with ChangeNotifier {
  int _duration = 0;
  double _budget = 0.0;
  int _participants = 0;
  String _theme = '';
  String _location = '';

  Uint8List? _posterBytes; // CHANGED: Now holds raw image data
  String? _suggestionsJson;
  bool _isLoading = false;

  int get duration => _duration;
  double get budget => _budget;
  int get participants => _participants;
  String get theme => _theme;
  String get location => _location;
  Uint8List? get posterBytes => _posterBytes; // CHANGED
  String? get suggestionsJson => _suggestionsJson;
  bool get isLoading => _isLoading;

  Future<void> generateEventPlan({
    required int duration,
    required double budget,
    required int participants,
    required String theme,
    required String location,
  }) async {
    _isLoading = true;
    notifyListeners();

    _duration = duration;
    _budget = budget;
    _participants = participants;
    _theme = theme;
    _location = location;

    final results = await Future.wait([
      ApiService.generateEventPoster(
        theme: _theme,
        location: _location,
        participants: _participants,
      ),
      ApiService.generateEventSuggestions(
        duration: _duration,
        budget: _budget,
        participants: _participants,
        theme: _theme,
        location: _location,
      ),
    ]);

    _posterBytes = results[0] as Uint8List?; // Saves the bytes
    _suggestionsJson = results[1] as String?; // Saves the text

    _isLoading = false;
    notifyListeners();
  }
}
