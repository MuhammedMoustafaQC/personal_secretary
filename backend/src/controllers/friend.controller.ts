import { Response } from 'express';
import { Friend } from '../models/Friend.model';
import { User } from '../models/User.model';
import { AuthRequest } from '../middlewares/auth.middleware';
import { FriendStatus } from '../types/friend.types';

export class FriendController {
  static async sendFriendRequest(req: AuthRequest, res: Response): Promise<void> {
    try {
      const senderId = req.user._id;
      const { receiverId } = req.body;

      if (senderId.toString() === receiverId) {
        res.status(400).json({ message: 'Cannot send friend request to yourself' });
        return;
      }

      const receiver = await User.findById(receiverId);
      if (!receiver) {
        res.status(404).json({ message: 'User not found' });
        return;
      }

      const existingRequest = await Friend.findOne({
        $or: [
          { senderId, receiverId },
          { senderId: receiverId, receiverId: senderId },
        ],
      });

      if (existingRequest) {
        res.status(400).json({ message: 'Friend request already exists' });
        return;
      }

      const friendRequest = await Friend.create({
        senderId,
        receiverId,
        status: FriendStatus.PENDING,
      });

      const populatedRequest = await Friend.findById(friendRequest._id)
        .populate('senderId', 'name email profileImage')
        .populate('receiverId', 'name email profileImage');

      res.status(201).json({
        message: 'Friend request sent successfully',
        friendRequest: populatedRequest,
      });
    } catch (error: any) {
      console.error('Send friend request error:', error);
      res.status(500).json({ message: 'Failed to send friend request', error: error.message });
    }
  }

  static async getFriendRequests(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { type } = req.query;

      let query: any = {};

      if (type === 'received') {
        query = { receiverId: userId, status: FriendStatus.PENDING };
      } else if (type === 'sent') {
        query = { senderId: userId, status: FriendStatus.PENDING };
      } else {
        query = {
          $or: [
            { receiverId: userId, status: FriendStatus.PENDING },
            { senderId: userId, status: FriendStatus.PENDING },
          ],
        };
      }

      const requests = await Friend.find(query)
        .populate('senderId', 'name email profileImage')
        .populate('receiverId', 'name email profileImage')
        .sort({ createdAt: -1 });

      res.json({ requests });
    } catch (error: any) {
      console.error('Get friend requests error:', error);
      res.status(500).json({ message: 'Failed to get friend requests', error: error.message });
    }
  }

  static async respondToFriendRequest(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { id } = req.params;
      const { action } = req.body;

      const friendRequest = await Friend.findById(id);

      if (!friendRequest) {
        res.status(404).json({ message: 'Friend request not found' });
        return;
      }

      if (!friendRequest.receiverId.equals(userId)) {
        res.status(403).json({ message: 'Not authorized to respond to this request' });
        return;
      }

      if (friendRequest.status !== FriendStatus.PENDING) {
        res.status(400).json({ message: 'Request already responded to' });
        return;
      }

      if (action === 'accept') {
        friendRequest.status = FriendStatus.ACCEPTED;
      } else if (action === 'reject') {
        friendRequest.status = FriendStatus.REJECTED;
      } else {
        res.status(400).json({ message: 'Invalid action' });
        return;
      }

      await friendRequest.save();

      const populatedRequest = await Friend.findById(friendRequest._id)
        .populate('senderId', 'name email profileImage')
        .populate('receiverId', 'name email profileImage');

      res.json({
        message: `Friend request ${action}ed successfully`,
        friendRequest: populatedRequest,
      });
    } catch (error: any) {
      console.error('Respond to friend request error:', error);
      res.status(500).json({ message: 'Failed to respond to friend request', error: error.message });
    }
  }

  static async getFriends(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;

      const friendships = await Friend.find({
        $or: [
          { senderId: userId, status: FriendStatus.ACCEPTED },
          { receiverId: userId, status: FriendStatus.ACCEPTED },
        ],
      })
        .populate('senderId', 'name email profileImage phone')
        .populate('receiverId', 'name email profileImage phone')
        .sort({ createdAt: -1 });

      const friends = friendships.map((friendship) => {
        const friend = friendship.senderId._id.equals(userId)
          ? friendship.receiverId
          : friendship.senderId;
        return {
          friendshipId: friendship._id,
          friend,
          since: friendship.createdAt,
        };
      });

      res.json({ friends });
    } catch (error: any) {
      console.error('Get friends error:', error);
      res.status(500).json({ message: 'Failed to get friends', error: error.message });
    }
  }

  static async removeFriend(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { id } = req.params;

      const friendship = await Friend.findById(id);

      if (!friendship) {
        res.status(404).json({ message: 'Friendship not found' });
        return;
      }

      if (!friendship.senderId.equals(userId) && !friendship.receiverId.equals(userId)) {
        res.status(403).json({ message: 'Not authorized' });
        return;
      }

      await friendship.deleteOne();

      res.json({ message: 'Friend removed successfully' });
    } catch (error: any) {
      console.error('Remove friend error:', error);
      res.status(500).json({ message: 'Failed to remove friend', error: error.message });
    }
  }

  static async searchUsers(req: AuthRequest, res: Response): Promise<void> {
    try {
      const userId = req.user._id;
      const { query } = req.query;

      if (!query || typeof query !== 'string' || query.trim().length < 2) {
        res.status(400).json({ message: 'Search query must be at least 2 characters' });
        return;
      }

      const users = await User.find({
        _id: { $ne: userId },
        $or: [
          { name: { $regex: query, $options: 'i' } },
          { email: { $regex: query, $options: 'i' } },
          { phone: { $regex: query, $options: 'i' } },
        ],
      })
        .select('name email phone profileImage')
        .limit(20);

      const friendships = await Friend.find({
        $or: [
          { senderId: userId },
          { receiverId: userId },
        ],
      });

      const usersWithStatus = users.map((user) => {
        const friendship = friendships.find(
          (f) =>
            f.senderId.equals(user._id) ||
            f.receiverId.equals(user._id)
        );

        let friendshipStatus = 'none';
        if (friendship) {
          if (friendship.status === FriendStatus.ACCEPTED) {
            friendshipStatus = 'friends';
          } else if (friendship.senderId.equals(userId)) {
            friendshipStatus = 'request_sent';
          } else {
            friendshipStatus = 'request_received';
          }
        }

        return {
          ...user.toObject(),
          friendshipStatus,
        };
      });

      res.json({ users: usersWithStatus });
    } catch (error: any) {
      console.error('Search users error:', error);
      res.status(500).json({ message: 'Failed to search users', error: error.message });
    }
  }
}
