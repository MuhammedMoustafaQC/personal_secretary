import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/task_bloc.dart';
import '../../data/models/task_model.dart';
import 'add_task_page.dart';

class TasksPage extends StatefulWidget {
  final String userId;

  const TasksPage({required this.userId, super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    context.read<TaskBloc>().add(
      LoadTodayTasksEvent(userId: widget.userId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks / المهام'),
        centerTitle: true,
      ),
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.read<TaskBloc>().add(
              LoadTodayTasksEvent(userId: widget.userId),
            );
          } else if (state is TaskError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is TaskError) {
              return Center(child: Text(state.message));
            }

            if (state is TaskLoaded) {
              final tasks = state.tasks;
              final todayTasks = tasks.where((t) => t.isToday).toList();
              final overdueTasks =
                  tasks.where((t) => t.isOverdueNow).toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Date navigation
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () {
                              setState(() {
                                _selectedDate = _selectedDate
                                    .subtract(const Duration(days: 1));
                              });
                              context.read<TaskBloc>().add(
                                LoadTasksForDateEvent(
                                  userId: widget.userId,
                                  date: _selectedDate,
                                ),
                              );
                            },
                          ),
                          Text(
                            '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                            style:
                                Theme.of(context).textTheme.titleMedium,
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_forward),
                            onPressed: () {
                              setState(() {
                                _selectedDate =
                                    _selectedDate.add(const Duration(days: 1));
                              });
                              context.read<TaskBloc>().add(
                                LoadTasksForDateEvent(
                                  userId: widget.userId,
                                  date: _selectedDate,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Overdue section
                  if (overdueTasks.isNotEmpty) ...[
                    _buildSectionHeader(
                      'Overdue / متأخرة',
                      overdueTasks.length.toString(),
                      Colors.red,
                    ),
                    ..._buildTaskList(context, overdueTasks),
                    const SizedBox(height: 16),
                  ],

                  // Today section
                  _buildSectionHeader(
                    'Today / اليوم',
                    todayTasks.length.toString(),
                    Colors.blue,
                  ),
                  if (todayTasks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text('No tasks for today / لا توجد مهام لليوم'),
                      ),
                    )
                  else
                    ..._buildTaskList(context, todayTasks),
                ],
              );
            }

            return const Center(child: Text('No data'));
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddTaskPage(userId: widget.userId),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTaskList(BuildContext context, List<TaskModel> tasks) {
    return tasks.map((task) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          elevation: 2,
          child: ListTile(
            leading: Checkbox(
              value: task.status == 'done',
              onChanged: (value) {
                if (value == true) {
                  context.read<TaskBloc>().add(
                    CompleteTaskEvent(
                      userId: widget.userId,
                      taskId: task.id,
                    ),
                  );
                }
              },
            ),
            title: Text(
              task.title,
              style: TextStyle(
                decoration: task.status == 'done'
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (task.description != null &&
                    task.description!.isNotEmpty)
                  Text(task.description!),
                Row(
                  children: [
                    if (task.priority != null)
                      Chip(
                        label: Text(task.priority ?? ''),
                        labelStyle: const TextStyle(fontSize: 10),
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ),
                    const SizedBox(width: 8),
                    if (task.categoryId != null)
                      Chip(
                        label: Text(task.categoryId ?? ''),
                        labelStyle: const TextStyle(fontSize: 10),
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ),
                  ],
                ),
              ],
            ),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: const Text('Delete'),
                  onTap: () {
                    context.read<TaskBloc>().add(
                      DeleteTaskEvent(taskId: task.id),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }
}
