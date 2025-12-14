import { Router } from 'express';
import { body, param } from 'express-validator';
import { TaskController } from '../controllers/task.controller';
import { protect } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';

const router = Router();

router.use(protect);

router.post(
  '/',
  [
    body('title').trim().notEmpty().withMessage('Title is required'),
    body('dueDate').isISO8601().withMessage('Valid due date is required'),
    body('category').optional().isIn(['work', 'personal', 'shopping', 'health', 'education', 'other']),
    body('priority').optional().isIn(['low', 'medium', 'high']),
    validate,
  ],
  TaskController.createTask
);

router.get('/', TaskController.getTasks);
router.get('/today', TaskController.getTodayTasks);
router.get('/overdue', TaskController.getOverdueTasks);

router.get(
  '/:id',
  [param('id').isMongoId().withMessage('Invalid task ID'), validate],
  TaskController.getTaskById
);

router.put(
  '/:id',
  [param('id').isMongoId().withMessage('Invalid task ID'), validate],
  TaskController.updateTask
);

router.delete(
  '/:id',
  [param('id').isMongoId().withMessage('Invalid task ID'), validate],
  TaskController.deleteTask
);

router.post(
  '/:id/complete',
  [param('id').isMongoId().withMessage('Invalid task ID'), validate],
  TaskController.completeTask
);

router.post(
  '/:id/subtasks',
  [
    param('id').isMongoId().withMessage('Invalid task ID'),
    body('title').trim().notEmpty().withMessage('Subtask title is required'),
    validate,
  ],
  TaskController.addSubTask
);

router.patch(
  '/:id/subtasks/:subTaskId/toggle',
  [
    param('id').isMongoId().withMessage('Invalid task ID'),
    param('subTaskId').isMongoId().withMessage('Invalid subtask ID'),
    validate,
  ],
  TaskController.toggleSubTask
);

export default router;
