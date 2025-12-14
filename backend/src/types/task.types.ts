import { Document, Types } from 'mongoose';

export enum TaskCategory {
  WORK = 'work',
  PERSONAL = 'personal',
  SHOPPING = 'shopping',
  HEALTH = 'health',
  EDUCATION = 'education',
  OTHER = 'other',
}

export enum TaskPriority {
  LOW = 'low',
  MEDIUM = 'medium',
  HIGH = 'high',
}

export enum AssignmentStatus {
  PENDING = 'pending',
  ACCEPTED = 'accepted',
  REJECTED = 'rejected',
}

export interface ISubTask {
  _id: Types.ObjectId;
  title: string;
  isCompleted: boolean;
  addedBy: Types.ObjectId;
  createdAt: Date;
}

export interface ITask extends Document {
  userId: Types.ObjectId;
  title: string;
  description?: string;
  category: TaskCategory;
  priority: TaskPriority;
  dueDate: Date;
  dueTime?: string;
  reminderEnabled: boolean;
  reminderTime?: Date;
  isRecurring: boolean;
  recurrencePattern?: 'daily' | 'weekly' | 'monthly' | 'yearly';
  recurrenceInterval?: number;
  recurrenceEndDate?: Date;
  recurrenceGroupId?: string;
  isAssigned: boolean;
  assignedBy?: Types.ObjectId;
  assignedTo?: Types.ObjectId;
  assignmentStatus?: AssignmentStatus;
  isCompleted: boolean;
  completedAt?: Date;
  completionImageUrl?: string;
  completionContactName?: string;
  completionContactPhone?: string;
  completionNotes?: string;
  subTasks: ISubTask[];
  createdAt: Date;
  updatedAt: Date;

  // Methods
  canEditBy(userId: string): boolean;
  canAddSubTask(userId: string): boolean;
}
