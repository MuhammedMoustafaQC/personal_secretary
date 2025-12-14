# Backend API - Architecture Document

## نظرة عامة
Backend RESTful API مبني على **Node.js + Express + TypeScript + MongoDB + Mongoose**

**Database:** `personal_secretary_db`

---

## 🏗️ البنية المعمارية

### Pattern: MVC + Service Layer
```
src/
├── config/          # إعدادات (Database, JWT, FCM)
├── models/          # Mongoose Schemas
├── controllers/     # معالجة الـ Requests
├── services/        # Business Logic
├── routes/          # تعريف الـ Endpoints
├── middlewares/     # Auth, Validation, Error Handling
├── utils/           # Helper Functions
└── types/           # TypeScript Types
```

---

## 📁 File Structure Details

### /src/config/
**الهدف:** ملفات الإعدادات والاتصالات

**الملفات المطلوبة:**
- `database.config.ts` - MongoDB connection
- `jwt.config.ts` - JWT secret & expiration
- `fcm.config.ts` - Firebase Admin SDK init
- `multer.config.ts` - File upload configuration
- `env.config.ts` - Environment variables validation

**المهام:**
- [ ] إنشاء database connection مع error handling
- [ ] إعداد JWT secret من environment variables
- [ ] تهيئة Firebase Admin SDK للـ push notifications
- [ ] إعداد multer للصور (profiles, tasks, investments)
- [ ] Validate جميع الـ environment variables عند البدء

---

### /src/models/
**الهدف:** Mongoose Schemas لجميع الـ Collections

**الملفات المطلوبة:**
1. `User.model.ts`
   - Fields: name, email, phone, password, profileImage, fcmToken, isActive, isSuspended, suspensionEndDate, suspensionCount
   - Methods: comparePassword(), generateAuthToken()
   - Virtuals: friends, tasks

2. `Task.model.ts`
   - Fields: userId, title, description, category, priority, dueDate, reminderEnabled, isRecurring, recurrencePattern, recurrenceGroupId, isAssigned, assignedBy, assignedTo, assignmentStatus, isCompleted, completedAt, completionImageUrl, completionContactName, completionContactPhone, completionNotes, subTasks[]
   - Methods: canEditBy(userId), canAddSubTask(userId)
   - Indexes: userId, dueDate, recurrenceGroupId, assignedTo

3. `Friend.model.ts`
   - Fields: userId, friendId, status, requestedAt, respondedAt
   - Unique index: [userId, friendId]

4. `Report.model.ts`
   - Fields: reportedUserId, reportedBy, reason, createdAt
   - Indexes: reportedUserId, reportedBy

5. `Investment.model.ts`
   - Fields: userId, name, type, targetValue, monthlyReturn, notes

6. `InvestmentTransaction.model.ts`
   - Fields: assetId, userId, type, amount, price, quantity, date, notes

7. `Contact.model.ts`
   - Fields: userId, name, phone, email, address, birthDate, reminderEnabled, notes

8. `Settings.model.ts`
   - Fields: userId, defaultCategory, defaultPriority, defaultReminderTime, notificationsEnabled, taskRemindersEnabled, birthdayRemindersEnabled

**المهام:**
- [ ] إنشاء جميع الـ Schemas مع validation rules
- [ ] إضافة timestamps: createdAt, updatedAt
- [ ] إنشاء Indexes للأداء (userId, dueDate, etc.)
- [ ] إضافة Virtual fields إذا لزم الأمر
- [ ] إضافة Pre/Post hooks (مثلاً: hash password قبل الحفظ)

---

### /src/controllers/
**الهدف:** معالجة HTTP Requests والـ Responses

**الملفات المطلوبة:**
1. `auth.controller.ts`
   - register(req, res)
   - login(req, res)
   - logout(req, res)
   - refreshToken(req, res)
   - forgotPassword(req, res)
   - resetPassword(req, res)

