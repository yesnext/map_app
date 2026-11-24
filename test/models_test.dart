import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:journal_map/models/journal_entry.dart';
import 'package:journal_map/models/user_profile.dart';
import 'package:journal_map/models/friend.dart';

void main() {
  group('Model Serialization Tests', () {
    test('JournalEntry serialization', () {
      final entry = JournalEntry(
        id: '123',
        title: 'Test Entry',
        subtitle: 'Sub',
        tag: 'General',
        location: 'NYC',
        body: 'Content',
        createdAt: DateTime(2023, 1, 1),
        latitude: 40.7128,
        longitude: -74.0060,
        isPublic: true,
      );

      final map = entry.toMap();
      final fromMap = JournalEntry.fromMap(map);

      expect(fromMap.title, 'Test Entry');
      expect(fromMap.location, 'NYC');
      expect(fromMap.latitude, 40.7128);
      expect(fromMap.isPublic, true);
      // ID is typically not part of toMap if it comes from document ID, 
      // but let's check consistent fields.
      expect(fromMap.body, 'Content');
    });

    test('UserProfile serialization', () {
      final profile = UserProfile(
        uid: 'user123',
        email: 'test@example.com',
        name: 'Tester',
        avatarUrl: 'http://img.com/1.jpg',
        lastLatitude: 10.0,
        lastLongitude: 20.0,
      );

      final map = profile.toMap();
      // Simulate reading back
      final fromMap = UserProfile.fromMap(map);

      expect(fromMap.uid, 'user123'); // Note: fromMap usually expects uid inside map or passed separately? 
      // Looking at user_profile.dart: factory UserProfile.fromMap(Map<String, dynamic> map) { return UserProfile(uid: map['uid'] ...
      // Yes, it expects uid in map.
      expect(fromMap.email, 'test@example.com');
      expect(fromMap.lastLatitude, 10.0);
    });

    test('Friend serialization', () {
      final now = DateTime.now();
      final friend = Friend(
        friendUid: 'friend999',
        status: 'accepted',
        since: now,
      );

      final map = friend.toMap();
      // JSON encoding turns DateTime to string, assume map keeps it as string/dynamic for fromMap?
      // fromMap parses string.
      // If we pass the map directly from toMap (which has string), it should work.
      
      final fromMap = Friend.fromMap(map);
      
      expect(fromMap.friendUid, 'friend999');
      expect(fromMap.status, 'accepted');
      // Precision might be lost in ISO string, compare vaguely or strict?
      // toIso8601String is standard.
      expect(fromMap.since?.year, now.year);
      expect(fromMap.since?.minute, now.minute);
    });
  });
}
