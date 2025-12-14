import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/task_model.dart';
import '../../data/models/task_completion_details.dart';
import '../../data/models/task_assignment.dart';
import '../../data/models/sub_task.dart';
import '../../data/repositories/task_repository.dart';

// ============ Events ============
abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodayTasksEvent extends TaskEvent {
  final String userId;

  const LoadTodayTasksEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadTasksForDateEvent extends TaskEvent {
  final String userId;
  final DateTime date;

  const LoadTasksForDateEvent({required this.userId, required this.date});

  @override
  List<Object?> get props => [userId, date];
}

class CreateTaskEvent extends TaskEvent {
  final TaskModel task;

  const CreateTaskEvent({required this.task});

  @override
  List<Object?> get props => [task];
}

class UpdateTaskEvent extends TaskEvent {
  final TaskModel task;

  const UpdateTaskEvent({required this.task});

  @override
  List<Object?> get props => [task];
}

class CompleteTaskEvent extends TaskEvent {
  final String userId;
  final String taskId;

  const CompleteTaskEvent({required this.userId, required this.taskId});

  @override
  List<Object?> get props => [userId, taskId];
}

class DeleteTaskEvent extends TaskEvent {
  final String taskId;

  const DeleteTaskEvent({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

class HandleOverdueTasksEvent extends TaskEvent {
  final String userId;

  const HandleOverdueTasksEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

// ============ New Events for Completion with Details ============

class CompleteTaskWithDetailsEvent extends TaskEvent {
  final String taskId;
  final TaskCompletionDetails completionDetails;

  const CompleteTaskWithDetailsEvent({
    required this.taskId,
    required this.completionDetails,
  });

  @override
  List<Object?> get props => [taskId, completionDetails];
}

class UncompleteTaskEvent extends TaskEvent {
  final String taskId;

  const UncompleteTaskEvent({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

// ============ New Events for Assignment ============

class AssignTaskEvent extends TaskEvent {
  final String taskId;
  final TaskAssignment assignment;

  const AssignTaskEvent({
    required this.taskId,
    required this.assignment,
  });

  @override
  List<Object?> get props => [taskId, assignment];
}

class UpdateAssignmentEvent extends TaskEvent {
  final String taskId;
  final TaskAssignment assignment;

  const UpdateAssignmentEvent({
    required this.taskId,
    required this.assignment,
  });

  @override
  List<Object?> get props => [taskId, assignment];
}

class LoadAssignedTasksEvent extends TaskEvent {
  final String userId;

  const LoadAssignedTasksEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadTasksAssignedByUserEvent extends TaskEvent {
  final String userId;

  const LoadTasksAssignedByUserEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

// ============ New Events for Sub-tasks ============

class AddSubTaskEvent extends TaskEvent {
  final String taskId;
  final SubTask subTask;

  const AddSubTaskEvent({
    required this.taskId,
    required this.subTask,
  });

  @override
  List<Object?> get props => [taskId, subTask];
}

class UpdateSubTaskEvent extends TaskEvent {
  final String taskId;
  final SubTask subTask;

  const UpdateSubTaskEvent({
    required this.taskId,
    required this.subTask,
  });

  @override
  List<Object?> get props => [taskId, subTask];
}

class DeleteSubTaskEvent extends TaskEvent {
  final String taskId;
  final String subTaskId;

  const DeleteSubTaskEvent({
    required this.taskId,
    required this.subTaskId,
  });

  @override
  List<Object?> get props => [taskId, subTaskId];
}

class ToggleSubTaskEvent extends TaskEvent {
  final String taskId;
  final String subTaskId;

  const ToggleSubTaskEvent({
    required this.taskId,
    required this.subTaskId,
  });

  @override
  List<Object?> get props => [taskId, subTaskId];
}

// ============ New Events for Recurring Tasks ============

class CreateRecurringTaskEvent extends TaskEvent {
  final TaskModel template;

  const CreateRecurringTaskEvent({required this.template});

  @override
  List<Object?> get props => [template];
}

class UpdateRecurringTaskEvent extends TaskEvent {
  final String taskId;
  final TaskModel updatedTask;
  final bool updateFutureOnly;

  const UpdateRecurringTaskEvent({
    required this.taskId,
    required this.updatedTask,
    required this.updateFutureOnly,
  });

  @override
  List<Object?> get props => [taskId, updatedTask, updateFutureOnly];
}

class DeleteRecurringTaskEvent extends TaskEvent {
  final String taskId;
  final bool deleteFutureOnly;

  const DeleteRecurringTaskEvent({
    required this.taskId,
    required this.deleteFutureOnly,
  });

  @override
  List<Object?> get props => [taskId, deleteFutureOnly];
}

// ============ States ============
abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {
  const TaskInitial();
}

class TaskLoading extends TaskState {
  const TaskLoading();
}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  final DateTime date;

  const TaskLoaded({required this.tasks, required this.date});

  @override
  List<Object?> get props => [tasks, date];
}

class TaskError extends TaskState {
  final String message;

  const TaskError({required this.message});

  @override
  List<Object?> get props => [message];
}

class TaskSuccess extends TaskState {
  final String message;

  const TaskSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

// ============ New States for Assignment ============

class AssignedTasksLoaded extends TaskState {
  final List<TaskModel> tasks;

  const AssignedTasksLoaded({required this.tasks});

  @override
  List<Object?> get props => [tasks];
}

class TasksAssignedByUserLoaded extends TaskState {
  final List<TaskModel> tasks;

  const TasksAssignedByUserLoaded({required this.tasks});

  @override
  List<Object?> get props => [tasks];
}

class TaskAssigned extends TaskState {
  final String message;

  const TaskAssigned({required this.message});

  @override
  List<Object?> get props => [message];
}

class AssignmentUpdated extends TaskState {
  final String message;

  const AssignmentUpdated({required this.message});

  @override
  List<Object?> get props => [message];
}

// ============ New States for Sub-tasks ============

class SubTaskAdded extends TaskState {
  final String message;

  const SubTaskAdded({required this.message});

  @override
  List<Object?> get props => [message];
}

class SubTaskUpdated extends TaskState {
  final String message;

  const SubTaskUpdated({required this.message});

  @override
  List<Object?> get props => [message];
}

class SubTaskDeleted extends TaskState {
  final String message;

  const SubTaskDeleted({required this.message});

  @override
  List<Object?> get props => [message];
}

class SubTaskToggled extends TaskState {
  final String message;

  const SubTaskToggled({required this.message});

  @override
  List<Object?> get props => [message];
}

// ============ Bloc ============
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _taskRepository;

  TaskBloc({required TaskRepository taskRepository})
      : _taskRepository = taskRepository,
        super(const TaskInitial()) {
    on<LoadTodayTasksEvent>(_onLoadTodayTasks);
    on<LoadTasksForDateEvent>(_onLoadTasksForDate);
    on<CreateTaskEvent>(_onCreate);
    on<UpdateTaskEvent>(_onUpdate);
    on<CompleteTaskEvent>(_onComplete);
    on<DeleteTaskEvent>(_onDelete);
    on<HandleOverdueTasksEvent>(_onHandleOverdue);

    // Completion with details handlers
    on<CompleteTaskWithDetailsEvent>(_onCompleteWithDetails);
    on<UncompleteTaskEvent>(_onUncomplete);

    // Assignment handlers
    on<AssignTaskEvent>(_onAssignTask);
    on<UpdateAssignmentEvent>(_onUpdateAssignment);
    on<LoadAssignedTasksEvent>(_onLoadAssignedTasks);
    on<LoadTasksAssignedByUserEvent>(_onLoadTasksAssignedByUser);

    // Sub-tasks handlers
    on<AddSubTaskEvent>(_onAddSubTask);
    on<UpdateSubTaskEvent>(_onUpdateSubTask);
    on<DeleteSubTaskEvent>(_onDeleteSubTask);
    on<ToggleSubTaskEvent>(_onToggleSubTask);

    // Recurring tasks handlers
    on<CreateRecurringTaskEvent>(_onCreateRecurringTask);
    on<UpdateRecurringTaskEvent>(_onUpdateRecurringTask);
    on<DeleteRecurringTaskEvent>(_onDeleteRecurringTask);
  }

  Future<void> _onLoadTodayTasks(
    LoadTodayTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(const TaskLoading());
    try {
      await _taskRepository.handleOverdueTasks(event.userId);
      final tasks = await _taskRepository.getTodayTasks(event.userId);
      tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      emit(TaskLoaded(tasks: tasks, date: DateTime.now()));
    } catch (e) {
      emit(const TaskError(message: 'Failed to load tasks'));
    }
  }

  Future<void> _onLoadTasksForDate(
    LoadTasksForDateEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(const TaskLoading());
    try {
      final tasks =
          await _taskRepository.getTasksWithRecurrence(event.userId, event.date);
      tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      emit(TaskLoaded(tasks: tasks, date: event.date));
    } catch (e) {
      emit(const TaskError(message: 'Failed to load tasks'));
    }
  }

  Future<void> _onCreate(
    CreateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.createTask(event.task);
      emit(const TaskSuccess(message: 'Task created'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to create task'));
    }
  }

  Future<void> _onUpdate(
    UpdateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.updateTask(event.task);
      emit(const TaskSuccess(message: 'Task updated'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to update task'));
    }
  }

  Future<void> _onComplete(
    CompleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.completeTask(event.userId, event.taskId);
      emit(const TaskSuccess(message: 'Task completed'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to complete task'));
    }
  }

  Future<void> _onDelete(
    DeleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.deleteTask(event.taskId);
      emit(const TaskSuccess(message: 'Task deleted'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to delete task'));
    }
  }

  Future<void> _onHandleOverdue(
    HandleOverdueTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.handleOverdueTasks(event.userId);
    } catch (e) {
      // Fail silently
    }
  }

  // ============ Completion with Details Handlers ============

  Future<void> _onCompleteWithDetails(
    CompleteTaskWithDetailsEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.completeTaskWithDetails(
        event.taskId,
        event.completionDetails,
      );
      emit(const TaskSuccess(message: 'Task completed'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to complete task'));
    }
  }

  Future<void> _onUncomplete(
    UncompleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.uncompleteTask(event.taskId);
      emit(const TaskSuccess(message: 'Task uncompleted'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to uncomplete task'));
    }
  }

  // ============ Assignment Handlers ============

  Future<void> _onAssignTask(
    AssignTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      // Check assignment limit (max 10 active assignments)
      final activeCount = await _taskRepository.getActiveAssignmentCount(
        event.assignment.assignedTo,
      );

      if (activeCount >= 10) {
        emit(const TaskError(
          message: 'Assignment limit reached (max 10 active tasks)',
        ));
        return;
      }

      await _taskRepository.assignTask(event.taskId, event.assignment);
      emit(const TaskAssigned(message: 'Task assigned successfully'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to assign task'));
    }
  }

  Future<void> _onUpdateAssignment(
    UpdateAssignmentEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.updateAssignment(event.taskId, event.assignment);
      emit(const AssignmentUpdated(message: 'Assignment updated'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to update assignment'));
    }
  }

  Future<void> _onLoadAssignedTasks(
    LoadAssignedTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(const TaskLoading());
    try {
      final tasks = await _taskRepository.getAssignedTasks(event.userId);
      tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      emit(AssignedTasksLoaded(tasks: tasks));
    } catch (e) {
      emit(const TaskError(message: 'Failed to load assigned tasks'));
    }
  }

  Future<void> _onLoadTasksAssignedByUser(
    LoadTasksAssignedByUserEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(const TaskLoading());
    try {
      final tasks = await _taskRepository.getTasksAssignedByUser(event.userId);
      tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      emit(TasksAssignedByUserLoaded(tasks: tasks));
    } catch (e) {
      emit(const TaskError(message: 'Failed to load tasks assigned by user'));
    }
  }

  // ============ Sub-tasks Handlers ============

  Future<void> _onAddSubTask(
    AddSubTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.addSubTask(event.taskId, event.subTask);
      emit(const SubTaskAdded(message: 'Sub-task added'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to add sub-task'));
    }
  }

  Future<void> _onUpdateSubTask(
    UpdateSubTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.updateSubTask(event.taskId, event.subTask);
      emit(const SubTaskUpdated(message: 'Sub-task updated'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to update sub-task'));
    }
  }

  Future<void> _onDeleteSubTask(
    DeleteSubTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.deleteSubTask(event.taskId, event.subTaskId);
      emit(const SubTaskDeleted(message: 'Sub-task deleted'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to delete sub-task'));
    }
  }

  Future<void> _onToggleSubTask(
    ToggleSubTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.toggleSubTask(event.taskId, event.subTaskId);
      emit(const SubTaskToggled(message: 'Sub-task toggled'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to toggle sub-task'));
    }
  }

  // ============ Recurring Tasks Handlers ============

  Future<void> _onCreateRecurringTask(
    CreateRecurringTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.createRecurringTask(event.template);
      emit(const TaskSuccess(message: 'Recurring task created'));
    } catch (e) {
      emit(const TaskError(message: 'Failed to create recurring task'));
    }
  }

  Future<void> _onUpdateRecurringTask(
    UpdateRecurringTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.updateRecurringTask(
        event.taskId,
        event.updatedTask,
        event.updateFutureOnly,
      );
      emit(TaskSuccess(
        message: event.updateFutureOnly
            ? 'Updated this and all future tasks'
            : 'Task updated',
      ));
    } catch (e) {
      emit(const TaskError(message: 'Failed to update recurring task'));
    }
  }

  Future<void> _onDeleteRecurringTask(
    DeleteRecurringTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.deleteRecurringTask(
        event.taskId,
        event.deleteFutureOnly,
      );
      emit(TaskSuccess(
        message: event.deleteFutureOnly
            ? 'Deleted this and all future tasks'
            : 'Task deleted',
      ));
    } catch (e) {
      emit(const TaskError(message: 'Failed to delete recurring task'));
    }
  }
}
