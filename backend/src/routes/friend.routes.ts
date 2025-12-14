import { Router } from 'express';
import { body, param } from 'express-validator';
import { FriendController } from '../controllers/friend.controller';
import { protect } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';

const router = Router();

router.use(protect);

router.get('/search', FriendController.searchUsers);

router.post(
  '/request',
  [
    body('receiverId').isMongoId().withMessage('Valid receiver ID is required'),
    validate,
  ],
  FriendController.sendFriendRequest
);

router.get('/requests', FriendController.getFriendRequests);

router.post(
  '/requests/:id/respond',
  [
    param('id').isMongoId().withMessage('Invalid request ID'),
    body('action').isIn(['accept', 'reject']).withMessage('Action must be accept or reject'),
    validate,
  ],
  FriendController.respondToFriendRequest
);

router.get('/', FriendController.getFriends);

router.delete(
  '/:id',
  [param('id').isMongoId().withMessage('Invalid friendship ID'), validate],
  FriendController.removeFriend
);

export default router;
