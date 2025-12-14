import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/prayer_model.dart';
import '../../data/repositories/prayer_repository.dart';

// ============ Events ============
abstract class PrayerEvent extends Equatable {
  const PrayerEvent();

  @override
  List<Object?> get props => [];
}

class InitializePrayerEvent extends PrayerEvent {
  final String userId;
  final DateTime prayerStartDate;

  const InitializePrayerEvent({
    required this.userId,
    required this.prayerStartDate,
  });

  @override
  List<Object?> get props => [userId, prayerStartDate];
}

class LoadPrayerLogsEvent extends PrayerEvent {
  final String userId;
  final DateTime date;

  const LoadPrayerLogsEvent({
    required this.userId,
    required this.date,
  });

  @override
  List<Object?> get props => [userId, date];
}

class UpdatePrayerPerformedEvent extends PrayerEvent {
  final String userId;
  final String prayerType;
  final DateTime date;

  const UpdatePrayerPerformedEvent({
    required this.userId,
    required this.prayerType,
    required this.date,
  });

  @override
  List<Object?> get props => [userId, prayerType, date];
}

class UpdatePrayerNotPerformedEvent extends PrayerEvent {
  final String userId;
  final String prayerType;
  final DateTime date;

  const UpdatePrayerNotPerformedEvent({
    required this.userId,
    required this.prayerType,
    required this.date,
  });

  @override
  List<Object?> get props => [userId, prayerType, date];
}

// ============ States ============
abstract class PrayerState extends Equatable {
  const PrayerState();

  @override
  List<Object?> get props => [];
}

class PrayerInitial extends PrayerState {
  const PrayerInitial();
}

class PrayerLoading extends PrayerState {
  const PrayerLoading();
}

class PrayerLoaded extends PrayerState {
  final List<PrayerModel> prayers;
  final DateTime date;

  const PrayerLoaded({
    required this.prayers,
    required this.date,
  });

  @override
  List<Object?> get props => [prayers, date];
}

class PrayerError extends PrayerState {
  final String message;

  const PrayerError({required this.message});

  @override
  List<Object?> get props => [message];
}

// ============ Bloc ============
class PrayerBloc extends Bloc<PrayerEvent, PrayerState> {
  final PrayerRepository _prayerRepository;

  PrayerBloc({required PrayerRepository prayerRepository})
      : _prayerRepository = prayerRepository,
        super(const PrayerInitial()) {
    on<InitializePrayerEvent>(_onInitialize);
    on<LoadPrayerLogsEvent>(_onLoadPrayerLogs);
    on<UpdatePrayerPerformedEvent>(_onUpdatePrayerPerformed);
    on<UpdatePrayerNotPerformedEvent>(_onUpdatePrayerNotPerformed);
  }

  Future<void> _onInitialize(
    InitializePrayerEvent event,
    Emitter<PrayerState> emit,
  ) async {
    emit(const PrayerLoading());
    try {
      await _prayerRepository.initializePrayerLogs(
        event.userId,
        event.prayerStartDate,
      );

      // Load prayers after initialization
      add(LoadPrayerLogsEvent(
        userId: event.userId,
        date: DateTime.now(),
      ));
    } catch (e) {
      emit(const PrayerError(message: 'Failed to initialize prayer logs'));
    }
  }

  Future<void> _onLoadPrayerLogs(
    LoadPrayerLogsEvent event,
    Emitter<PrayerState> emit,
  ) async {
    emit(const PrayerLoading());
    try {
      final prayers =
          await _prayerRepository.getPrayerLogs(event.userId, event.date);

      // Sort by prayer order: Fajr, Dhuhr, Asr, Maghrib, Isha
      prayers.sort((a, b) {
        const order = {
          'Fajr': 0,
          'Dhuhr': 1,
          'Asr': 2,
          'Maghrib': 3,
          'Isha': 4,
        };
        return (order[a.prayerType] ?? 999)
            .compareTo(order[b.prayerType] ?? 999);
      });

      emit(PrayerLoaded(prayers: prayers, date: event.date));
    } catch (e) {
      emit(const PrayerError(message: 'Failed to load prayer logs'));
    }
  }

  Future<void> _onUpdatePrayerPerformed(
    UpdatePrayerPerformedEvent event,
    Emitter<PrayerState> emit,
  ) async {
    try {
      await _prayerRepository.updatePrayerPerformed(
        event.userId,
        event.prayerType,
        event.date,
      );

      // Reload prayers after update
      add(LoadPrayerLogsEvent(
        userId: event.userId,
        date: event.date,
      ));
    } catch (e) {
      emit(const PrayerError(message: 'Failed to update prayer'));
    }
  }

  Future<void> _onUpdatePrayerNotPerformed(
    UpdatePrayerNotPerformedEvent event,
    Emitter<PrayerState> emit,
  ) async {
    // Just reload; no changes to the count
    try {
      add(LoadPrayerLogsEvent(
        userId: event.userId,
        date: event.date,
      ));
    } catch (e) {
      emit(const PrayerError(message: 'Failed to update prayer'));
    }
  }
}
