import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/journal_entry.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/geocoding_service.dart';
import '../view_models/map_view_model.dart';
import 'journal_edit_view.dart';
import 'profile_view.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // Initial position (San Francisco as default)
  static const LatLng _kInitialPosition = LatLng(37.7749, -122.4194);
  final MapController _mapController = MapController();
  LatLng _currentPosition = _kInitialPosition;
  bool _isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    _loadSavedLocation();
  }

  Future<void> _loadSavedLocation() async {
    final authService = context.read<AuthService>();
    final userService = context.read<UserService>();
    final uid = authService.currentUser?.uid;

    if (uid != null) {
      final profile = await userService.getUserById(uid);
      if (profile != null && profile.lastLatitude != null && profile.lastLongitude != null) {
        setState(() {
          _currentPosition = LatLng(profile.lastLatitude!, profile.lastLongitude!);
          _isLoadingLocation = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapController.move(_currentPosition, 12.0);
        });
        debugPrint('Loaded saved location from DB: ${profile.lastLatitude}, ${profile.lastLongitude}');
        return;
      }
    }
    
    debugPrint('No saved location found in DB.');
    // If no saved location, try to get real location
    await _determinePosition();
    setState(() {
      _isLoadingLocation = false;
    });
  }

  Future<void> _saveLocation(LatLng position) async {
    final authService = context.read<AuthService>();
    final userService = context.read<UserService>();
    final uid = authService.currentUser?.uid;

    if (uid != null) {
      try {
        await userService.updateLocation(uid, position.latitude, position.longitude);
        debugPrint('Location saved to DB: ${position.latitude}, ${position.longitude}');
      } catch (e) {
        debugPrint('Error saving location to DB: $e');
      }
    }
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return;
    } 

    final position = await Geolocator.getCurrentPosition();
    final newPos = LatLng(position.latitude, position.longitude);
    setState(() {
      _currentPosition = newPos;
    });
    _mapController.move(newPos, 15.0);
    _saveLocation(newPos);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MapViewModel>();
    final allJournals = vm.allJournals;
    final myJournals = vm.myJournals;



    // Group journals by proximity (20 meters)
    final List<List<JournalEntry>> clusters = [];
    const distance = Distance();

    for (final entry in allJournals) {
      if (entry.latitude == null || entry.longitude == null) continue;
      
      bool added = false;
      for (final cluster in clusters) {
        final center = cluster.first;
        final d = distance.as(LengthUnit.Meter, 
          LatLng(center.latitude!, center.longitude!), 
          LatLng(entry.latitude!, entry.longitude!)
        );
        
        if (d <= 20) { // 20 meters threshold
          cluster.add(entry);
          added = true;
          break;
        }
      }
      
      if (!added) {
        clusters.add([entry]);
      }
    }

    final markers = clusters.map((entries) {
      final firstEntry = entries.first;
      final hasMyJournal = entries.any((e) => myJournals.contains(e));
      final count = entries.length;

      return Marker(
        point: LatLng(firstEntry.latitude!, firstEntry.longitude!),
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () {
            if (count == 1) {
              _showMarkerInfo(firstEntry, myJournals.contains(firstEntry), vm.getJournalOwnerName(firstEntry));
            } else {
              _showGroupMenu(entries, myJournals, vm);
            }
          },
          child: Stack(
            children: [
              Icon(
                Icons.location_on,
                color: hasMyJournal ? Colors.red : Colors.blue,
                size: 40,
              ),
              if (count > 1)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }).toList();

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _kInitialPosition, // This will be overridden by controller move
              initialZoom: 12.0,
              onTap: (tapPosition, point) async {
                // Show loading indicator
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (c) => const Center(child: CircularProgressIndicator()),
                );

                String locationText = '${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}';

                try {
                  final address = await GeocodingService.getAddress(point.latitude, point.longitude);
                  if (address != null) {
                    locationText = address;
                  }
                } catch (e) {
                  debugPrint('Error getting address: $e');
                }

                if (!context.mounted) return;
                Navigator.of(context).pop(); // Dismiss loading

                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => JournalEdit(
                      entry: JournalEntry(
                        title: '',
                        subtitle: '',
                        tag: 'General',
                        location: locationText,
                        body: '',
                        latitude: point.latitude,
                        longitude: point.longitude,
                      ),
                    ),
                  ),
                );
              },
              onPositionChanged: (position, hasGesture) {
                if (hasGesture && position.center != null) {
                  // Debounce or just save? For simplicity, saving on every move might be too much.
                  // But shared_preferences is fast enough for occasional moves.
                  // Ideally we save on 'onMapEvent' when event is MapEventMoveEnd.
                }
              },
              onMapEvent: (event) {
                if (event is MapEventMoveEnd && event.camera.center != null) {
                   _saveLocation(event.camera.center);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.journal_map',
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          
          if (_isLoadingLocation)
            const Center(
              child: CircularProgressIndicator(),
            ),
          
          // Profile Button
          Positioned(
            top: 12,
            right: 12,
            child: SafeArea(
              top: true,
              child: Material(
                color: const Color.fromRGBO(255, 255, 255, 0.9),
                shape: const CircleBorder(),
                elevation: 2,
                child: IconButton(
                  icon: const Icon(Icons.person, color: Colors.black),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                ),
              ),
            ),
          ),
          
          // Legend
          Positioned(
            bottom: 20,
            left: 12,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(children: const [
                      Icon(Icons.location_on, color: Colors.red, size: 16),
                      SizedBox(width: 4),
                      Text('My Journals', style: TextStyle(fontSize: 12)),
                    ]),
                    const SizedBox(height: 4),
                    Row(children: const [
                      Icon(Icons.location_on, color: Colors.blue, size: 16),
                      SizedBox(width: 4),
                      Text('Friends\' Journals', style: TextStyle(fontSize: 12)),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _determinePosition,
        child: const Icon(Icons.my_location),
      ),
    );
  }

  void _showGroupMenu(List<JournalEntry> entries, List<JournalEntry> myJournals, MapViewModel vm) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Journal Entry',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  final isMine = myJournals.contains(entry);
                  return ListTile(
                    leading: Icon(
                      Icons.location_on,
                      color: isMine ? Colors.red : Colors.blue,
                    ),
                    title: Text(entry.title.isNotEmpty ? entry.title : 'Untitled'),
                    subtitle: Text(isMine ? 'My Journal' : 'By ${vm.getJournalOwnerName(entry)}'),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showMarkerInfo(entry, isMine, vm.getJournalOwnerName(entry));
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMarkerInfo(JournalEntry entry, bool isMine, String authorName) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => JournalEdit(entry: entry, readOnly: !isMine, authorName: authorName),
      ),
    );
  }
}
