import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/sub_task.dart';
import '../bloc/task_bloc.dart';

/// Widget for displaying and managing sub-tasks (checklist) within a task
class SubTasksWidget extends StatefulWidget {
  final String taskId;
  final List<SubTask> subTasks;
  final bool canEdit;

  const SubTasksWidget({
    required this.taskId,
    required this.subTasks,
    this.canEdit = true,
    super.key,
  });

  @override
  State<SubTasksWidget> createState() => _SubTasksWidgetState();
}

class _SubTasksWidgetState extends State<SubTasksWidget> {
  final TextEditingController _newSubTaskController = TextEditingController();
  bool _isAddingSubTask = false;

  @override
  void dispose() {
    _newSubTaskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = widget.subTasks.where((st) => st.isDone).length;
    final totalCount = widget.subTasks.length;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with progress
            Row(
              children: [
                const Icon(Icons.checklist, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Sub-Tasks / المهام الفرعية',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                if (totalCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: completedCount == totalCount
                          ? Colors.green.shade100
                          : Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$completedCount / $totalCount',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: completedCount == totalCount
                            ? Colors.green.shade800
                            : Colors.blue.shade800,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Sub-tasks list
            if (widget.subTasks.isEmpty && !_isAddingSubTask)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No sub-tasks yet / لا توجد مهام فرعية',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              )
            else
              ...widget.subTasks.map((subTask) => _buildSubTaskTile(subTask)),

            // Add new sub-task UI
            if (_isAddingSubTask) _buildAddSubTaskField(),

            // Add button
            if (widget.canEdit && !_isAddingSubTask)
              TextButton.icon(
                onPressed: () => setState(() => _isAddingSubTask = true),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Sub-Task / إضافة مهمة فرعية'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubTaskTile(SubTask subTask) {
    return Dismissible(
      key: Key(subTask.id),
      direction: widget.canEdit
          ? DismissDirection.endToStart
          : DismissDirection.none,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Sub-Task / حذف مهمة فرعية'),
            content: const Text(
              'Are you sure you want to delete this sub-task? / هل أنت متأكد من حذف هذه المهمة الفرعية؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel / إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete / حذف'),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        context.read<TaskBloc>().add(
              DeleteSubTaskEvent(
                taskId: widget.taskId,
                subTaskId: subTask.id,
              ),
            );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sub-task deleted / تم حذف المهمة الفرعية'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: CheckboxListTile(
        value: subTask.isDone,
        onChanged: widget.canEdit
            ? (value) {
                context.read<TaskBloc>().add(
                      ToggleSubTaskEvent(
                        taskId: widget.taskId,
                        subTaskId: subTask.id,
                      ),
                    );
              }
            : null,
        title: Text(
          subTask.title,
          style: TextStyle(
            decoration: subTask.isDone ? TextDecoration.lineThrough : null,
            color: subTask.isDone ? Colors.grey : null,
          ),
        ),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        dense: true,
      ),
    );
  }

  Widget _buildAddSubTaskField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _newSubTaskController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Enter sub-task title / أدخل عنوان المهمة الفرعية',
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _addSubTask(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _addSubTask,
            icon: const Icon(Icons.check, color: Colors.green),
            tooltip: 'Add / إضافة',
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _isAddingSubTask = false;
                _newSubTaskController.clear();
              });
            },
            icon: const Icon(Icons.close, color: Colors.red),
            tooltip: 'Cancel / إلغاء',
          ),
        ],
      ),
    );
  }

  void _addSubTask() {
    final title = _newSubTaskController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a title / يرجى إدخال عنوان',
          ),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final newSubTask = SubTask(
      id: const Uuid().v4(),
      title: title,
      isDone: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    context.read<TaskBloc>().add(
          AddSubTaskEvent(
            taskId: widget.taskId,
            subTask: newSubTask,
          ),
        );

    setState(() {
      _isAddingSubTask = false;
      _newSubTaskController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sub-task added / تمت إضافة المهمة الفرعية'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
