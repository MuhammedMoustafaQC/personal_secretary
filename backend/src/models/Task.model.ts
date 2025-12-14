import mongoose, { Schema, Types } from 'mongoose';
import { ITask, ISubTask, TaskCategory, TaskPriority, AssignmentStatus } from '../types/task.types';

const SubTaskSchema = new Schema<ISubTask>(
  {
    title: {
      type: String,
      required: true,
      trim: true,
    },
    isCompleted: {
      type: Boolean,
      default: false,
    },
    addedBy: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
  },
  { timestamps: true }
);

const TaskSchema = new Schema<ITask>(
  {
    userId: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    title: {
      type: String,
      required: [true, 'Title is required'],
      trim: true,
      maxlength: [200, 'Title cannot exceed 200 characters'],
    },
    description: {
      type: String,
      trim: true,
      maxlength: [1000, 'Description cannot exceed 1000 characters'],
    },
    category: {
      type: String,
      enum: Object.values(TaskCategory),
      default: TaskCategory.OTHER,
    },
    priority: {
      type: String,
      enum: Object.values(TaskPriority),
      default: TaskPriority.MEDIUM,
    },
    dueDate: {
      type: Date,
      required: [true, 'Due date is required'],
      index: true,
    },
    dueTime: {
      type: String,
      match: [/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/, 'Invalid time format (HH:mm)'],
    },
    reminderEnabled: {
      type: Boolean,
      default: false,
    },
    reminderTime: {
      type: Date,
    },
    isRecurring: {
      type: Boolean,
      default: false,
    },
    recurrencePattern: {
      type: String,
      enum: ['daily', 'weekly', 'monthly', 'yearly'],
    },
    recurrenceInterval: {
      type: Number,
      min: 1,
    },
    recurrenceEndDate: {
      type: Date,
    },
    recurrenceGroupId: {
      type: String,
      index: true,
    },
    isAssigned: {
      type: Boolean,
      default: false,
    },
    assignedBy: {
      type: Schema.Types.ObjectId,
      ref: 'User',
    },
    assignedTo: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      index: true,
    },
    assignmentStatus: {
      type: String,
      enum: Object.values(AssignmentStatus),
    },
    isCompleted: {
      type: Boolean,
      default: false,
    },
    completedAt: {
      type: Date,
    },
    completionImageUrl: {
      type: String,
    },
    completionContactName: {
      type: String,
      trim: true,
    },
    completionContactPhone: {
      type: String,
      trim: true,
    },
    completionNotes: {
      type: String,
      trim: true,
      maxlength: [500, 'Completion notes cannot exceed 500 characters'],
    },
    subTasks: [SubTaskSchema],
  },
  {
    timestamps: true,
  }
);

// Indexes for better query performance
TaskSchema.index({ userId: 1, dueDate: 1 });
TaskSchema.index({ userId: 1, isCompleted: 1 });
TaskSchema.index({ assignedTo: 1, assignmentStatus: 1 });

// Method to check if user can edit task
TaskSchema.methods.canEditBy = function (userId: string): boolean {
  const userIdObj = new Types.ObjectId(userId);
  return this.userId.equals(userIdObj) ||
         (this.assignedTo && this.assignedTo.equals(userIdObj));
};

// Method to check if user can add subtask
TaskSchema.methods.canAddSubTask = function (userId: string): boolean {
  const userIdObj = new Types.ObjectId(userId);
  return this.userId.equals(userIdObj) ||
         (this.assignedTo && this.assignedTo.equals(userIdObj) && this.assignmentStatus === AssignmentStatus.ACCEPTED);
};

export const Task = mongoose.model<ITask>('Task', TaskSchema);