2. `users.controller.ts`
   - getProfile(req, res)
   - updateProfile(req, res)
   - uploadProfileImage(req, res)
   - updateFcmToken(req, res)
   - searchUsers(req, res)

3. `tasks.controller.ts`
   - getTasks(req, res)
   - getTodayTasks(req, res)
   - getTaskById(req, res)
   - createTask(req, res)
   - updateTask(req, res)
   - deleteTask(req, res)
   - completeTask(req, res)
   - assignTask(req, res)
   - respondToAssignment(req, res)
   - addSubTask(req, res)
   - updateSubTask(req, res)
   - deleteSubTask(req, res)
   - getAssignedTasks(req, res)
   - getReceivedTasks(req, res)

4. `friends.controller.ts`
   - getFriends(req, res)
   - getRequests(req, res)
   - getSentRequests(req, res)
   - sendRequest(req, res)
   - acceptRequest(req, res)
   - rejectRequest(req, res)
   - removeFriend(req, res)

5. `reports.controller.ts`
   - reportUser(req, res)
   - getMyReports(req, res)

6. `investments.controller.ts`
   - getInvestments(req, res)
   - getInvestmentById(req, res)
   - createInvestment(req, res)
   - updateInvestment(req, res)
   - deleteInvestment(req, res)
   - getTransactions(req, res)
   - createTransaction(req, res)

7. `contacts.controller.ts`
   - getContacts(req, res)
   - getContactById(req, res)
   - createContact(req, res)
   - updateContact(req, res)
   - deleteContact(req, res)

8. `settings.controller.ts`
   - getSettings(req, res)
   - updateSettings(req, res)

**المهام:**
- [ ] إنشاء جميع الـ Controllers
- [ ] استدعاء Service Layer (لا تضع business logic هنا)
- [ ] Handle errors بشكل صحيح (try/catch)
- [ ] إرجاع responses بصيغة موحدة: { success, data, message, errors }
- [ ] Validate request data باستخدام express-validator

---

### /src/services/
**الهدف:** Business Logic المعقدة

**الملفات المطلوبة:**
1. `auth.service.ts`
   - registerUser(data)
   - loginUser(email, password)
   - generateTokens(userId)
   - verifyToken(token)
   - hashPassword(password)

2. `task.service.ts`
   - createTask(data)
   - generateRecurringTasks(task) - توليد مهام متكررة
   - checkAssignmentLimit(userId, friendId) - تحقق من حد 10 مهام
   - canEditTask(taskId, userId) - التحقق من الصلاحيات
   - completeTask(taskId, completionData)
   - deleteRecurringTasks(recurrenceGroupId, deleteOption) - "this" أو "all future"

3. `friend.service.ts`
   - sendFriendRequest(userId, friendId)
   - acceptFriendRequest(requestId, userId)
   - checkFriendship(userId, friendId)
   - searchFriends(userId, query)

4. `report.service.ts`
   - reportUser(reportedUserId, reportedBy, reason)
   - checkAutoSuspension(reportedUserId) - 5 بلاغات = إيقاف
   - suspendUser(userId, days)

5. `notification.service.ts`
   - sendPushNotification(fcmToken, title, body, data)
   - sendTaskAssignmentNotification(task, assignee)
   - sendFriendRequestNotification(request)
   - sendTaskReminderNotification(task)
   - sendBirthdayReminderNotification(contact)

6. `upload.service.ts`
   - uploadFile(file, folder) - حفظ الملف وإرجاع URL
   - deleteFile(filePath) - حذف ملف
   - validateFileType(file) - التحقق من نوع الملف

**المهام:**
- [ ] إنشاء جميع الـ Services
- [ ] وضع Business Logic المعقدة هنا
- [ ] استدعاء Models للتفاعل مع Database
- [ ] Throw custom errors عند الفشل
- [ ] إضافة unit tests لكل service

---

### /src/routes/
**الهدف:** تعريف الـ API Endpoints

