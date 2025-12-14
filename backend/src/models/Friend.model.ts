import mongoose, { Schema } from 'mongoose';
import { IFriend, FriendStatus } from '../types/friend.types';

const FriendSchema = new Schema<IFriend>(
  {
    senderId: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    receiverId: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    status: {
      type: String,
      enum: Object.values(FriendStatus),
      default: FriendStatus.PENDING,
    },
  },
  {
    timestamps: true,
  }
);

// Compound index to prevent duplicate friend requests
FriendSchema.index({ senderId: 1, receiverId: 1 }, { unique: true });

// Index for querying by status
FriendSchema.index({ status: 1 });

export const Friend = mongoose.model<IFriend>('Friend', FriendSchema);
