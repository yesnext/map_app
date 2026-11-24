import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;

class GeocodingService {
  static Future<String?> getAddress(double lat, double lng) async {
    // 1. Try Platform Geocoding (Native)
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[];
        if (p.street != null && p.street!.isNotEmpty) parts.add(p.street!);
        if (p.locality != null && p.locality!.isNotEmpty) parts.add(p.locality!);
        if (p.country != null && p.country!.isNotEmpty && parts.isEmpty) parts.add(p.country!);

        if (parts.isNotEmpty) {
          return parts.join(', ');
        }
      }
    } catch (e) {
      debugPrint('Platform geocoding failed: $e');
    }

    // 2. Fallback to OpenStreetMap Nominatim API
    try {
      final url = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1');
      
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'com.example.journal_map/1.0.0', // Required by OSM
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'];
        if (address != null) {
          final parts = <String>[];
          // Try to pick the most relevant fields
          if (address['road'] != null) parts.add(address['road']);
          else if (address['pedestrian'] != null) parts.add(address['pedestrian']);
          
          if (address['city'] != null) parts.add(address['city']);
          else if (address['town'] != null) parts.add(address['town']);
          else if (address['village'] != null) parts.add(address['village']);
          
          if (parts.isNotEmpty) {
            return parts.join(', ');
          }
          
          // Fallback to displayName if parts extraction failed but we have data
          if (data['display_name'] != null) {
             // display_name is usually long, pick first 2 parts?
             final display = data['display_name'].toString();
             final split = display.split(',');
             if (split.length > 2) {
               return '${split[0].trim()}, ${split[1].trim()}';
             }
             return display;
          }
        }
      }
    } catch (e) {
       debugPrint('OSM geocoding failed: $e');
    }
    
    return null;
  }
}
