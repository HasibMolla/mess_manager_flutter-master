import 'package:cloud_firestore/cloud_firestore.dart';

class MealEntry {
  final String id;
  final String groupId;
  final String userId;
  final String userName;
  final DateTime date;
  final double breakfast;
  final double lunch;
  final double dinner;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  MealEntry({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.userName,
    required this.date,
    required this.breakfast,
    required this.lunch,
    required this.dinner,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  double get totalMeals => breakfast + lunch + dinner;

  factory MealEntry.fromJson(Map<String, dynamic> json) {
    return MealEntry(
      id: json['id'] as String,
      groupId: json['groupId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      date: (json['date'] as Timestamp).toDate(),
      breakfast: (json['breakfast'] as num).toDouble(),
      lunch: (json['lunch'] as num).toDouble(),
      dinner: (json['dinner'] as num).toDouble(),
      note: json['note'] as String?,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'userId': userId,
      'userName': userName,
      'date': Timestamp.fromDate(date),
      'breakfast': breakfast,
      'lunch': lunch,
      'dinner': dinner,
      'note': note,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
