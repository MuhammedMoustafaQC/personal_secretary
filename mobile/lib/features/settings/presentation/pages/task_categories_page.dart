import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/settings_bloc_new.dart';

class TaskCategoriesPage extends StatefulWidget {
  final String userId;
  final List<String> initialCategories;

  const TaskCategoriesPage({
    required this.userId,
    required this.initialCategories,
    super.key,
  });

  @override
  State<TaskCategoriesPage> createState() => _TaskCategoriesPageState();
}

class _TaskCategoriesPageState extends State<TaskCategoriesPage> {
  late List<String> _categories;
  late TextEditingController _categoryController;

  @override
  void initState() {
    super.initState();
    _categories = List.from(widget.initialCategories);
    _categoryController = TextEditingController();
  }

  @override
  void dispose() {
    _categoryController.dispose();
    super.dispose();
  }

  void _addCategory() {
    _categoryController.clear();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Category / إضافة تصنيف'),
          content: TextField(
            controller: _categoryController,
            decoration: const InputDecoration(
              hintText: 'Enter category name / أدخل اسم التصنيف',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel / إلغاء'),
            ),
            TextButton(
              onPressed: () {
                if (_categoryController.text.isNotEmpty) {
                  setState(() {
                    _categories.add(_categoryController.text);
                  });
                  context.read<SettingsBloc>().add(
                    UpdateTaskCategoriesEvent(
                      userId: widget.userId,
                      categories: _categories,
                    ),
                  );
                  Navigator.pop(dialogContext);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Category added successfully'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                }
              },
              child: const Text('Add / إضافة'),
            ),
          ],
        );
      },
    );
  }

  void _editCategory(int index) {
    _categoryController.text = _categories[index];
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Category / تعديل التصنيف'),
          content: TextField(
            controller: _categoryController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel / إلغاء'),
            ),
            TextButton(
              onPressed: () {
                if (_categoryController.text.isNotEmpty) {
                  setState(() {
                    _categories[index] = _categoryController.text;
                  });
                  context.read<SettingsBloc>().add(
                    UpdateTaskCategoriesEvent(
                      userId: widget.userId,
                      categories: _categories,
                    ),
                  );
                  Navigator.pop(dialogContext);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Category updated successfully'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                }
              },
              child: const Text('Update / تحديث'),
            ),
          ],
        );
      },
    );
  }

  void _deleteCategory(int index) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Category / حذف التصنيف'),
          content: Text(
            'Are you sure you want to delete "${_categories[index]}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel / إلغاء'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _categories.removeAt(index);
                });
                context.read<SettingsBloc>().add(
                  UpdateTaskCategoriesEvent(
                    userId: widget.userId,
                    categories: _categories,
                  ),
                );
                Navigator.pop(dialogContext);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Category deleted successfully'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: const Text('Delete / حذف', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Categories / تصنيفات المهام'),
        centerTitle: true,
      ),
      body: _categories.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.category_outlined, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No categories yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _addCategory,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Category'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.category),
                    title: Text(_categories[index]),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          child: const Text('Edit / تعديل'),
                          onTap: () {
                            Future.delayed(Duration.zero, () {
                              _editCategory(index);
                            });
                          },
                        ),
                        PopupMenuItem(
                          child: const Text('Delete / حذف', style: TextStyle(color: Colors.red)),
                          onTap: () {
                            Future.delayed(Duration.zero, () {
                              _deleteCategory(index);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCategory,
        child: const Icon(Icons.add),
      ),
    );
  }
}
