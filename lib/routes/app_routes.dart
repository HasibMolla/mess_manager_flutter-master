
import 'package:flutter/material.dart';
import 'package:mass_manager/features/chat/screens/chat_screen.dart';
import 'package:mass_manager/features/deposits/screens/total_deposit_screen.dart';
import 'package:mass_manager/features/notice/screens/add_notice_screen.dart';
import 'package:mass_manager/features/notice/screens/notice_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/group/screens/create_group_screen.dart';
import '../features/group/screens/join_group_screen.dart';
import '../features/group/screens/group_dashboard_screen.dart';
import '../features/meals/screens/meal_input_admin_screen.dart';
import '../features/meals/screens/member_meal_view_screen.dart';
import '../features/expenses/screens/add_expense_screen.dart';
import '../features/expenses/screens/expense_summary_screen.dart';
import '../features/deposits/screens/add_deposit_screen.dart';
import '../features/members/screens/manage_members_screen.dart';
import '../features/reports/screens/analytics_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/splash_screen/splash_screen.dart';
import '../layout/navigation_bar_widget.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String splashScreen = '/splash-screen';
  static const String home = '/home';
  static const String createGroup = '/create-group';
  static const String joinGroup = '/join-group';
  static const String groupDashboard = '/group-dashboard';
  static const String mealInputAdmin = '/meal-input-admin';
  static const String memberMealView = '/member-meal-view';
  static const String addExpense = '/add-expense';
  static const String expenseSummary = '/expense-summary';
  static const String addDeposit = '/add-deposit';
  static const String totalDeposit = '/total-deposit';
  static const String manageMembers = '/manage-members';
  static const String analytics = '/analytics';
  static const String settings = '/settings';
  static const String notice = '/notice';
  static const String chats = '/chats';
  static const String addNotice = '/add-notice';

  static const String navBer = '/nav-ber';

  static Map<String, WidgetBuilder> get routes => {
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    splashScreen: (context) => const SplashScreen(),
    home: (context) => const HomeScreen(),
    createGroup: (context) => const CreateGroupScreen(),
    joinGroup: (context) => const JoinGroupScreen(),
    groupDashboard: (context) => const GroupDashboardScreen(),
    mealInputAdmin: (context) => const MealInputAdminScreen(),
    memberMealView: (context) => const MemberMealViewScreen(),
    addExpense: (context) => const AddExpenseScreen(),
    expenseSummary: (context) => const ExpenseSummaryScreen(),
    addDeposit: (context) => const AddDepositScreen(),
    totalDeposit: (context) => const TotalDepositScreen(),
    manageMembers: (context) => const ManageMembersScreen(),
    analytics: (context) => const AnalyticsScreen(),
    settings: (context) => const SettingsScreen(),
    notice: (context) => const NoticeScreen(),
    chats: (context) => const GroupChatScreen(),
    addNotice: (context) => const AddNoticeScreen(),
    navBer: (context) =>  NavigationBarWidgets(),
  };
}