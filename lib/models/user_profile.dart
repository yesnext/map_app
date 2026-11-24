class UserProfile {
  final String uid;
  final String email;
  final String name;
  final String? avatarUrl;
  final double? lastLatitude;
  final double? lastLongitude;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.lastLatitude,
    this.lastLongitude,
  });

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email,
        'name': name,
        'avatarUrl': avatarUrl,
        'lastLatitude': lastLatitude,
        'lastLongitude': lastLongitude,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] as String,
      email: map['email'] as String,
      name: map['name'] as String,
      avatarUrl: map['avatarUrl'] as String?,
      lastLatitude: map['lastLatitude'] as double?,
      lastLongitude: map['lastLongitude'] as double?,
    );
  }
}
