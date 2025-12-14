import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../bloc/task_bloc.dart';
import '../../data/models/task_model.dart';

class AddTaskPage extends StatefulWidget {
  final String userId;

  const AddTaskPage({required this.userId, super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedTime = '09:00';
  String _selectedPriority = 'medium';
  String _selectedCategory = 'Work';
  String _recurrenceType = 'once';
  final List<int> _selectedDaysOfWeek = [DateTime.now().weekday];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Task / إضافة مهمة'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title / عنوان المهمة',
                prefixIcon: Icon(Icons.task_alt),
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Title is required' : null,
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description / الوصف',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Due Date
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(
                '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
              ),
              subtitle: const Text('Due Date / تاريخ الاستحقاق'),
              trailing: const Icon(Icons.edit),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                }
              },
            ),
            const SizedBox(height: 16),

            // Due Time
            ListTile(
              leading: const Icon(Icons.access_time),
              title: Text(_selectedTime),
              subtitle: const Text('Time / الوقت'),
              trailing: const Icon(Icons.edit),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: int.parse(_selectedTime.split(':')[0]),
                    minute: int.parse(_selectedTime.split(':')[1]),
                  ),
                );
                if (picked != null) {
                  setState(() =>
                      _selectedTime =
                          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
                }
              },
            ),
            const SizedBox(height: 16),

            // Priority
            DropdownButtonFormField<String>(
              initialValue: _selectedPriority,
              decoration: const InputDecoration(
                labelText: 'Priority / الأولوية',
                prefixIcon: Icon(Icons.flag),
                border: OutlineInputBorder(),
              ),
              items: ['low', 'medium', 'high']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) =>
                  setState(() => _selectedPriority = value ?? 'medium'),
            ),
            const SizedBox(height: 16),

            // Category
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category / التصنيف',
                prefixIcon: Icon(Icons.category),
                border: OutlineInputBorder(),
              ),
              items: ['Work', 'Personal', 'Health', 'Finance']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) =>
                  setState(() => _selectedCategory = value ?? 'Work'),
            ),
            const SizedBox(height: 16),

            // Recurrence
            DropdownButtonFormField<String>(
              initialValue: _recurrenceType,
              decoration: const InputDecoration(
                labelText: 'Repeat / التكرار',
                prefixIcon: Icon(Icons.repeat),
                border: OutlineInputBorder(),
              ),
              items: ['once', 'daily', 'weekly', 'monthly', 'yearly']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => _recurrenceType = value ?? 'once'),
            ),
            const SizedBox(height: 16),

            // Days of Week (if weekly)
            if (_recurrenceType == 'weekly')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Days / اختر الأيام',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                        .asMap()
                        .entries
                        .map((e) {
                      final dayNum = e.key + 1;
                      final isSelected = _selectedDaysOfWeek.contains(dayNum);
                      return FilterChip(
                        label: Text(e.value),
                        selected: isSelected,
                        onSelected: (value) {
                          setState(() {
                            if (value) {
                              _selectedDaysOfWeek.add(dayNum);
                            } else {
                              _selectedDaysOfWeek.remove(dayNum);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              ),

            // Create Button
            ElevatedButton.icon(
              onPressed: _createTask,
              icon: const Icon(Icons.add),
              label: const Text('Create Task / إنشاء مهمة'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _createTask() {
    if (_formKey.currentState!.validate()) {
      final recurrence = RecurrenceRule(
        type: _recurrenceType,
        daysOfWeek:
            _recurrenceType == 'weekly' ? _selectedDaysOfWeek : null,
      );

      final task = TaskModel(
        id: const Uuid().v4(),
        userId: widget.userId,
        title: _titleController.text,
        description: _descriptionController.text,
        dueDate: _selectedDate,
        dueTime: _selectedTime,
        status: 'open',
        priority: _selectedPriority,
        categoryId: _selectedCategory,
        recurrence: recurrence,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      context.read<TaskBloc>().add(CreateTaskEvent(task: task));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task created successfully')),
      );

      Navigator.pop(context);
    }
  }
}
