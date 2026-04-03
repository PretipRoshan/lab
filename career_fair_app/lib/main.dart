import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const CareerFairApp());
}

class CareerFairApp extends StatelessWidget {
  const CareerFairApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Career Fair Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Position? _currentPosition;
  String _currentAddress = "Locating..."; 
  int _totalPoints = 0;                   
  bool _isAtFair = false;
  List<String> _participationHistory = [];                 
  
  final String _fairName = "Southern Tech Career Expo";
  final int _fairPoints = 50;
  final LatLng _fairLocation = const LatLng(1.5350, 103.7121); 

  @override
  void initState() {
    super.initState();
    _loadData();
    _determinePosition(); 
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _totalPoints = prefs.getInt('totalPoints') ?? 0;
      _participationHistory = prefs.getStringList('history') ?? [];
    });
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() { _currentAddress = "Location services disabled."; });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() { _currentAddress = "Location permissions denied."; });
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      setState(() { _currentAddress = "Permissions permanently denied."; });
      return;
    } 

    setState(() { _currentAddress = "Fetching GPS data..."; });
    
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    double distanceInMeters = Geolocator.distanceBetween(
      position.latitude, position.longitude,
      _fairLocation.latitude, _fairLocation.longitude,
    );

    setState(() {
      _currentPosition = position;
      _isAtFair = distanceInMeters <= 500.0; 
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude, position.longitude);
      Placemark place = placemarks[0];
      
      setState(() {
        _currentAddress = "${place.street}, ${place.locality}"; 
      });
    } catch (e) {
      setState(() { 
        _currentAddress = "GPS Found (Address lookup failed)"; 
      });
    }
  }

  Future<void> _joinFair() async {
    final prefs = await SharedPreferences.getInstance();
    
    String timestamp = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
    String record = "$_fairName | +$_fairPoints pts | $timestamp";

    setState(() {
      _totalPoints += _fairPoints;
      _participationHistory.add(record);
    });

    await prefs.setInt('totalPoints', _totalPoints);
    await prefs.setStringList('history', _participationHistory);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Successfully joined! Points added.')),
      );
    }
  }

  void _showHistory() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Participation History"),
          content: SizedBox(
            width: double.maxFinite,
            child: _participationHistory.isEmpty 
              ? const Text("No fairs attended yet.")
              : ListView.builder(
              shrinkWrap: true,
              itemCount: _participationHistory.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(_participationHistory[index], style: const TextStyle(fontSize: 14)),
                );
              }
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text("Close")
            )
          ],
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Fair Tracker'),
        backgroundColor: Colors.blueAccent,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: Text(
                'Total Points: $_totalPoints',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2, 
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _fairLocation, 
                initialZoom: 14.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.career_fair_app',
                ),
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: _fairLocation,
                      color: Colors.blue.withOpacity(0.2), 
                      borderColor: Colors.blue,            
                      borderStrokeWidth: 2,
                      radius: 500,                         
                      useRadiusInMeter: true,              
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _fairLocation,
                      width: 50,
                      height: 50,
                      child: const Icon(Icons.flag, color: Colors.red, size: 40),
                    ),
                    if (_currentPosition != null)
                      Marker(
                        point: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                        width: 50,
                        height: 50,
                        child: const Icon(Icons.person_pin_circle, color: Colors.green, size: 40),
                      ),
                  ],
                ),
              ],
            ),
          ),
          
          Expanded(
            flex: 1, 
            child: Container(
              padding: const EdgeInsets.all(20.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    '📍 Location: $_currentAddress',
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                  const Divider(),
                  
                  Text(
                    _fairName,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Reward: $_fairPoints Points',
                    style: TextStyle(fontSize: 16, color: Colors.blue[700], fontWeight: FontWeight.w600),
                  ),
                  
                  const SizedBox(height: 10),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _isAtFair ? Colors.green[100] : Colors.red[100],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _isAtFair ? 'Status: At Fair' : 'Status: Not At Fair',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _isAtFair ? Colors.green[800] : Colors.red[800],
                          ),
                        ),
                      ),
                      
                      Column(
                        children: [
                          ElevatedButton(
                            // Button logic: disabled if _isAtFair is false
                            onPressed: _isAtFair ? _joinFair : null, 
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green, // Color when enabled
                              disabledBackgroundColor: Colors.red, // Custom Color when disabled
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                            child: const Text('Join Fair', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          TextButton(
                            onPressed: _showHistory,
                            child: const Text('View History'),
                          )
                        ],
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}