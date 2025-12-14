import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/settings_repository.dart';

// ============ Events ============
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {
  const LoadSettingsEvent();
}

class ChangeLanguageEvent extends SettingsEvent {
  final String userId;
  final String languageCode;

  const ChangeLanguageEvent({
    required this.userId,
    required this.languageCode,
  });

  @override
  List<Object> get props => [userId, languageCode];
}

class ToggleThemeEvent extends SettingsEvent {
  final bool isDark;

  const ToggleThemeEvent({required this.isDark});

  @override
  List<Object> get props => [isDark];
}

class LoadTaskCategoriesEvent extends SettingsEvent {
  final String userId;

  const LoadTaskCategoriesEvent({required this.userId});

  @override
  List<Object> get props => [userId];
}

class UpdateTaskCategoriesEvent extends SettingsEvent {
  final String userId;
  final List<String> categories;

  const UpdateTaskCategoriesEvent({
    required this.userId,
    required this.categories,
  });

  @override
  List<Object> get props => [userId, categories];
}

// ============ States ============
abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object> get props => [];
}

class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

class SettingsLoading extends SettingsState {
  const SettingsLoading();
}

class SettingsLoaded extends SettingsState {
  final Locale locale;
  final ThemeMode themeMode;
  final List<String> taskCategories;
  final Map<String, bool> sectionsVisibility;

  const SettingsLoaded({
    required this.locale,
    required this.themeMode,
    required this.taskCategories,
    required this.sectionsVisibility,
  });

  SettingsLoaded copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    List<String>? taskCategories,
    Map<String, bool>? sectionsVisibility,
  }) {
    return SettingsLoaded(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      taskCategories: taskCategories ?? this.taskCategories,
      sectionsVisibility: sectionsVisibility ?? this.sectionsVisibility,
    );
  }

  @override
  List<Object> get props => [locale, themeMode, taskCategories, sectionsVisibility];
}
class ToggleSectionVisibilityEvent extends SettingsEvent {
  final String sectionKey;
  final bool isVisible;

  const ToggleSectionVisibilityEvent({required this.sectionKey, required this.isVisible});

  @override
  List<Object> get props => [sectionKey, isVisible];
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError({required this.message});

  @override
  List<Object> get props => [message];
}

// ============ Bloc ============
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository _settingsRepository;

  SettingsBloc({required SettingsRepository settingsRepository})
      : _settingsRepository = settingsRepository,
        super(const SettingsInitial()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<ChangeLanguageEvent>(_onChangeLanguage);
    on<ToggleThemeEvent>(_onToggleTheme);
    on<LoadTaskCategoriesEvent>(_onLoadTaskCategories);
    on<UpdateTaskCategoriesEvent>(_onUpdateTaskCategories);
    on<ToggleSectionVisibilityEvent>(_onToggleSectionVisibility);
  }

  Future<void> _onLoadSettings(
    LoadSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(const SettingsLoading());
    try {
      final languageCode = _settingsRepository.getLanguage();
      final isDark = _settingsRepository.getThemeMode();

      emit(SettingsLoaded(
        locale: Locale(languageCode),
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        taskCategories: const ['Work', 'Personal', 'Health', 'Finance'],
        sectionsVisibility: _settingsRepository.getSectionsVisibility(),
      ));
    } catch (e) {
      emit(const SettingsError(message: 'Failed to load settings'));
    }
  }

  Future<void> _onChangeLanguage(
    ChangeLanguageEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      if (state is SettingsLoaded) {
        final currentState = state as SettingsLoaded;
        await _settingsRepository.saveLanguage(
          event.userId,
          event.languageCode,
        );
        emit(currentState.copyWith(
          locale: Locale(event.languageCode),
        ));
      }
    } catch (e) {
      emit(const SettingsError(message: 'Failed to change language'));
    }
  }

  Future<void> _onToggleTheme(
    ToggleThemeEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      if (state is SettingsLoaded) {
        final currentState = state as SettingsLoaded;
        await _settingsRepository.saveThemeMode(event.isDark);
        emit(currentState.copyWith(
          themeMode: event.isDark ? ThemeMode.dark : ThemeMode.light,
        ));
      }
    } catch (e) {
      emit(const SettingsError(message: 'Failed to toggle theme'));
    }
  }

  Future<void> _onLoadTaskCategories(
    LoadTaskCategoriesEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      if (state is SettingsLoaded) {
        final currentState = state as SettingsLoaded;
        final categories =
            await _settingsRepository.getTaskCategories(event.userId);
        emit(currentState.copyWith(taskCategories: categories));
      }
    } catch (e) {
      emit(const SettingsError(message: 'Failed to load task categories'));
    }
  }

  Future<void> _onUpdateTaskCategories(
    UpdateTaskCategoriesEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      if (state is SettingsLoaded) {
        final currentState = state as SettingsLoaded;
        await _settingsRepository.saveTaskCategories(
          event.userId,
          event.categories,
        );
        emit(currentState.copyWith(taskCategories: event.categories));
      }
    } catch (e) {
      emit(const SettingsError(message: 'Failed to update task categories'));
    }
  }
}

  Future<void> _onToggleSectionVisibility(
    ToggleSectionVisibilityEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      if (state is SettingsLoaded) {
        final currentState = state as SettingsLoaded;
        await _settingsRepository.saveSectionVisibility(event.sectionKey, event.isVisible);
        final updated = Map<String, bool>.from(currentState.sectionsVisibility);
        updated[event.sectionKey] = event.isVisible;
        emit(currentState.copyWith(sectionsVisibility: updated));
      }
    } catch (e) {
      emit(const SettingsError(message: 'Failed to update section visibility'));
    }
  }
