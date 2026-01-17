import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../models/group_model.dart';
import '../../models/meal_entry_model.dart';
import '../../models/expense_model.dart';
import '../../models/deposit_model.dart';
import '../../models/budget_model.dart';
import '../../models/notice_model.dart';
import '../../models/user_model.dart';
import '../../models/meal_rate_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  // User methods
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromJson(doc.data()!..['id'] = doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  Future<void> updateUserGroups(String userId, List<String> groupIds) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'groupIds': groupIds,
      });
    } catch (e) {
      throw Exception('Failed to update user groups: $e');
    }
  }

  // Group methods
  Future<String> createGroup(GroupModel group) async {
    try {
      final docRef = await _firestore.collection('groups').add(group.toJson());

      // Update the group with its ID
      await docRef.update({'id': docRef.id});

      // Update the creator's user document
      final creator = group.members.firstWhere(
        (member) => member.userId == group.createdBy,
      );

      final userDoc =
          await _firestore.collection('users').doc(creator.userId).get();
      if (userDoc.exists) {
        List<String> groupIds = List<String>.from(
          userDoc.data()!['groupIds'] ?? [],
        );
        groupIds.add(docRef.id);
        await _firestore.collection('users').doc(creator.userId).update({
          'groupIds': groupIds,
        });
      }

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create group: $e');
    }
  }

  Future<GroupModel?> getGroup(String groupId) async {
    try {
      final doc = await _firestore.collection('groups').doc(groupId).get();
      if (doc.exists) {
        return GroupModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get group: $e');
    }
  }

  Stream<GroupModel> groupStream(String groupId) {
    return _firestore
        .collection('groups')
        .doc(groupId)
        .snapshots()
        .map((doc) => GroupModel.fromJson(doc.data()!));
  }

  Stream<List<GroupModel>> userGroupsStreamAlternative(String userId) {
    return _firestore.collection('groups').snapshots().map((snapshot) {
      // Filter locally for groups where the user is a member
      return snapshot.docs
          .map((doc) => GroupModel.fromJson(doc.data(), doc.id))
          .where(
            (group) => group.members.any((member) => member.userId == userId),
          )
          .toList();
    });
  }

  Future<void> updateGroup(GroupModel group) async {
    try {
      await _firestore
          .collection('groups')
          .doc(group.id)
          .update(group.toJson());
    } catch (e) {
      throw Exception('Failed to update group: $e');
    }
  }

  Future<void> addMemberToGroup(String groupId, GroupMember member) async {
    try {
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      if (!groupDoc.exists) {
        throw Exception('Group not found');
      }

      final group = GroupModel.fromJson(groupDoc.data()!);
      final updatedMembers = [...group.members, member];

      await _firestore.collection('groups').doc(groupId).update({
        'members': updatedMembers.map((m) => m.toJson()).toList(),
      });

      // Update the user's document
      final userDoc =
          await _firestore.collection('users').doc(member.userId).get();
      if (userDoc.exists) {
        List<String> groupIds = List<String>.from(
          userDoc.data()!['groupIds'] ?? [],
        );
        if (!groupIds.contains(groupId)) {
          groupIds.add(groupId);
          await _firestore.collection('users').doc(member.userId).update({
            'groupIds': groupIds,
          });
        }
      }
    } catch (e) {
      throw Exception('Failed to add member to group: $e');
    }
  }

  Future<void> removeMemberFromGroup(String groupId, String userId) async {
    try {
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      if (!groupDoc.exists) {
        throw Exception('Group not found');
      }

      final group = GroupModel.fromJson(groupDoc.data()!);
      final updatedMembers =
          group.members.where((m) => m.userId != userId).toList();

      await _firestore.collection('groups').doc(groupId).update({
        'members': updatedMembers.map((m) => m.toJson()).toList(),
      });

      // Update the user's document
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        List<String> groupIds = List<String>.from(
          userDoc.data()!['groupIds'] ?? [],
        );
        groupIds.remove(groupId);
        await _firestore.collection('users').doc(userId).update({
          'groupIds': groupIds,
        });
      }
    } catch (e) {
      throw Exception('Failed to remove member from group: $e');
    }
  }

  Future<void> updateMemberRole(
    String groupId,
    String userId,
    MemberRole role,
  ) async {
    try {
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      if (!groupDoc.exists) {
        throw Exception('Group not found');
      }

      final group = GroupModel.fromJson(groupDoc.data()!);
      final updatedMembers =
          group.members.map((m) {
            if (m.userId == userId) {
              return GroupMember(
                userId: m.userId,
                name: m.name,
                email: m.email,
                photoUrl: m.photoUrl,
                role: role,
                joinedAt: m.joinedAt,
              );
            }
            return m;
          }).toList();

      await _firestore.collection('groups').doc(groupId).update({
        'members': updatedMembers.map((m) => m.toJson()).toList(),
      });
    } catch (e) {
      throw Exception('Failed to update member role: $e');
    }
  }

  // Meal methods
  Future<String> addMealEntry(MealEntry mealEntry) async {
    try {
      final id = _uuid.v4();
      final entry = MealEntry(
        id: id,
        groupId: mealEntry.groupId,
        userId: mealEntry.userId,
        userName: mealEntry.userName,
        date: mealEntry.date,
        breakfast: mealEntry.breakfast,
        lunch: mealEntry.lunch,
        dinner: mealEntry.dinner,
        note: mealEntry.note,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore.collection('meals').doc(id).set(entry.toJson());
      return id;
    } catch (e) {
      throw Exception('Failed to add meal entry: $e');
    }
  }

  Future<void> updateMealEntry(MealEntry mealEntry) async {
    try {
      final updatedEntry = MealEntry(
        id: mealEntry.id,
        groupId: mealEntry.groupId,
        userId: mealEntry.userId,
        userName: mealEntry.userName,
        date: mealEntry.date,
        breakfast: mealEntry.breakfast,
        lunch: mealEntry.lunch,
        dinner: mealEntry.dinner,
        note: mealEntry.note,
        createdAt: mealEntry.createdAt,
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection('meals')
          .doc(mealEntry.id)
          .update(updatedEntry.toJson());
    } catch (e) {
      throw Exception('Failed to update meal entry: $e');
    }
  }

  Future<void> deleteMealEntry(String mealEntryId) async {
    try {
      await _firestore.collection('meals').doc(mealEntryId).delete();
    } catch (e) {
      throw Exception('Failed to delete meal entry: $e');
    }
  }

  Stream<List<MealEntry>> mealEntriesStream(
    String groupId, {
    DateTime? startDate,
    DateTime? endDate,
  }) {
    Query query = _firestore
        .collection('meals')
        .where('groupId', isEqualTo: groupId)
        .orderBy('date', descending: true);

    if (startDate != null) {
      query = query.where(
        'date',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
      );
    }

    if (endDate != null) {
      query = query.where(
        'date',
        isLessThanOrEqualTo: Timestamp.fromDate(endDate),
      );
    }

    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs
              .map(
                (doc) => MealEntry.fromJson(doc.data() as Map<String, dynamic>),
              )
              .toList(),
    );
  }

  Stream<List<MealEntry>> userMealEntriesStream(
    String groupId,
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) {
    Query query = _firestore
        .collection('meals')
        .where('groupId', isEqualTo: groupId)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true);

    if (startDate != null) {
      query = query.where(
        'date',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
      );
    }

    if (endDate != null) {
      query = query.where(
        'date',
        isLessThanOrEqualTo: Timestamp.fromDate(endDate),
      );
    }

    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs
              .map(
                (doc) => MealEntry.fromJson(doc.data() as Map<String, dynamic>),
              )
              .toList(),
    );
  }

  // Expense methods
  Future<String> addExpense(ExpenseModel expense) async {
    try {
      final id = _uuid.v4();
      final newExpense = ExpenseModel(
        id: id,
        groupId: expense.groupId,
        title: expense.title,
        amount: expense.amount,
        category: expense.category,
        date: expense.date,
        addedBy: expense.addedBy,
        receipt: expense.receipt,
        note: expense.note,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('expenses').doc(id).set(newExpense.toJson());
      return id;
    } catch (e) {
      throw Exception('Failed to add expense: $e');
    }
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    try {
      await _firestore
          .collection('expenses')
          .doc(expense.id)
          .update(expense.toJson());
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    try {
      await _firestore.collection('expenses').doc(expenseId).delete();
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  Stream<List<ExpenseModel>> expensesStream(
    String groupId, {
    DateTime? startDate,
    DateTime? endDate,
    ExpenseCategory? category,
  }) {
    Query query = _firestore
        .collection('expenses')
        .where('groupId', isEqualTo: groupId)
        .orderBy('date', descending: true);

    if (startDate != null) {
      query = query.where(
        'date',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
      );
    }

    if (endDate != null) {
      query = query.where(
        'date',
        isLessThanOrEqualTo: Timestamp.fromDate(endDate),
      );
    }

    return query.snapshots().map((snapshot) {
      final expenses =
          snapshot.docs
              .map(
                (doc) =>
                    ExpenseModel.fromJson(doc.data() as Map<String, dynamic>),
              )
              .toList();

      if (category != null) {
        return expenses
            .where((expense) => expense.category == category)
            .toList();
      }
      return expenses;
    });
  }

  // Deposit methods
  Future<String> addDeposit(DepositModel deposit) async {
    try {
      final id = _uuid.v4();
      final newDeposit = DepositModel(
        id: id,
        groupId: deposit.groupId,
        userId: deposit.userId,
        userName: deposit.userName,
        amount: deposit.amount,
        date: deposit.date,
        note: deposit.note,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('deposits').doc(id).set(newDeposit.toJson());
      return id;
    } catch (e) {
      throw Exception('Failed to add deposit: $e');
    }
  }

  Future<void> updateDeposit(DepositModel deposit) async {
    try {
      await _firestore
          .collection('deposits')
          .doc(deposit.id)
          .update(deposit.toJson());
    } catch (e) {
      throw Exception('Failed to update deposit: $e');
    }
  }

  Future<void> deleteDeposit(String depositId) async {
    try {
      await _firestore.collection('deposits').doc(depositId).delete();
    } catch (e) {
      throw Exception('Failed to delete deposit: $e');
    }
  }

  Stream<List<DepositModel>> depositsStream(
    String groupId, {
    DateTime? startDate,
    DateTime? endDate,
    String? userId,
  }) {
    Query query = _firestore
        .collection('deposits')
        .where('groupId', isEqualTo: groupId)
        .orderBy('date', descending: true);

    if (startDate != null) {
      query = query.where(
        'date',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
      );
    }

    if (endDate != null) {
      query = query.where(
        'date',
        isLessThanOrEqualTo: Timestamp.fromDate(endDate),
      );
    }

    return query.snapshots().map((snapshot) {
      final deposits =
          snapshot.docs
              .map(
                (doc) =>
                    DepositModel.fromJson(doc.data() as Map<String, dynamic>),
              )
              .toList();
      if (userId != null) {
        return deposits.where((deposit) => deposit.userId == userId).toList();
      }
      return deposits;
    });
  }

  // Budget methods
  Future<String> setBudget(BudgetModel budget) async {
    try {
      final id = _uuid.v4();
      final newBudget = BudgetModel(
        id: id,
        groupId: budget.groupId,
        amount: budget.amount,
        type: budget.type,
        startDate: budget.startDate,
        endDate: budget.endDate,
        createdBy: budget.createdBy,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('budgets').doc(id).set(newBudget.toJson());
      return id;
    } catch (e) {
      throw Exception('Failed to set budget: $e');
    }
  }

  Stream<BudgetModel?> currentBudgetStream(String groupId) {
    final now = DateTime.now();
    return _firestore
        .collection('budgets')
        .where('groupId', isEqualTo: groupId)
        .where('startDate', isLessThanOrEqualTo: Timestamp.fromDate(now))
        .where('endDate', isGreaterThanOrEqualTo: Timestamp.fromDate(now))
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;
          return BudgetModel.fromJson(snapshot.docs.first.data());
        });
  }

  // Analytics methods
  Future<MealRateModel> calculateMealRate(
    String groupId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      // Get all meal entries for the period
      final mealSnapshot =
          await _firestore
              .collection('meals')
              .where('groupId', isEqualTo: groupId)
              .where(
                'date',
                isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
              )
              .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
              .get();

      final meals =
          mealSnapshot.docs
              .map((doc) => MealEntry.fromJson(doc.data()))
              .toList();

      // Get all meal-related expenses
      final expenseSnapshot =
          await _firestore
              .collection('expenses')
              .where('groupId', isEqualTo: groupId)
              .where('category', isEqualTo: ExpenseCategory.meal.name)
              .where(
                'date',
                isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
              )
              .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
              .get();

      final expenses =
          expenseSnapshot.docs
              .map((doc) => ExpenseModel.fromJson(doc.data()))
              .toList();

      // Calculate totals
      final totalMeals = meals.fold<double>(
        0,
        (sum, meal) => sum + meal.breakfast + meal.lunch + meal.dinner,
      );

      final totalExpense = expenses.fold<double>(
        0,
        (sum, expense) => sum + expense.amount,
      );

      return MealRateModel.calculate(
        totalExpense: totalExpense,
        totalMeals: totalMeals,
      );
    } catch (e) {
      throw Exception('Failed to calculate meal rate: $e');
    }
  }

  Future<Map<String, dynamic>> getGroupSummary(
    String groupId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      // Get meal rate
      final mealRate = await calculateMealRate(groupId, startDate, endDate);

      // Get all expenses by category
      final expenseSnapshot =
          await _firestore
              .collection('expenses')
              .where('groupId', isEqualTo: groupId)
              .where(
                'date',
                isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
              )
              .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
              .get();

      final expenses =
          expenseSnapshot.docs
              .map((doc) => ExpenseModel.fromJson(doc.data()))
              .toList();

      // Group expenses by category
      final expensesByCategory = <ExpenseCategory, double>{};
      for (final expense in expenses) {
        final category = expense.category;
        expensesByCategory[category] =
            (expensesByCategory[category] ?? 0) + expense.amount;
      }

      // Get all deposits
      final depositSnapshot =
          await _firestore
              .collection('deposits')
              .where('groupId', isEqualTo: groupId)
              .where(
                'date',
                isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
              )
              .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
              .get();

      final deposits =
          depositSnapshot.docs
              .map((doc) => DepositModel.fromJson(doc.data()))
              .toList();

      // Group deposits by user
      final depositsByUser = <String, double>{};
      for (final deposit in deposits) {
        depositsByUser[deposit.userId] =
            (depositsByUser[deposit.userId] ?? 0) + deposit.amount;
      }

      // Get all meals
      final mealSnapshot =
          await _firestore
              .collection('meals')
              .where('groupId', isEqualTo: groupId)
              .where(
                'date',
                isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
              )
              .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
              .get();

      final meals =
          mealSnapshot.docs
              .map((doc) => MealEntry.fromJson(doc.data()))
              .toList();

      // Group meals by user
      final mealsByUser = <String, double>{};
      for (final meal in meals) {
        mealsByUser[meal.userId] =
            (mealsByUser[meal.userId] ?? 0) + meal.totalMeals;
      }

      // Calculate total expenses and deposits
      final totalExpenses = expenses.fold<double>(
        0,
        (sum, expense) => sum + expense.amount,
      );
      final totalDeposits = deposits.fold<double>(
        0,
        (sum, deposit) => sum + deposit.amount,
      );

      // Calculate balance
      final balance = totalDeposits - totalExpenses;

      return {
        'mealRate': mealRate,
        'expensesByCategory': expensesByCategory,
        'depositsByUser': depositsByUser,
        'mealsByUser': mealsByUser,
        'totalExpenses': totalExpenses,
        'totalDeposits': totalDeposits,
        'balance': balance,
        'startDate': startDate,
        'endDate': endDate,
      };
    } catch (e) {
      throw Exception('Failed to get group summary: $e');
    }
  }

  Future<Map<String, dynamic>> getUserSummary(
    String groupId,
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      // Get meal rate
      final mealRate = await calculateMealRate(groupId, startDate, endDate);

      // Get user's meals
      final mealSnapshot =
          await _firestore
              .collection('meals')
              .where('groupId', isEqualTo: groupId)
              .where('userId', isEqualTo: userId)
              .where(
                'date',
                isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
              )
              .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
              .get();

      final meals =
          mealSnapshot.docs
              .map((doc) => MealEntry.fromJson(doc.data()))
              .toList();

      // Calculate total meals
      final totalMeals = meals.fold<double>(
        0,
        (sum, meal) => sum + meal.totalMeals,
      );

      // Calculate meal cost
      final mealCost = totalMeals * mealRate.mealRate;

      // Get user's deposits
      final depositSnapshot =
          await _firestore
              .collection('deposits')
              .where('groupId', isEqualTo: groupId)
              .where('userId', isEqualTo: userId)
              .where(
                'date',
                isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
              )
              .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
              .get();

      final deposits =
          depositSnapshot.docs
              .map((doc) => DepositModel.fromJson(doc.data()))
              .toList();

      // Calculate total deposits
      final totalDeposits = deposits.fold<double>(
        0,
        (sum, deposit) => sum + deposit.amount,
      );

      // Calculate user balance
      final balance = totalDeposits - mealCost;

      return {
        'mealRate': mealRate,
        'totalMeals': totalMeals,
        'mealCost': mealCost,
        'totalDeposits': totalDeposits,
        'balance': balance,
        'meals': meals,
        'deposits': deposits,
        'startDate': startDate,
        'endDate': endDate,
      };
    } catch (e) {
      throw Exception('Failed to get user summary: $e');
    }
  }

  // Notice

  Future<List<NoticeModel>> getNotices(String groupId) async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('groups')
              .doc(groupId)
              .collection('notices')
              .orderBy('timestamp', descending: true)
              .get();

      return querySnapshot.docs
          .map((doc) => NoticeModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get notices: $e');
    }
  }

  Future<void> addNotice(NoticeModel notice) async {
    try {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(notice.groupId)
          .collection('notices')
          .add(notice.toMap());
    } catch (e) {
      throw Exception('Failed to add notice: $e');
    }
  }

  Future<void> updateNotice(NoticeModel notice) async {
    try {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(notice.groupId)
          .collection('notices')
          .doc(notice.id)
          .update(notice.toMap());
    } catch (e) {
      throw Exception('Failed to update notice: $e');
    }
  }

  Future<void> deleteNotice(String groupId, String noticeId) async {
    try {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(groupId)
          .collection('notices')
          .doc(noticeId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete notice: $e');
    }
  }

  Future<List<String>> getUserGroupIds(String userId) async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .collection('groups')
              .get();

      return querySnapshot.docs.map((doc) => doc.id).toList();
    } catch (e) {
      throw Exception('Failed to get user groups: $e');
    }
  }
}
