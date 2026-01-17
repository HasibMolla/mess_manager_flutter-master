
import 'package:cloud_firestore/cloud_firestore.dart';

enum BudgetType { weekly, monthly }

class BudgetModel {
  final String id;
  final String groupId;
  final double amount;
  final BudgetType type;
  final DateTime startDate;
  final DateTime endDate;
  final String createdBy;
  final DateTime createdAt;

  BudgetModel({
    required this.id,
    required this.groupId,
    required this.amount,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.createdBy,
    required this.createdAt,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] as String,
      groupId: json['groupId'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: BudgetType.values.byName(json['type'] as String),
      startDate: (json['startDate'] as Timestamp).toDate(),
      endDate: (json['endDate'] as Timestamp).toDate(),
      createdBy: json['createdBy'] as String,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'amount': amount,
      'type': type.name,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}