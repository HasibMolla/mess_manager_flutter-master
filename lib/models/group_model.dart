import 'package:cloud_firestore/cloud_firestore.dart';

enum MemberRole { admin, member }

class GroupMember {
  final String userId;
  final String name;
  final String email;
  final String? photoUrl;
  final MemberRole role;
  final DateTime joinedAt;

  GroupMember({
    required this.userId,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.role,
    required this.joinedAt,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      userId: json['userId'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      photoUrl: json['photoUrl'] as String?,
      role: MemberRole.values.byName(json['role'] as String),
      joinedAt: (json['joinedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'role': role.name,
      'joinedAt': Timestamp.fromDate(joinedAt),
    };
  }
}

class GroupModel {
  final String id;
  final String name;
  final String description;
  final DateTime createdAt;
  final String createdBy;
  final List<GroupMember> members;
  final String? qrCode;
  // Add a computed property for memberIds
  List<String> get memberIds => members.map((member) => member.userId).toList();

  GroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.createdBy,
    required this.members,
    this.qrCode,
  });

  // Modified to handle document ID properly
  factory GroupModel.fromJson(Map<String, dynamic> json, [String? docId]) {
    return GroupModel(
      id: docId ?? json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      createdBy: json['createdBy'] as String? ?? '',
      members: json['members'] != null
          ? (json['members'] as List)
          .map((e) => GroupMember.fromJson(e as Map<String, dynamic>))
          .toList()
          : [],
      qrCode: json['qrCode'] as String?,
    );
  }

  // Modified to include memberIds for easier querying
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
      'createdBy': createdBy,
      'members': members.map((e) => e.toJson()).toList(),
      'memberIds': memberIds, // Add this field for Firestore queries
      'qrCode': qrCode,
    };
  }

  bool isAdmin(String userId) {
    final member = members.firstWhere(
          (member) => member.userId == userId,
      orElse: () => GroupMember(
        userId: '',
        name: '',
        email: '',
        role: MemberRole.member,
        joinedAt: DateTime.now(),
      ),
    );
    return member.role == MemberRole.admin;
  }
}