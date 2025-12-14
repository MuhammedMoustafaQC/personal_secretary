import { Document } from 'mongoose';

export interface IUser extends Document {
  name: string;
  email: string;
  phone: string;
  password: string;
  profileImage?: string;
  fcmToken?: string;
  isActive: boolean;
  isSuspended: boolean;
  suspensionEndDate?: Date;
  suspensionCount: number;
  createdAt: Date;
  updatedAt: Date;

  // Methods
  comparePassword(plainPassword: string): Promise<boolean>;
  generateAuthToken(): string;
}
