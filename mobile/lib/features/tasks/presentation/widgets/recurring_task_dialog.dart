import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/task_model.dart';
import '../bloc/task_bloc.dart';

/// Dialog for editing or deleting recurring tasks
class RecurringTaskEditDialog extends StatefulWidget {
  final TaskModel task;

  const RecurringTaskEditDialog({
    required this.task,
    super.key,
  });

  @override
  State<RecurringTaskEditDialog> createState() =>
      _RecurringTaskEditDialogState();
}

class _RecurringTaskEditDialogState extends State<RecurringTaskEditDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late String _priority;
  late String _categoryId;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController =
        TextEditingController(text: widget.task.description ?? '');
    _priority = widget.task.priority;
    _categoryId = widget.task.categoryId ?? 'Work';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.repeat, color: Colors.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Edit Recurring Task / تعديل المهمة المتكررة',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This is a recurring task. Choose whether to update only this instance or all future instances.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Title
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title / العنوان',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 12),

            // Description
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description / الوصف',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),

            // Priority
            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: const InputDecoration(
                labelText: 'Priority / الأولوية',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag),
              ),
              items: ['low', 'medium', 'high']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => _priority = value ?? 'medium'),
            ),
            const SizedBox(height: 12),

            // Category
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Category / التصنيف',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: ['Work', 'Personal', 'Health', 'Finance']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) =>
                  setState(() => _categoryId = value ?? 'Work'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel / إلغاء'),
        ),
        TextButton(
          onPressed: () => _showUpdateOptions(context),
          child: const Text('Update / تحديث'),
        ),
      ],
    );
  }

  void _showUpdateOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Update Options / خيارات التحديث'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How would you like to apply this update? / كيف تريد تطبيق هذا التحديث؟',
            ),
            const SizedBox(height: 16),
            _buildOptionTile(
              context: dialogContext,
              icon: Icons.event,
              title: 'This Instance Only / هذه المهمة فقط',
              subtitle: 'Update only this occurrence',
              onTap: () {
                _updateTask(dialogContext, updateFutureOnly: false);
              },
            ),
            const SizedBox(height: 8),
            _buildOptionTile(
              context: dialogContext,
              icon: Icons.event_repeat,
              title: 'All Future Instances / كل المهام المستقبلية',
              subtitle: 'Update this and all upcoming occurrences',
              onTap: () {
                _updateTask(dialogContext, updateFutureOnly: true);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }

  void _updateTask(BuildContext dialogContext, {required bool updateFutureOnly}) {
    final updatedTask = widget.task.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _priority,
      categoryId: _categoryId,
      updatedAt: DateTime.now(),
    );

    context.read<TaskBloc>().add(
          UpdateRecurringTaskEvent(
            taskId: widget.task.id,
            updatedTask: updatedTask,
            updateFutureOnly: updateFutureOnly,
          ),
        );

    // Close both dialogs
    Navigator.pop(dialogContext); // Close options dialog
    Navigator.pop(context); // Close edit dialog

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updateFutureOnly
              ? 'All future instances updated / تم تحديث كل المهام المستقبلية'
              : 'Task updated / تم تحديث المهمة',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }
}

/// Dialog for deleting recurring tasks
class RecurringTaskDeleteDialog extends StatelessWidget {
  final TaskModel task;

  const RecurringTaskDeleteDialog({
    required this.task,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.delete_forever, color: Colors.red),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Delete Recurring Task / حذف المهمة المتكررة'),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This is a recurring task. Choose how to delete it:',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          _buildDeleteOption(
            context: context,
            icon: Icons.event,
            title: 'Delete This Instance Only / حذف هذه المهمة فقط',
            subtitle: 'Remove only this occurrence',
            onTap: () => _deleteTask(context, deleteFutureOnly: false),
          ),
          const SizedBox(height: 12),
          _buildDeleteOption(
            context: context,
            icon: Icons.event_repeat,
            title: 'Delete All Future Instances / حذف كل المهام المستقبلية',
            subtitle: 'Remove this and all upcoming occurrences',
            onTap: () => _deleteTask(context, deleteFutureOnly: true),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel / إلغاء'),
        ),
      ],
    );
  }

  Widget _buildDeleteOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red.shade200),
          borderRadius: BorderRadius.circular(8),
          color: Colors.red.shade50,
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.red.shade700),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade900,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.red.shade700),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.red.shade700),
          ],
        ),
      ),
    );
  }

  void _deleteTask(BuildContext context, {required bool deleteFutureOnly}) {
    // Show confirmation
    showDialog(
      context: context,
      builder: (confirmContext) => AlertDialog(
        title: const Text('Confirm Delete / تأكيد الحذف'),
        content: Text(
          deleteFutureOnly
              ? 'Are you sure you want to delete all future instances of this task? / هل أنت متأكد من حذف كل المهام المستقبلية؟'
              : 'Are you sure you want to delete this task? / هل أنت متأكد من حذف هذه المهمة؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(confirmContext),
            child: const Text('Cancel / إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskBloc>().add(
                    DeleteRecurringTaskEvent(
                      taskId: task.id,
                      deleteFutureOnly: deleteFutureOnly,
                    ),
                  );

              // Close all dialogs
              Navigator.pop(confirmContext); // Close confirmation
              Navigator.pop(context); // Close delete options dialog

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    deleteFutureOnly
                        ? 'All future instances deleted / تم حذف كل المهام المستقبلية'
                        : 'Task deleted / تم حذف المهمة',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete / حذف'),
          ),
        ],
      ),
    );
  }
}