**الملفات المطلوبة:**
1. `auth.routes.ts`
   - POST /api/auth/register
   - POST /api/auth/login
   - POST /api/auth/logout
   - POST /api/auth/refresh-token

2. `users.routes.ts`
   - GET /api/users/profile (protected)
   - PUT /api/users/profile (protected)
   - POST /api/users/upload-profile-image (protected)
   - PUT /api/users/fcm-token (protected)
   - GET /api/users/search (protected)

3. `tasks.routes.ts`
   - GET /api/tasks (protected)
   - GET /api/tasks/today (protected)
   - GET /api/tasks/:id (protected)
   - POST /api/tasks (protected)
   - PUT /api/tasks/:id (protected)
   - DELETE /api/tasks/:id (protected)
   - POST /api/tasks/:id/complete (protected)
   - POST /api/tasks/:id/assign (protected)
   - PUT /api/tasks/:id/assignment-response (protected)
   - POST /api/tasks/:id/subtasks (protected)
   - PUT /api/tasks/:id/subtasks/:subtaskId (protected)
   - DELETE /api/tasks/:id/subtasks/:subtaskId (protected)
   - GET /api/tasks/assigned/sent (protected)
   - GET /api/tasks/assigned/received (protected)

4. `friends.routes.ts`
   - GET /api/friends (protected)
   - GET /api/friends/requests (protected)
   - GET /api/friends/sent-requests (protected)
   - POST /api/friends/request (protected)
   - PUT /api/friends/request/:id/accept (protected)
   - PUT /api/friends/request/:id/reject (protected)
   - DELETE /api/friends/:id (protected)

5. `reports.routes.ts`
   - POST /api/reports (protected)
   - GET /api/reports/my-reports (protected)

6. `investments.routes.ts`
   - GET /api/investments (protected)
   - GET /api/investments/:id (protected)
   - POST /api/investments (protected)
   - PUT /api/investments/:id (protected)
   - DELETE /api/investments/:id (protected)
   - GET /api/investments/:id/transactions (protected)
   - POST /api/investments/:id/transactions (protected)

7. `contacts.routes.ts`
   - GET /api/contacts (protected)
   - GET /api/contacts/:id (protected)
   - POST /api/contacts (protected)
   - PUT /api/contacts/:id (protected)
   - DELETE /api/contacts/:id (protected)

8. `settings.routes.ts`
   - GET /api/settings (protected)
   - PUT /api/settings (protected)

9. `index.routes.ts`
   - تجميع جميع الـ routes
   - تعريف `/api` prefix

**المهام:**
- [ ] إنشاء جميع الـ Routes
- [ ] ربط كل route بـ controller المناسب
- [ ] إضافة auth middleware للـ protected routes
- [ ] إضافة validation middleware لكل endpoint
- [ ] توثيق الـ endpoints (Swagger optional)

---

### /src/middlewares/
**الهدف:** معالجات وسيطة للـ Requests

**الملفات المطلوبة:**
1. `auth.middleware.ts`
   - authenticate(req, res, next) - التحقق من JWT token
   - extractUser(req, res, next) - استخراج userId من token

2. `validation.middleware.ts`
   - validateRequest(schema) - استخدام express-validator
   - handleValidationErrors(req, res, next)

3. `errorHandler.middleware.ts`
   - errorHandler(err, req, res, next) - معالجة جميع الأخطاء
   - notFoundHandler(req, res) - 404 handler

4. `upload.middleware.ts`
   - uploadSingle(fieldName) - رفع ملف واحد
   - uploadMultiple(fieldName, maxCount) - رفع عدة ملفات

5. `rateLimiter.middleware.ts`
   - rateLimiter() - تحديد عدد الطلبات (100/min)

6. `suspend.middleware.ts`
   - checkSuspension(req, res, next) - التحقق من إيقاف المستخدم

**المهام:**
- [ ] إنشاء جميع الـ Middlewares
- [ ] اختبار auth middleware مع JWT
- [ ] إضافة validation schemas لكل endpoint
- [ ] معالجة الأخطاء بشكل موحد
- [ ] إضافة rate limiting لحماية الـ API

