enum NoticeType {
  announcement,
  alert,
  reminder,
  info,
}

class NoticeModel {
  final String id;
  final String title;
  final String description;
  final NoticeType type;
  final DateTime timestamp;
  final String authorId;
  final String authorName;
  final String groupId;
  final bool isPinned;
  final DateTime? expiryDate;

  NoticeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.timestamp,
    required this.authorId,
    required this.authorName,
    required this.groupId,
    this.isPinned = false,
    this.expiryDate,
  });

  bool get isExpired {
    if (expiryDate == null) return false;
    return DateTime.now().isAfter(expiryDate!);
  }

  NoticeModel copyWith({
    String? id,
    String? title,
    String? description,
    NoticeType? type,
    DateTime? timestamp,
    String? authorId,
    String? authorName,
    String? groupId,
    bool? isPinned,
    DateTime? expiryDate,
  }) {
    return NoticeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      groupId: groupId ?? this.groupId,
      isPinned: isPinned ?? this.isPinned,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'type': type.name,
      'timestamp': timestamp,
      'authorId': authorId,
      'authorName': authorName,
      'groupId': groupId,
      'isPinned': isPinned,
      'expiryDate': expiryDate?.millisecondsSinceEpoch,
    };
  }

  factory NoticeModel.fromMap(Map<String, dynamic> map, String documentId) {
    return NoticeModel(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: _getNoticeTypeFromString(map['type'] ?? 'info'),
      timestamp: map['timestamp']?.toDate() ?? DateTime.now(),
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      groupId: map['groupId'] ?? '',
      isPinned: map['isPinned'] ?? false,
      expiryDate: map['expiryDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['expiryDate'])
          : null,
    );
  }

  static NoticeType _getNoticeTypeFromString(String typeStr) {
    switch (typeStr.toLowerCase()) {
      case 'announcement':
        return NoticeType.announcement;
      case 'alert':
        return NoticeType.alert;
      case 'reminder':
        return NoticeType.reminder;
      case 'info':
      default:
        return NoticeType.info;
    }
  }
}
