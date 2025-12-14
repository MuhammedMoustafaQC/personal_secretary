import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { env } from '../config/env.config';
import { User } from '../models/User.model';

export interface AuthRequest extends Request {
  user?: any;
}

export const protect = async (req: AuthRequest, res: Response, next: NextFunction): Promise<void> => {
  try {
    let token: string | undefined;

    if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
      token = req.headers.authorization.split(' ')[1];
    }

    if (!token) {
      res.status(401).json({ message: 'Not authorized, no token provided' });
      return;
    }

    try {
      const decoded = jwt.verify(token, env.JWT_SECRET) as { id: string; email: string };

      const user = await User.findById(decoded.id).select('-password');

      if (!user) {
        res.status(401).json({ message: 'User not found' });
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

      req.user = user;
      next();
    } catch (error) {
      res.status(401).json({ message: 'Not authorized, token failed' });
      return;
    }
  } catch (error) {
    res.status(500).json({ message: 'Server error in authentication' });
  }
};