---

### /src/utils/
**الهدف:** Helper Functions

**الملفات المطلوبة:**
1. `apiResponse.util.ts`
   - successResponse(data, message)
   - errorResponse(message, errors, statusCode)

2. `dateHelpers.util.ts`
   - addDays(date, days)
   - addMonths(date, months)
   - formatDate(date)
   - isDateInPast(date)

3. `validators.util.ts`
   - isValidEmail(email)
   - isValidPhone(phone)
   - isStrongPassword(password)

4. `logger.util.ts`
   - info(message, meta)
   - error(message, meta)
   - warn(message, meta)
   - debug(message, meta)

5. `taskRecurrence.util.ts`
   - generateRecurrenceDates(pattern, interval, startDate, endDate)
   - calculateNextOccurrence(task)

**المهام:**
- [ ] إنشاء جميع الـ Utility Functions
- [ ] اختبار الدوال بشكل منفصل
- [ ] توثيق كل دالة (JSDoc)

---

### /src/types/
**الهدف:** TypeScript Types & Interfaces

**الملفات المطلوبة:**
1. `user.types.ts`
   - IUser, IUserDocument, IUserMethods

2. `task.types.ts`
   - ITask, ISubTask, RecurrencePattern, TaskCategory, TaskPriority

3. `friend.types.ts`
   - IFriend, FriendRequestStatus

4. `report.types.ts`
   - IReport

5. `investment.types.ts`
   - IInvestment, IInvestmentTransaction, InvestmentType

6. `api.types.ts`
   - ApiResponse, PaginatedResponse, ErrorResponse

**المهام:**
- [ ] تعريف جميع الـ Types
- [ ] استخدام Enums للقيم الثابتة
- [ ] استخدام Generics في ApiResponse

---

## 🔐 Authentication Flow

### Registration
1. User يرسل: name, email, phone, password
2. Validate input data
3. Check if email/phone exists
4. Hash password (bcrypt)
5. Create user in DB
6. Generate JWT token
7. Return: { user, token }

### Login
1. User يرسل: email, password
2. Find user by email
3. Compare password (bcrypt)
4. Check if suspended
5. Generate JWT token
6. Update lastLoginAt
7. Return: { user, token }

### Token Verification
1. Extract token from header: `Authorization: Bearer <token>`
2. Verify token (jwt.verify)
3. Extract userId
4. Attach to req.user
5. Continue to next middleware

---

## 📊 Database Indexes

### Users Collection
- email (unique)
- phone (unique)
- isActive
- isSuspended

### Tasks Collection
- userId
- dueDate
- recurrenceGroupId
- assignedTo
- [userId, dueDate] (compound)

### Friends Collection
- [userId, friendId] (unique compound)
- status

### Reports Collection
- reportedUserId
- reportedBy
- createdAt

---

## 🔔 Push Notifications

### FCM Integration
- استخدام `firebase-admin` SDK
- تهيئة بـ service account JSON file
- إرسال notifications عبر `admin.messaging().send()`

### Notification Triggers
1. Task Assignment → sendTaskAssignmentNotification()
2. Friend Request → sendFriendRequestNotification()
3. Task Reminder → sendTaskReminderNotification() (cron job)
4. Assignment Response → sendAssignmentResponseNotification()
5. Birthday Reminder → sendBirthdayReminderNotification() (cron job)

---

## 📦 Dependencies

### Production
```json
{
  "express": "^4.18.0",
  "mongoose": "^8.0.0",
  "typescript": "^5.3.0",
  "dotenv": "^16.3.0",
  "jsonwebtoken": "^9.0.0",
  "bcryptjs": "^2.4.3",
  "cors": "^2.8.5",
  "express-validator": "^7.0.0",
  "multer": "^1.4.5-lts.1",
  "firebase-admin": "^12.0.0",
  "date-fns": "^3.0.0",
  "morgan": "^1.10.0",
  "helmet": "^7.1.0",
  "express-rate-limit": "^7.1.0"
}
```

