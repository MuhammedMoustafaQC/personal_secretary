import { Document, Types } from 'mongoose';

export enum FriendStatus {
  PENDING = 'pending',
  ACCEPTED = 'accepted',
  REJECTED = 'rejected',
  BLOCKED = 'blocked',
}

export interface IFriend extends Document {
  senderId: Types.ObjectId;
  receiverId: Types.ObjectId;
  status: FriendStatus;
  createdAt: Date;
  updatedAt: Date;
}
