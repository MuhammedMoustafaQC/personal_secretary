import { Response } from 'express';
import { Task } from '../models/Task.model';
import { AuthRequest } from '../middlewares/auth.middleware';
import { startOfDay, endOfDay } from 'date-fns';

export class TaskController {
  static async createTask(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const taskData = {
        ...req.body,
        userId,
      };

      const task = await Task.create(taskData);

      res.status(201).json({
        message: 'Task created successfully',
        task,
      });
    } catch (error: any) {
      console.error('Create task error:', error);
      res.status(500).json({ message: 'Failed to create task', error: error.message });
    }
  }

  static async getTasks(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { date, isCompleted, category, priority, search } = req.query;

      const query: any = {
        $or: [
          { userId },
          { assignedTo: userId },
        ],
      };

      if (date) {
        const dateObj = new Date(date as string);
        query.dueDate = {
          $gte: startOfDay(dateObj),
          $lte: endOfDay(dateObj),
        };
      }

      if (isCompleted !== undefined) {
        query.isCompleted = isCompleted === 'true';
      }

      if (category) {
        query.category = category;
      }

      if (priority) {
        query.priority = priority;
      }

      if (search) {
        query.$or = [
          { title: { $regex: search, $options: 'i' } },
          { description: { $regex: search, $options: 'i' } },
        ];
      }

      const tasks = await Task.find(query)
        .populate('userId', 'name email profileImage')
        .populate('assignedBy', 'name email')
        .populate('assignedTo', 'name email')
        .sort({ dueDate: 1, createdAt: -1 });

      res.json({ tasks });
    } catch (error: any) {
      console.error('Get tasks error:', error);
      res.status(500).json({ message: 'Failed to get tasks', error: error.message });
    }
  }

  static async getTaskById(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { id } = req.params;

      const task = await Task.findById(id)
        .populate('userId', 'name email profileImage')
        .populate('assignedBy', 'name email')
        .populate('assignedTo', 'name email')
        .populate('subTasks.addedBy', 'name email');

      if (!task) {
        res.status(404).json({ message: 'Task not found' });
        return;
      }

      if (!task.userId.equals(userId) && (!task.assignedTo || !task.assignedTo._id.equals(userId))) {
        res.status(403).json({ message: 'Not authorized to view this task' });
        return;
      }

      res.json({ task });
    } catch (error: any) {
      console.error('Get task error:', error);
      res.status(500).json({ message: 'Failed to get task', error: error.message });
    }
  }

  static async updateTask(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { id } = req.params;

      const task = await Task.findById(id);

      if (!task) {
        res.status(404).json({ message: 'Task not found' });
        return;
      }

      if (!task.canEditBy(userId.toString())) {
        res.status(403).json({ message: 'Not authorized to edit this task' });
        return;
      }

      Object.assign(task, req.body);
      await task.save();

      res.json({
        message: 'Task updated successfully',
        task,
      });
    } catch (error: any) {
      console.error('Update task error:', error);
      res.status(500).json({ message: 'Failed to update task', error: error.message });
    }
  }

  static async deleteTask(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { id } = req.params;

      const task = await Task.findById(id);

      if (!task) {
        res.status(404).json({ message: 'Task not found' });
        return;
      }

      if (!task.userId.equals(userId)) {
        res.status(403).json({ message: 'Only task owner can delete' });
        return;
      }

      await task.deleteOne();

      res.json({ message: 'Task deleted successfully' });
    } catch (error: any) {
      console.error('Delete task error:', error);
      res.status(500).json({ message: 'Failed to delete task', error: error.message });
    }
  }

  static async completeTask(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { id } = req.params;
      const { completionImageUrl, completionContactName, completionContactPhone, completionNotes } = req.body;

      const task = await Task.findById(id);

      if (!task) {
        res.status(404).json({ message: 'Task not found' });
        return;
      }

      if (!task.canEditBy(userId.toString())) {
        res.status(403).json({ message: 'Not authorized to complete this task' });
        return;
      }

      task.isCompleted = true;
      task.completedAt = new Date();
      if (completionImageUrl) task.completionImageUrl = completionImageUrl;
      if (completionContactName) task.completionContactName = completionContactName;
      if (completionContactPhone) task.completionContactPhone = completionContactPhone;
      if (completionNotes) task.completionNotes = completionNotes;

      await task.save();

      res.json({
        message: 'Task completed successfully',
        task,
      });
    } catch (error: any) {
      console.error('Complete task error:', error);
      res.status(500).json({ message: 'Failed to complete task', error: error.message });
    }
  }

  static async addSubTask(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { id } = req.params;
      const { title } = req.body;

      const task = await Task.findById(id);

      if (!task) {
        res.status(404).json({ message: 'Task not found' });
        return;
      }

      if (!task.canAddSubTask(userId.toString())) {
        res.status(403).json({ message: 'Not authorized to add subtask' });
        return;
      }

      task.subTasks.push({
        _id: new (require('mongoose').Types.ObjectId)(),
        title,
        isCompleted: false,
        addedBy: userId,
        createdAt: new Date(),
      });

      await task.save();

      res.status(201).json({
        message: 'Subtask added successfully',
        task,
      });
    } catch (error: any) {
      console.error('Add subtask error:', error);
      res.status(500).json({ message: 'Failed to add subtask', error: error.message });
    }
  }

  static async toggleSubTask(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { id, subTaskId } = req.params;

      const task = await Task.findById(id);

      if (!task) {
        res.status(404).json({ message: 'Task not found' });
        return;
      }

      if (!task.canEditBy(userId.toString())) {
        res.status(403).json({ message: 'Not authorized' });
        return;
      }

      const subTask = task.subTasks.id(subTaskId);

      if (!subTask) {
        res.status(404).json({ message: 'Subtask not found' });
        return;
      }

      subTask.isCompleted = !subTask.isCompleted;
      await task.save();

      res.json({
        message: 'Subtask updated successfully',
        task,
      });
    } catch (error: any) {
      console.error('Toggle subtask error:', error);
      res.status(500).json({ message: 'Failed to toggle subtask', error: error.message });
    }
  }

  static async getTodayTasks(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const today = new Date();

      const tasks = await Task.find({
        $or: [{ userId }, { assignedTo: userId }],
        dueDate: {
          $gte: startOfDay(today),
          $lte: endOfDay(today),
        },
      })
        .populate('userId', 'name email profileImage')
        .populate('assignedBy', 'name email')
        .populate('assignedTo', 'name email')
        .sort({ dueTime: 1 });

      res.json({ tasks });
    } catch (error: any) {
      console.error('Get today tasks error:', error);
      res.status(500).json({ message: 'Failed to get today tasks', error: error.message });
    }
  }

  static async getOverdueTasks(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const today = new Date();

      const tasks = await Task.find({
        $or: [{ userId }, { assignedTo: userId }],
        dueDate: { $lt: startOfDay(today) },
        isCompleted: false,
      })
        .populate('userId', 'name email profileImage')
        .populate('assignedBy', 'name email')
        .populate('assignedTo', 'name email')
        .sort({ dueDate: 1 });

      res.json({ tasks });
    } catch (error: any) {
      console.error('Get overdue tasks error:', error);
      res.status(500).json({ message: 'Failed to get overdue tasks', error: error.message });
    }
  }
}
