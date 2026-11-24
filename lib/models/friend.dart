class Friend {
  final String friendUid;
  final String status; // 'pending','requested','accepted'
  final DateTime? since;

  const Friend({required this.friendUid, required this.status, this.since});

  Map<String, dynamic> toMap() => {
        'friendUid': friendUid,
        'status': status,
        'since': since?.toIso8601String(),
      };

  factory Friend.fromMap(Map<String, dynamic> map) {
    return Friend(
      friendUid: map['friendUid'] ?? '',
      status: map['status'] ?? 'pending',
      since: map['since'] != null ? DateTime.parse(map['since']) : null,
    );
  }
}
