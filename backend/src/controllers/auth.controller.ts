import { Request, Response } from 'express';
import { User } from '../models/User.model';
import { AuthRequest } from '../middlewares/auth.middleware';

export class AuthController {
  static async register(req: Request, res: Response): Promise<void> {
    try {
      const { name, email, phone, password } = req.body;

      const existingUser = await User.findOne({ $or: [{ email }, { phone }] });

      if (existingUser) {
        if (existingUser.email === email) {
          res.status(400).json({ message: 'Email already registered' });
          return;
        }
        if (existingUser.phone === phone) {
          res.status(400).json({ message: 'Phone number already registered' });
          return;
        }
      }

      const user = await User.create({
        name,
        email,
        phone,
        password,
      });

      const token = user.generateAuthToken();

      res.status(201).json({
        message: 'User registered successfully',
        token,
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          profileImage: user.profileImage,
        },
      });
    } catch (error: any) {
      console.error('Register error:', error);
      res.status(500).json({ message: 'Registration failed', error: error.message });
    }
  }

  static async login(req: Request, res: Response): Promise<void> {
    try {
      const { email, password } = req.body;

      const user = await User.findOne({ email }).select('+password');

      if (!user) {
        res.status(401).json({ message: 'Invalid email or password' });
        return;
      }

      const isPasswordValid = await user.comparePassword(password);

      if (!isPasswordValid) {
        res.status(401).json({ message: 'Invalid email or password' });
        return;
      }

      if (!user.isActive) {
        res.status(403).json({ message: 'Account is inactive' });
        return;
      }

      if (user.isSuspended) {
        if (user.suspensionEndDate && new Date() > user.suspensionEndDate) {
          user.isSuspended = false;
          user.suspensionEndDate = undefined;
          await user.save();
        } else {
          res.status(403).json({
            message: 'Account is suspended',
            suspensionEndDate: user.suspensionEndDate,
          });
          return;
        }
      }

      const token = user.generateAuthToken();

      res.json({
        message: 'Login successful',
        token,
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          profileImage: user.profileImage,
        },
      });
    } catch (error: any) {
      console.error('Login error:', error);
      res.status(500).json({ message: 'Login failed', error: error.message });
    }
  }

  static async getProfile(req: AuthRequest, res: Response): Promise<void> {
    try {
      const user = req.user;

      res.json({
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          profileImage: user.profileImage,
          isActive: user.isActive,
          createdAt: user.createdAt,
        },
      });
    } catch (error: any) {
      console.error('Get profile error:', error);
      res.status(500).json({ message: 'Failed to get profile', error: error.message });
    }
  }

  static async updateProfile(req: AuthRequest, res: Response): Promise<void> {
    try {
      const user = req.user;
      const { name, phone, profileImage } = req.body;

      if (name) user.name = name;
      if (phone) {
        const existingUser = await User.findOne({ phone, _id: { $ne: user._id } });
        if (existingUser) {
          res.status(400).json({ message: 'Phone number already in use' });
          return;
        }
        user.phone = phone;
      }
      if (profileImage !== undefined) user.profileImage = profileImage;

      await user.save();

      res.json({
        message: 'Profile updated successfully',
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          profileImage: user.profileImage,
        },
      });
    } catch (error: any) {
      console.error('Update profile error:', error);
      res.status(500).json({ message: 'Failed to update profile', error: error.message });
    }
  }

  static async updateFcmToken(req: AuthRequest, res: Response): Promise<void> {
    try {
      const user = req.user;
      const { fcmToken } = req.body;

      user.fcmToken = fcmToken;
      await user.save();

      res.json({ message: 'FCM token updated successfully' });
    } catch (error: any) {
      console.error('Update FCM token error:', error);
      res.status(500).json({ message: 'Failed to update FCM token', error: error.message });
    }
  }
}
