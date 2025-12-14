import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/pages/profile_page.dart';
import '../../../tasks/presentation/bloc/task_bloc.dart';
import '../../../prayer/presentation/bloc/prayer_bloc.dart';
import '../../../finance/presentation/bloc/finance_bloc.dart';
import '../../../investment/presentation/bloc/investment_bloc.dart';
import '../../../settings/presentation/bloc/settings_bloc_new.dart'
    as settings_bloc;
import '../../../tasks/presentation/pages/tasks_page.dart';
import '../../../prayer/presentation/pages/prayer_page.dart';
import '../../../finance/presentation/pages/finance_page.dart';
import '../../../investment/presentation/pages/investment_page.dart';
import '../../../settings/presentation/pages/settings_page_new.dart';
import '../../../auth/presentation/pages/login_page.dart';

class HomePage extends StatefulWidget {
  final String userId;

  const HomePage({required this.userId, super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Load data for all features on home page init
    context.read<TaskBloc>().add(LoadTodayTasksEvent(userId: widget.userId));
    context.read<PrayerBloc>().add(InitializePrayerEvent(
          userId: widget.userId,
          prayerStartDate: DateTime.now(),
        ));
    context.read<FinanceBloc>().add(
          LoadTransactionsByMonthEvent(
            userId: widget.userId,
            year: DateTime.now().year,
            month: DateTime.now().month,
          ),
        );
    context.read<InvestmentBloc>().add(
          LoadPortfolioEvent(userId: widget.userId),
        );
  }

  Widget _buildFeatureCard({
    required BuildContext context,
    required String title,
    required String arabicTitle,
    required IconData icon,
    required Color color,
    required String? stat,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.8), color.withOpacity(0.4)],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          arabicTitle,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      icon,
                      size: 32,
                      color: Colors.white,
                    ),
                  ],
                ),
                if (stat != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      stat,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Prevent back navigation from home
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Personal Secretary / مساعدي الشخصي'),
          centerTitle: true,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(
                      userId: widget.userId,
                      onLogout: () {
                        context.read<AuthBloc>().add(const LogoutEvent());
                      },
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (navContext) => BlocProvider.value(
                      value: context.read<settings_bloc.SettingsBloc>(),
                      child: SettingsPage(
                        userId: widget.userId,
                        onLogout: () {
                          context.read<AuthBloc>().add(const LogoutEvent());
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthLoggedOut) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            }
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome section
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back! / أهلا وسهلا',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage your life with Personal Secretary',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Features Grid
                Text(
                  'Features / الميزات',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),

                // Grid with 2 columns
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.1,
                  children: [
                    // Prayer Card
                    BlocBuilder<settings_bloc.SettingsBloc, settings_bloc.SettingsState>(
                      buildWhen: (prev, curr) => curr is settings_bloc.SettingsLoaded,
                      builder: (context, settingsState) {
                        final show = settingsState is settings_bloc.SettingsLoaded
                            ? settingsState.sectionsVisibility['prayer'] ?? true
                            : true;
                        if (!show) return const SizedBox.shrink();
                        return BlocBuilder<PrayerBloc, PrayerState>(
                          builder: (context, state) {
                            String? prayerStat;
                            if (state is PrayerLoaded) {
                              final completed =
                                  state.prayers.where((p) => p.isCompleted).length;
                              prayerStat = '$completed/5';
                            }
                            return _buildFeatureCard(
                              context: context,
                              title: 'Prayer',
                              arabicTitle: 'الصلاة',
                              icon: Icons.favorite,
                              color: Colors.purple,
                              stat: prayerStat,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        PrayerPage(userId: widget.userId),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                    BlocBuilder<PrayerBloc, PrayerState>(
                      builder: (context, state) {
                        String? prayerStat;
                        if (state is PrayerLoaded) {
                          final completed =
                              state.prayers.where((p) => p.isCompleted).length;
                          prayerStat = '$completed/5';
                        }
                        return _buildFeatureCard(
                          context: context,
                          title: 'Prayer',
                          arabicTitle: 'الصلاة',
                          icon: Icons.favorite,
                          color: Colors.purple,
                          stat: prayerStat,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    PrayerPage(userId: widget.userId),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    // Tasks Card
                    BlocBuilder<settings_bloc.SettingsBloc, settings_bloc.SettingsState>(
                      buildWhen: (prev, curr) => curr is settings_bloc.SettingsLoaded,
                      builder: (context, settingsState) {
                        final show = settingsState is settings_bloc.SettingsLoaded
                            ? settingsState.sectionsVisibility['tasks'] ?? true
                            : true;
                        if (!show) return const SizedBox.shrink();
                        return BlocBuilder<TaskBloc, TaskState>(
                      builder: (context, state) {
                        String? taskStat;
                        if (state is TaskLoaded) {
                          final today =
                              state.tasks.where((t) => t.isToday).length;
                          taskStat = '$today today';
                        }
                        return _buildFeatureCard(
                          context: context,
                          title: 'Tasks',
                          arabicTitle: 'المهام',
                          icon: Icons.check_circle,
                          color: Colors.blue,
                          stat: taskStat,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    TasksPage(userId: widget.userId),
                              ),
                            );
                          },
                        );
                      },
                        );
                      },
                    ),

                    // Finance Card
                    BlocBuilder<settings_bloc.SettingsBloc, settings_bloc.SettingsState>(
                      buildWhen: (prev, curr) => curr is settings_bloc.SettingsLoaded,
                      builder: (context, settingsState) {
                        final show = settingsState is settings_bloc.SettingsLoaded
                            ? settingsState.sectionsVisibility['finance'] ?? true
                            : true;
                        if (!show) return const SizedBox.shrink();
                        return BlocBuilder<FinanceBloc, FinanceState>(
                      builder: (context, state) {
                        String? financeStat;
                        if (state is FinanceLoaded && state.summary != null) {
                          final balance = state.summary!.netBalance;
                          final sign = balance >= 0 ? '+' : '';
                          financeStat =
                              '$sign${balance.toStringAsFixed(0)} EGP';
                        }
                        return _buildFeatureCard(
                          context: context,
                          title: 'Finance',
                          arabicTitle: 'المالية',
                          icon: Icons.trending_up,
                          color: Colors.green,
                          stat: financeStat,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (navContext) => BlocProvider.value(
                                  value: context.read<FinanceBloc>(),
                                  child: FinancePage(userId: widget.userId),
                                ),
                              ),
                            );
                          },
                        );
                      },
                        );
                      },
                    ),

                    // Investment Card
                    BlocBuilder<settings_bloc.SettingsBloc, settings_bloc.SettingsState>(
                      buildWhen: (prev, curr) => curr is settings_bloc.SettingsLoaded,
                      builder: (context, settingsState) {
                        final show = settingsState is settings_bloc.SettingsLoaded
                            ? settingsState.sectionsVisibility['investment'] ?? true
                            : true;
                        if (!show) return const SizedBox.shrink();
                        return BlocBuilder<InvestmentBloc, InvestmentState>(
                      builder: (context, state) {
                        String? investmentStat;
                        if (state is InvestmentLoaded) {
                          final roi = state.portfolio.overallRoi;
                          final sign = roi >= 0 ? '+' : '';
                          investmentStat = '$sign${roi.toStringAsFixed(1)}%';
                        }
                        return _buildFeatureCard(
                          context: context,
                          title: 'Investment',
                          arabicTitle: 'الاستثمار',
                          icon: Icons.show_chart,
                          color: Colors.orange,
                          stat: investmentStat,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    InvestmentPage(userId: widget.userId),
                              ),
                            );
                          },
                        );
                      },
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
