import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/services/chat_service.dart';
import 'features/chat/cubit/chat_cubit.dart';
import 'features/notice/cubit/notice_cubit.dart';
import 'firebase_options.dart';
import 'routes/app_routes.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/group/cubit/group_cubit.dart';
import 'features/meals/cubit/meal_cubit.dart';
import 'features/expenses/cubit/expense_cubit.dart';
import 'features/deposits/cubit/deposit_cubit.dart';
import 'features/members/cubit/member_cubit.dart';
import 'features/reports/cubit/report_cubit.dart';
import 'features/theme/cubit/theme_cubit.dart';
import 'core/services/auth_service.dart';
import 'core/services/firestore_service.dart';
import 'core/constants/colors.dart';
import 'core/constants/styles.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MassManagerApp());
}

class MassManagerApp extends StatelessWidget {
  const MassManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (context) => AuthCubit(AuthService())),
        BlocProvider<GroupCubit>(
          create: (context) => GroupCubit(FirestoreService()),
        ),
        BlocProvider<MealCubit>(
          create: (context) => MealCubit(FirestoreService()),
        ),
        BlocProvider<ExpenseCubit>(
          create: (context) => ExpenseCubit(FirestoreService()),
        ),
        BlocProvider<DepositCubit>(
          create: (context) => DepositCubit(FirestoreService()),
        ),
        BlocProvider<MemberCubit>(
          create: (context) => MemberCubit(FirestoreService()),
        ),
        BlocProvider<ReportCubit>(
          create: (context) => ReportCubit(FirestoreService()),
        ),
        BlocProvider<NoticeCubit>(
          create: (context) => NoticeCubit(FirestoreService()),
        ),
        BlocProvider<ChatCubit>(create: (context) => ChatCubit(ChatService())),
        BlocProvider<ThemeCubit>(create: (context) => ThemeCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          final themeMode = themeState is ThemeLoaded
              ? (themeState).themeMode
              : ThemeMode.system;

          return BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              return MaterialApp(
                title: 'DailyMess',
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  primaryColor: AppColors.primary,
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: AppColors.primary,
                    brightness: Brightness.light,
                  ),
                  appBarTheme: AppBarTheme(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  elevatedButtonTheme: ElevatedButtonThemeData(
                    style: AppStyles.primaryButtonStyle,
                  ),
                  textTheme: AppStyles.textTheme,
                  useMaterial3: true,
                ),
                darkTheme: ThemeData(
                  primaryColor: AppColors.primaryDark,
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: AppColors.primaryDark,
                    brightness: Brightness.dark,
                  ),
                  scaffoldBackgroundColor: AppColors.backgroundDark,
                  appBarTheme: AppBarTheme(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  elevatedButtonTheme: ElevatedButtonThemeData(
                    style: AppStyles.primaryButtonStyleDark,
                  ),
                  textTheme: AppStyles.textThemeDark,
                  useMaterial3: true,
                ),
                themeMode: themeMode, // Use theme mode from ThemeCubit
                initialRoute: AppRoutes.splashScreen,
                routes: AppRoutes.routes,
              );
            },
          );
        },
      ),
    );
  }
}