import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/themes/app_theme.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/tasks/presentation/bloc/task_bloc.dart';
import 'features/tasks/data/repositories/task_repository.dart';
import 'features/prayer/presentation/bloc/prayer_bloc.dart';
import 'features/prayer/data/repositories/prayer_repository.dart';
import 'features/finance/presentation/bloc/finance_bloc.dart';
import 'features/finance/data/repositories/finance_repository.dart';
import 'features/investment/presentation/bloc/investment_bloc.dart';
import 'features/investment/data/repositories/investment_repository.dart';
import 'features/settings/presentation/bloc/settings_bloc_new.dart'
  as advanced_settings;
import 'features/settings/data/repositories/settings_repository.dart';
import 'l10n/app_localizations.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase initialized successfully');
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
    // Continue anyway - app can work offline for admin
  }

  final prefs = await SharedPreferences.getInstance();
  final settingsRepository = SettingsRepository(prefs: prefs);

  // TODO: Initialize Hive
  // await Hive.initFlutter();
  // Hive.registerAdapter(TaskModelAdapter());
  
  runApp(MainApp(settingsRepository: settingsRepository));
}

class MainApp extends StatelessWidget {
  final SettingsRepository settingsRepository;

  const MainApp({super.key, required this.settingsRepository});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => advanced_settings.SettingsBloc(
            settingsRepository: settingsRepository,
          )..add(const advanced_settings.LoadSettingsEvent()),
        ),
        BlocProvider(create: (context) => AuthBloc(authRepository: FirebaseAuthRepository())),
        BlocProvider(create: (context) => TaskBloc(taskRepository: FirebaseTaskRepository())),
        BlocProvider(create: (context) => PrayerBloc(prayerRepository: FirebasePrayerRepository())),
        BlocProvider(create: (context) => FinanceBloc(repository: FirebaseFinanceRepository(FirebaseFirestore.instance))),
        BlocProvider(create: (context) => InvestmentBloc(repository: FirebaseInvestmentRepository(FirebaseFirestore.instance))),
      ],
      child: BlocBuilder<advanced_settings.SettingsBloc, advanced_settings.SettingsState>(
        builder: (context, state) {
          final themeMode = state is advanced_settings.SettingsLoaded
              ? state.themeMode
              : ThemeMode.light;
          final locale = state is advanced_settings.SettingsLoaded
              ? state.locale
              : const Locale('en');

          return ScreenUtilInit(
            designSize: const Size(375, 812),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) {
              return MaterialApp(
                title: 'Personal Secretary',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeMode,
                locale: locale,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: const [
                  Locale('en'),
                  Locale('ar'),
                ],
                initialRoute: '/',
                routes: {
                  '/': (context) => const LoginPage(),
                  '/home': (context) {
                    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
                    final userId = args?['userId'] as String? ?? '';
                    return HomePage(userId: userId);
                  },
                },
              );
            },
          );
        },
      ),
    );
  }
}
