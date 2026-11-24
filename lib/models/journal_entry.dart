import 'package:flutter/material.dart';

class JournalEntry {
  final String? id;
  final String title;
  final String subtitle;
  final String tag;
  final String location;
  final String body;
  final bool pinned;
  final DateTime? createdAt;
  final double? latitude;
  final double? longitude;
  final bool isPublic;
  final IconData icon;

  const JournalEntry({
    this.id,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.location,
    required this.body,
    this.pinned = false,
    this.createdAt,
    this.latitude,
    this.longitude,
    this.isPublic = false,
    this.icon = Icons.note,
  });

  JournalEntry copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? tag,
    String? location,
    String? body,
    bool? pinned,
    DateTime? createdAt,
    double? latitude,
    double? longitude,
    bool? isPublic,
    IconData? icon,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      tag: tag ?? this.tag,
      location: location ?? this.location,
      body: body ?? this.body,
      pinned: pinned ?? this.pinned,
      createdAt: createdAt ?? this.createdAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isPublic: isPublic ?? this.isPublic,
      icon: icon ?? this.icon,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'tag': tag,
      'location': location,
      'body': body,
      'pinned': pinned,
      'createdAt': createdAt?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'isPublic': isPublic,
      // icon not persisted for now
    };
  }

  factory JournalEntry.fromMap(Map<String, dynamic> map) {
    return JournalEntry(
      id: map['id'] as String?,
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      tag: map['tag'] ?? '',
      location: map['location'] ?? '',
      body: map['body'] ?? '',
      pinned: map['pinned'] == true,
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : null,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      isPublic: map['isPublic'] == true,
    );
  }
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is JournalEntry &&
      other.id == id &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.tag == tag &&
      other.location == location &&
      other.body == body &&
      other.pinned == pinned &&
      other.createdAt == createdAt &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.isPublic == isPublic;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      title.hashCode ^
      subtitle.hashCode ^
      tag.hashCode ^
      location.hashCode ^
      body.hashCode ^
      pinned.hashCode ^
      createdAt.hashCode ^
      latitude.hashCode ^
      longitude.hashCode ^
      isPublic.hashCode;
  }
}
