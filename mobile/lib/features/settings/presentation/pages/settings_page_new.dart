import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_secretary_app/l10n/app_localizations.dart';
import '../bloc/settings_bloc_new.dart';
import 'task_categories_page.dart';

class SettingsPage extends StatefulWidget {
  final String userId;
  final VoidCallback onLogout;

  const SettingsPage({
    required this.userId,
    required this.onLogout,
    super.key,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late List<String> _categories;
  late TextEditingController _categoryController;

  @override
  void initState() {
    super.initState();
    _categoryController = TextEditingController();
    context.read<SettingsBloc>().add(const LoadSettingsEvent());
    context.read<SettingsBloc>().add(LoadTaskCategoriesEvent(userId: widget.userId));
  }

  @override
  void dispose() {
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        centerTitle: true,
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state is SettingsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SettingsError) {
            return Center(child: Text(state.message));
          }

          if (state is SettingsLoaded) {
            _categories = state.taskCategories;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ===== Language Section =====
                Text(
                  l10n.language,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(l10n.language),
                    subtitle: Text(
                      state.locale.languageCode == 'ar'
                          ? 'العربية'
                          : 'English',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showLanguageDialog(context, state.locale.languageCode),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.dark_mode),
                    title: Text(l10n.darkMode),
                    trailing: Switch(
                      value: state.themeMode == ThemeMode.dark,
                      onChanged: (value) {
                        context.read<SettingsBloc>().add(
                          ToggleThemeEvent(isDark: value),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ===== Task Categories Section =====
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.category),
                    title: Text(l10n.tasksManagement),
                    subtitle: Text('${_categories.length} ${l10n.category}'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskCategoriesPage(
                            userId: widget.userId,
                            initialCategories: _categories,
                          ),
                        ),
                      ).then((_) {
                        context.read<SettingsBloc>().add(
                          LoadTaskCategoriesEvent(userId: widget.userId),
                        );
                      });
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // ===== Sections Visibility =====
                Text(
                  'Sections / الأقسام',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Tasks / المهام'),
                        value: state.sectionsVisibility['tasks'] ?? true,
                        onChanged: (v) {
                          context.read<SettingsBloc>().add(
                            ToggleSectionVisibilityEvent(sectionKey: 'tasks', isVisible: v),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Prayer / الصلاة'),
                        value: state.sectionsVisibility['prayer'] ?? true,
                        onChanged: (v) {
                          context.read<SettingsBloc>().add(
                            ToggleSectionVisibilityEvent(sectionKey: 'prayer', isVisible: v),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Finance / المالية'),
                        value: state.sectionsVisibility['finance'] ?? true,
                        onChanged: (v) {
                          context.read<SettingsBloc>().add(
                            ToggleSectionVisibilityEvent(sectionKey: 'finance', isVisible: v),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Investment / الاستثمار'),
                        value: state.sectionsVisibility['investment'] ?? true,
                        onChanged: (v) {
                          context.read<SettingsBloc>().add(
                            ToggleSectionVisibilityEvent(sectionKey: 'investment', isVisible: v),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ===== Account Section =====
                Text(
                  l10n.myAccount,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: Text(
                      l10n.logout,
                      style: const TextStyle(color: Colors.red),
                    ),
                    onTap: () => _showLogoutDialog(context),
                  ),
                ),
              ],
            );
          }

          return const Center(child: Text('No settings available'));
        },
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, String currentLanguage) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;
    String selectedLanguage = currentLanguage;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(l10n.language),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    title: const Text('English'),
                    value: 'en',
                    groupValue: selectedLanguage,
                    onChanged: (value) {
                      setState(() {
                        selectedLanguage = value ?? 'en';
                      });
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('العربية'),
                    value: 'ar',
                    groupValue: selectedLanguage,
                    onChanged: (value) {
                      setState(() {
                        selectedLanguage = value ?? 'ar';
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () {
                    if (selectedLanguage != currentLanguage) {
                      context.read<SettingsBloc>().add(
                        ChangeLanguageEvent(
                          userId: widget.userId,
                          languageCode: selectedLanguage,
                        ),
                      );
                    }
                    Navigator.pop(dialogContext);
                  },
                  child: Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.logout),
          content: Text(l10n.logout),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                widget.onLogout();
              },
              child: Text(l10n.logout, style: const TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
