import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geocoding/geocoding.dart';
import '../services/geocoding_service.dart';
import '../models/journal_entry.dart';
import '../view_models/journal_view_model.dart';

class JournalEdit extends StatefulWidget {
  final JournalEntry? entry;
  final bool readOnly;
  final String? authorName;
  const JournalEdit({super.key, this.entry, this.readOnly = false, this.authorName});

  @override
  State<JournalEdit> createState() => _JournalEditState();
}

class _JournalEditState extends State<JournalEdit> {
  late final TextEditingController _titleCtl;
  late final TextEditingController _locationCtl;
  late final TextEditingController _bodyCtl;
  late bool _isPublic;

  @override
  void initState() {
    super.initState();
    _titleCtl = TextEditingController(text: widget.entry?.title ?? 'Entry Title');
    _locationCtl = TextEditingController(text: widget.entry?.location ?? 'Your Location');
    _bodyCtl = TextEditingController(text: widget.entry?.body ?? '');
    _isPublic = widget.entry?.isPublic ?? false;

    // Try to resolve address if it looks like coordinates
    if (widget.entry != null && widget.entry!.latitude != null && widget.entry!.longitude != null) {
      _resolveAddressIfNeeded();
    }
  }

  Future<void> _resolveAddressIfNeeded() async {
    final text = _locationCtl.text;
    final isCoords = RegExp(r'^-?\d+(\.\d+)?,\s*-?\d+(\.\d+)?$').hasMatch(text);
    
    if (isCoords || text == 'Your Location') {
      try {
        final address = await GeocodingService.getAddress(
          widget.entry!.latitude!,
          widget.entry!.longitude!
        );
        
        if (address != null && mounted) {
            setState(() {
              _locationCtl.text = address;
            });
        }
      } catch (e) {
        debugPrint('Error resolving address in edit view: $e');
      }
    }
  }

  @override
  void dispose() {
    _titleCtl.dispose();
    _locationCtl.dispose();
    _bodyCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasLocation = widget.entry?.latitude != null && widget.entry?.longitude != null;
    final initialCenter = hasLocation
        ? LatLng(widget.entry!.latitude!, widget.entry!.longitude!)
        : const LatLng(37.7749, -122.4194); // Default to SF if no location

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.readOnly ? 'View Entry' : (widget.entry?.id == null ? 'New Entry' : 'Edit Entry'),
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        bottom: widget.authorName != null ? PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              'by ${widget.authorName}',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ),
        ) : null,
        actions: [
          if (!widget.readOnly)
            TextButton(
              onPressed: () async {
                final vm = context.read<JournalViewModel>();
                final navigator = Navigator.of(context);
                final title = _titleCtl.text.trim();
                final location = _locationCtl.text.trim();
                final body = _bodyCtl.text.trim();
                final newEntry = widget.entry?.copyWith(
                  title: title,
                  location: location,
                  body: body,
                  isPublic: _isPublic,
                ) ?? JournalEntry(
                  title: title,
                  subtitle: '',
                  tag: 'General',
                  location: location,
                  body: body,
                  isPublic: _isPublic,
                );

                if (widget.entry == null) {
                  await vm.addEntry(newEntry);
                } else if (widget.entry!.id == null) {
                  await vm.addEntry(newEntry);
                } else {
                  await vm.updateEntry(newEntry);
                }

                if (!mounted) return;
                navigator.pop();
              },
              child: const Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (hasLocation)
              SizedBox(
                height: 150,
                width: double.infinity,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: initialCenter,
                    initialZoom: 14.0,
                    interactionOptions: const InteractionOptions(flags: InteractiveFlag.none), // Static map
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.journal_map',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: initialCenter,
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _titleCtl,
                      readOnly: widget.readOnly,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(
                        hintText: 'Entry Title',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: TextField(
                            controller: _locationCtl,
                            readOnly: widget.readOnly,
                            style: const TextStyle(fontSize: 14, color: Colors.grey),
                            decoration: const InputDecoration(
                              hintText: 'Add Location',
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    Expanded(
                      child: TextField(
                        controller: _bodyCtl,
                        readOnly: widget.readOnly,
                        maxLines: null,
                        expands: true,
                        style: const TextStyle(fontSize: 16, height: 1.5),
                        decoration: const InputDecoration(
                          hintText: 'Write your thoughts here...',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const Divider(),
                    if (!widget.readOnly)
                      SwitchListTile(
                        title: const Text('Public to Friends'),
                        subtitle: const Text('Allow your friends to see this entry'),
                        value: _isPublic,
                        onChanged: (val) => setState(() => _isPublic = val),
                        contentPadding: EdgeInsets.zero,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
