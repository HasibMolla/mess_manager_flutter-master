
import 'package:cloud_firestore/cloud_firestore.dart';

enum ExpenseCategory {
  meal,
  utility,
  rent,
  maintenance,
  other,
}

class ExpenseModel {
  final String id;
  final String groupId;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String addedBy;
  final String? receipt;
  final String? note;
  final DateTime createdAt;

  ExpenseModel({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.addedBy,
    this.receipt,
    this.note,
    required this.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as String,
      groupId: json['groupId'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: ExpenseCategory.values.byName(json['category'] as String),
      date: (json['date'] as Timestamp).toDate(),
      addedBy: json['addedBy'] as String,
      receipt: json['receipt'] as String?,
      note: json['note'] as String?,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': Timestamp.fromDate(date),
      'addedBy': addedBy,
      'receipt': receipt,
      'note': note,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}