### Development
```json
{
  "@types/express": "^4.17.0",
  "@types/node": "^20.10.0",
  "@types/bcryptjs": "^2.4.6",
  "@types/jsonwebtoken": "^9.0.5",
  "@types/cors": "^2.8.17",
  "@types/multer": "^1.4.11",
  "ts-node-dev": "^2.0.0",
  "nodemon": "^3.0.0",
  "eslint": "^8.55.0",
  "prettier": "^3.1.0"
}
```

---

## 🚀 Scripts

### package.json scripts
```json
{
  "scripts": {
    "dev": "ts-node-dev --respawn --transpile-only src/server.ts",
    "build": "tsc",
    "start": "node dist/server.js",
    "lint": "eslint src/**/*.ts",
    "format": "prettier --write src/**/*.ts"
  }
}
```

---

## 🧪 Testing (Future)

### Test Structure
```
tests/
├── unit/
│   ├── services/
│   ├── utils/
│   └── models/
├── integration/
│   ├── auth.test.ts
│   ├── tasks.test.ts
│   └── friends.test.ts
└── setup.ts
```

---

## 📝 Environment Variables

### .env.example
```env
PORT=5000
NODE_ENV=development

MONGODB_URI=mongodb://localhost:27017/personal_secretary_db

JWT_SECRET=your-super-secret-key-change-in-production
JWT_EXPIRES_IN=24h

MAX_FILE_SIZE=5242880
UPLOAD_PATH=./uploads

FIREBASE_SERVICE_ACCOUNT_PATH=./firebase-service-account.json

ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173
```

---

## 🎯 Development Workflow

### Day 1-2: Project Setup
- [ ] Initialize npm project
- [ ] Install dependencies
- [ ] Setup TypeScript config
- [ ] Create folder structure
- [ ] Setup database connection
- [ ] Create .env.example

### Day 3-4: Models & Database
- [ ] Create all Mongoose models
- [ ] Add validation rules
- [ ] Create indexes
- [ ] Test connections

### Day 5-7: Auth System
- [ ] Create auth routes
- [ ] Implement registration
- [ ] Implement login
- [ ] JWT middleware
- [ ] Test auth flow

### Day 8-10: Tasks Module
- [ ] Tasks CRUD endpoints
- [ ] Recurrence logic
- [ ] Assignment logic
- [ ] Sub-tasks
- [ ] Completion with attachments

### Day 11-12: Friends Module
- [ ] Friend requests
- [ ] Accept/Reject
- [ ] Search friends
- [ ] Check friendship

### Day 13-14: Other Modules
- [ ] Investments
- [ ] Contacts
- [ ] Settings
- [ ] Reports & Suspension

### Day 15: FCM Integration
- [ ] Setup Firebase Admin
- [ ] Notification service
- [ ] Test notifications

### Day 16-17: Testing & Bug Fixes
- [ ] Manual testing all endpoints
- [ ] Fix bugs
- [ ] Optimize queries

### Day 18: Documentation & Deployment
- [ ] API documentation
- [ ] Deployment guide
- [ ] Production setup

---

## 🌐 API Response Format

### Success Response
```json
{
  "success": true,
  "data": { ... },
  "message": "عملية ناجحة"
}
```

### Error Response
```json
{
  "success": false,
  "message": "حدث خطأ",
  "errors": [
    {
      "field": "email",
      "message": "البريد الإلكتروني غير صالح"
    }
  ]
}
```

---

## 🔒 Security Best Practices

- [ ] Hash all passwords (bcrypt)
- [ ] Use JWT for authentication
- [ ] Validate all inputs
- [ ] Use helmet for HTTP headers
- [ ] Enable CORS properly
- [ ] Rate limiting
- [ ] Sanitize file uploads
- [ ] No passwords in responses
- [ ] Environment variables for secrets
- [ ] HTTPS in production
