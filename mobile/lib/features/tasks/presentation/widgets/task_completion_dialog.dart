import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../data/models/task_completion_details.dart';
import '../bloc/task_bloc.dart';

/// Dialog for completing a task with optional attachments
class TaskCompletionDialog extends StatefulWidget {
  final String taskId;
  final String userId;

  const TaskCompletionDialog({
    required this.taskId,
    required this.userId,
    super.key,
  });

  @override
  State<TaskCompletionDialog> createState() => _TaskCompletionDialogState();
}

class _TaskCompletionDialogState extends State<TaskCompletionDialog> {
  final _notesController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _contactPhoneController = TextEditingController();

  String? _selectedImagePath;
  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    _contactNameController.dispose();
    _contactPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green.shade600,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Complete Task / إتمام المهمة',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Notes Section
              Text(
                'Notes / ملاحظات (Optional)',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  hintText: 'Add any notes about completion...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note_alt_outlined),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Image Attachment Section
              Text(
                'Image Attachment / مرفق صورة (Optional)',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              if (_selectedImagePath != null)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(_selectedImagePath!),
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        backgroundColor: Colors.red,
                        radius: 16,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.close,
                            size: 18,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            setState(() => _selectedImagePath = null);
                          },
                        ),
                      ),
                    ),
                  ],
                )
              else
                OutlinedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('Add Image / إضافة صورة'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              const SizedBox(height: 16),

              // Contact Information Section
              Text(
                'Contact Information / معلومات الاتصال (Optional)',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _contactNameController,
                decoration: const InputDecoration(
                  hintText: 'Contact Name / اسم الشخص',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _contactPhoneController,
                decoration: const InputDecoration(
                  hintText: 'Phone Number / رقم الهاتف',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Cancel / إلغاء'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _completeTask,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      _isLoading
                          ? 'Completing...'
                          : 'Complete / إتمام',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImagePath = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _completeTask() async {
    setState(() => _isLoading = true);

    try {
      // TODO: Upload image to Firebase Storage and get URL
      // For now, we'll use the local path (in production, upload to Firebase Storage)
      String? imageUrl;
      if (_selectedImagePath != null) {
        // imageUrl = await _uploadImageToStorage(_selectedImagePath!);
        imageUrl = _selectedImagePath; // Temporary: use local path
      }

      final completionDetails = TaskCompletionDetails(
        completedAt: DateTime.now(),
        completedBy: widget.userId,
        imageUrl: imageUrl,
        contactName: _contactNameController.text.trim().isEmpty
            ? null
            : _contactNameController.text.trim(),
        contactPhone: _contactPhoneController.text.trim().isEmpty
            ? null
            : _contactPhoneController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (!mounted) return;

      context.read<TaskBloc>().add(
            CompleteTaskWithDetailsEvent(
              taskId: widget.taskId,
              details: completionDetails,
            ),
          );

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task completed successfully! / تم إتمام المهمة بنجاح!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error completing task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // TODO: Implement Firebase Storage upload
  // Future<String> _uploadImageToStorage(String imagePath) async {
  //   final file = File(imagePath);
  //   final fileName = '${widget.taskId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
  //   final ref = FirebaseStorage.instance
  //       .ref()
  //       .child('task_completions')
  //       .child(widget.userId)
  //       .child(fileName);
  //
  //   final uploadTask = await ref.putFile(file);
  //   return await uploadTask.ref.getDownloadURL();
  // }
}

/// Simple completion dialog without attachments
class SimpleTaskCompletionDialog extends StatelessWidget {
  final String taskId;
  final String userId;

  const SimpleTaskCompletionDialog({
    required this.taskId,
    required this.userId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade600),
          const SizedBox(width: 8),
          const Text('Complete Task?'),
        ],
      ),
      content: const Text(
        'Mark this task as completed? / هل تريد وضع علامة على هذه المهمة كمكتملة؟',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel / إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            final completionDetails = TaskCompletionDetails(
              completedAt: DateTime.now(),
              completedBy: userId,
            );

            context.read<TaskBloc>().add(
                  CompleteTaskWithDetailsEvent(
                    taskId: taskId,
                    details: completionDetails,
                  ),
                );

            Navigator.pop(context);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Task completed! / تم إتمام المهمة!'),
                backgroundColor: Colors.green,
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
          child: const Text('Complete / إتمام'),
        ),
      ],
    );
  }
}
