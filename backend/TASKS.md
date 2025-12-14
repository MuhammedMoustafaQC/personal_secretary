# Backend API - Development Tasks

## 📋 قائمة المهام الكاملة

---

## Phase 1: Project Setup & Configuration

### ✅ Task 1.1: Initialize Project
- [ ] `npm init -y`
- [ ] Install TypeScript: `npm install -D typescript @types/node`
- [ ] Initialize tsconfig: `npx tsc --init`
- [ ] Configure tsconfig.json (target: ES2020, module: commonjs, outDir: dist)
- [ ] Create .gitignore

### ✅ Task 1.2: Install Dependencies
**Production:**
- [ ] `npm install express mongoose dotenv`
- [ ] `npm install jsonwebtoken bcryptjs cors`
- [ ] `npm install express-validator multer`
- [ ] `npm install firebase-admin date-fns`
- [ ] `npm install morgan helmet express-rate-limit`

**Development:**
- [ ] `npm install -D @types/express @types/bcryptjs @types/jsonwebtoken`
- [ ] `npm install -D @types/cors @types/multer @types/morgan`
- [ ] `npm install -D ts-node-dev nodemon`
- [ ] `npm install -D eslint prettier`

### ✅ Task 1.3: Create Folder Structure
```
src/
├── config/
├── models/
├── controllers/
├── services/
├── routes/
├── middlewares/
├── utils/
├── types/
└── server.ts
```
- [ ] Create all folders
- [ ] Create .gitkeep files

### ✅ Task 1.4: Environment Setup
- [ ] Create .env.example with all variables
- [ ] Create .env file (don't commit)
- [ ] Install dotenv and load in server.ts
- [ ] Create env.config.ts to validate environment variables

---

## Phase 2: Database & Models

### ✅ Task 2.1: Database Connection
**File:** `src/config/database.config.ts`
- [ ] Create MongoDB connection function
- [ ] Add error handling
- [ ] Add connection success/failure logs
- [ ] Export connectDB function
- [ ] Call in server.ts

### ✅ Task 2.2: User Model
**File:** `src/models/User.model.ts`
- [ ] Define IUser interface in types/
- [ ] Create UserSchema with all fields:
  - name, email, phone, password, profileImage
  - fcmToken, isActive, isSuspended
  - suspensionEndDate, suspensionCount
- [ ] Add timestamps: true
- [ ] Add indexes: email (unique), phone (unique)
- [ ] Add pre-save hook to hash password
- [ ] Add method: comparePassword(plainPassword)
- [ ] Add method: generateAuthToken()
- [ ] Export User model

### ✅ Task 2.3: Task Model
**File:** `src/models/Task.model.ts`
- [ ] Define ITask interface
- [ ] Create TaskSchema with fields:
  - userId (ref: User), title, description
  - category (enum), priority (enum)
  - dueDate, dueTime, reminderEnabled, reminderTime
  - isRecurring, recurrencePattern, recurrenceInterval
  - recurrenceEndDate, recurrenceGroupId
  - isAssigned, assignedBy, assignedTo, assignmentStatus
  - isCompleted, completedAt
  - completionImageUrl, completionContactName, completionContactPhone
  - completionNotes
  - subTasks: [{ id, title, isCompleted, addedBy }]
- [ ] Add timestamps
- [ ] Add indexes: userId, dueDate, recurrenceGroupId, assignedTo
- [ ] Add method: canEditBy(userId) → boolean
- [ ] Add method: canAddSubTask(userId) → boolean
- [ ] Export Task model

### ✅ Task 2.4: Friend Model
**File:** `src/models/Friend.model.ts`
- [ ] Define IFriend interface
- [ ] Create FriendSchema:
  - userId (ref: User), friendId (ref: User)
  - status (enum: pending, accepted, rejected)
  - requestedAt, respondedAt
- [ ] Add unique compound index: [userId, friendId]
- [ ] Add index: status
- [ ] Export Friend model

### ✅ Task 2.5: Report Model
**File:** `src/models/Report.model.ts`
- [ ] Define IReport interface
- [ ] Create ReportSchema:
  - reportedUserId (ref: User)
  - reportedBy (ref: User)
  - reason (string)
  - createdAt
- [ ] Add indexes: reportedUserId, reportedBy
- [ ] Export Report model

### ✅ Task 2.6: Investment & Transaction Models
**Files:** 
- `src/models/Investment.model.ts`
- `src/models/InvestmentTransaction.model.ts`

**Investment:**
- [ ] Fields: userId, name, type, targetValue, monthlyReturn, notes
- [ ] Index: userId

**Transaction:**
- [ ] Fields: assetId, userId, type, amount, price, quantity, date, notes
- [ ] Index: assetId, userId

### ✅ Task 2.7: Contact Model
**File:** `src/models/Contact.model.ts`
- [ ] Fields: userId, name, phone, email, address, birthDate, reminderEnabled, notes
- [ ] Index: userId
- [ ] Export Contact model

### ✅ Task 2.8: Settings Model
**File:** `src/models/Settings.model.ts`
- [ ] Fields: userId (unique), defaultCategory, defaultPriority, defaultReminderTime, notificationsEnabled, taskRemindersEnabled, birthdayRemindersEnabled
- [ ] Index: userId (unique)
- [ ] Export Settings model

---

## Phase 3: Authentication System

### ✅ Task 3.1: JWT Configuration
**File:** `src/config/jwt.config.ts`
- [ ] Export JWT_SECRET from env
- [ ] Export JWT_EXPIRES_IN from env
- [ ] Create generateToken(userId, email) function
- [ ] Create verifyToken(token) function

### ✅ Task 3.2: Auth Service
**File:** `src/services/auth.service.ts`
- [ ] registerUser(data): Validate → Check existing → Hash password → Create user → Return user + token
- [ ] loginUser(email, password): Find user → Compare password → Check suspension → Generate token → Return
- [ ] hashPassword(password): bcrypt.hash()
- [ ] comparePassword(plain, hashed): bcrypt.compare()

### ✅ Task 3.3: Auth Controller
**File:** `src/controllers/auth.controller.ts`
- [ ] register(req, res): Call authService.registerUser() → Return response
- [ ] login(req, res): Call authService.loginUser() → Return response
- [ ] logout(req, res): Clear token (client-side mainly)
- [ ] refreshToken(req, res): Generate new token (optional)

### ✅ Task 3.4: Auth Middleware
**File:** `src/middlewares/auth.middleware.ts`
- [ ] authenticate(req, res, next):
  - Extract token from header: `Authorization: Bearer <token>`
  - Verify token using jwt.verify()
  - Find user by ID
  - Attach user to req.user
  - Call next()
- [ ] Export middleware

### ✅ Task 3.5: Validation Schemas
**File:** `src/middlewares/validation.middleware.ts`
- [ ] registerValidation: [email, phone, password, name]
- [ ] loginValidation: [email, password]
- [ ] handleValidationErrors(req, res, next)

### ✅ Task 3.6: Auth Routes
**File:** `src/routes/auth.routes.ts`
- [ ] POST /register → validate → auth.register
- [ ] POST /login → validate → auth.login
- [ ] POST /logout → auth → auth.logout
- [ ] POST /refresh-token → auth.refreshToken

---

## Phase 4: Users Module

### ✅ Task 4.1: Users Service
**File:** `src/services/users.service.ts`
- [ ] getUserProfile(userId): Find user by ID
- [ ] updateUserProfile(userId, data): Update and return
- [ ] updateFcmToken(userId, token): Update fcmToken field
- [ ] searchUsers(query): Search by name or phone (regex)

### ✅ Task 4.2: Users Controller
**File:** `src/controllers/users.controller.ts`
- [ ] getProfile(req, res)
- [ ] updateProfile(req, res)
- [ ] uploadProfileImage(req, res): Use multer → Save file → Update profileImage
- [ ] updateFcmToken(req, res)
- [ ] searchUsers(req, res)

### ✅ Task 4.3: Upload Middleware
**File:** `src/middlewares/upload.middleware.ts`
- [ ] Configure multer:
  - Destination: ./uploads/profiles, ./uploads/tasks
  - Filename: userId_timestamp.ext
  - File filter: Only images (jpg, png, jpeg)
  - Size limit: 5MB
- [ ] Export uploadSingle('fieldName')

### ✅ Task 4.4: Users Routes
**File:** `src/routes/users.routes.ts`
- [ ] GET /profile → auth → users.getProfile
- [ ] PUT /profile → auth → validate → users.updateProfile
- [ ] POST /upload-profile-image → auth → upload → users.uploadProfileImage
- [ ] PUT /fcm-token → auth → users.updateFcmToken
- [ ] GET /search → auth → users.searchUsers

---

## Phase 5: Tasks Module

### ✅ Task 5.1: Task Service
**File:** `src/services/task.service.ts`
- [ ] createTask(data): Create task → If recurring, generate occurrences
- [ ] generateRecurringTasks(task): Generate tasks up to 3650 days
- [ ] getTasks(userId, filters): Query tasks with filters
- [ ] getTodayTasks(userId): dueDate = today OR dueDate < today AND !completed
- [ ] updateTask(taskId, userId, data): Check permissions → Update
- [ ] deleteTask(taskId, userId, option): "this" or "all future"
- [ ] completeTask(taskId, userId, completionData): Mark completed + save attachments
- [ ] assignTask(taskId, userId, friendId): Check friendship → Check limit (10) → Assign
- [ ] checkAssignmentLimit(userId, friendId): Count pending + accepted tasks
- [ ] respondToAssignment(taskId, userId, response): Accept/Reject
- [ ] addSubTask(taskId, userId, subTaskData): Check permissions
- [ ] updateSubTask(taskId, subTaskId, userId, data)
- [ ] deleteSubTask(taskId, subTaskId, userId)

### ✅ Task 5.2: Task Recurrence Utility
**File:** `src/utils/taskRecurrence.util.ts`
- [ ] generateRecurrenceDates(pattern, interval, startDate, endDate):
  - Loop and generate dates based on pattern (daily, weekly, monthly, yearly)
  - Max 3650 days if no endDate
  - Return array of dates
- [ ] calculateNextOccurrence(task): Calculate next date for a recurring task

### ✅ Task 5.3: Task Controller
**File:** `src/controllers/tasks.controller.ts`
- [ ] getTasks(req, res): Query params: status, category, date
- [ ] getTodayTasks(req, res)
- [ ] getTaskById(req, res)
- [ ] createTask(req, res)
- [ ] updateTask(req, res)
- [ ] deleteTask(req, res): Query param: option (this/all)
- [ ] completeTask(req, res): Body: completionImageUrl, contactName, contactPhone, notes
- [ ] assignTask(req, res): Body: friendId
- [ ] respondToAssignment(req, res): Body: response (accept/reject)
- [ ] addSubTask(req, res): Body: title
- [ ] updateSubTask(req, res)
- [ ] deleteSubTask(req, res)
- [ ] getAssignedTasks(req, res): Tasks sent to friends
- [ ] getReceivedTasks(req, res): Tasks received from friends

### ✅ Task 5.4: Task Validation
**File:** `src/middlewares/validation.middleware.ts`
- [ ] createTaskValidation: title, category, priority, dueDate
- [ ] updateTaskValidation: Same as create (optional fields)
- [ ] completeTaskValidation: taskId
- [ ] assignTaskValidation: taskId, friendId

### ✅ Task 5.5: Task Routes
**File:** `src/routes/tasks.routes.ts`
- [ ] GET / → auth → tasks.getTasks
- [ ] GET /today → auth → tasks.getTodayTasks
- [ ] GET /:id → auth → tasks.getTaskById
- [ ] POST / → auth → validate → tasks.createTask
- [ ] PUT /:id → auth → validate → tasks.updateTask
- [ ] DELETE /:id → auth → tasks.deleteTask (query: option)
- [ ] POST /:id/complete → auth → upload (image) → tasks.completeTask
- [ ] POST /:id/assign → auth → validate → tasks.assignTask
- [ ] PUT /:id/assignment-response → auth → tasks.respondToAssignment
- [ ] POST /:id/subtasks → auth → tasks.addSubTask
- [ ] PUT /:id/subtasks/:subtaskId → auth → tasks.updateSubTask
- [ ] DELETE /:id/subtasks/:subtaskId → auth → tasks.deleteSubTask
- [ ] GET /assigned/sent → auth → tasks.getAssignedTasks
- [ ] GET /assigned/received → auth → tasks.getReceivedTasks

---

## Phase 6: Friends Module

### ✅ Task 6.1: Friend Service
**File:** `src/services/friend.service.ts`
- [ ] sendFriendRequest(userId, friendId): Check existing → Create request
- [ ] acceptFriendRequest(requestId, userId): Update status → Create reverse friendship
- [ ] rejectFriendRequest(requestId, userId): Update status
- [ ] getFriends(userId): Query accepted friends
- [ ] getRequests(userId): Query pending requests (received)
- [ ] getSentRequests(userId): Query pending requests (sent)
- [ ] removeFriend(userId, friendId): Delete friendship (both directions)
- [ ] checkFriendship(userId, friendId): Check if accepted
- [ ] searchFriends(userId, query): Search in user's friends by name

### ✅ Task 6.2: Friend Controller
**File:** `src/controllers/friends.controller.ts`
- [ ] getFriends(req, res)
- [ ] getRequests(req, res)
- [ ] getSentRequests(req, res)
- [ ] sendRequest(req, res): Body: friendId
- [ ] acceptRequest(req, res): Param: requestId
- [ ] rejectRequest(req, res): Param: requestId
- [ ] removeFriend(req, res): Param: friendId

### ✅ Task 6.3: Friend Validation
- [ ] sendRequestValidation: friendId
- [ ] acceptRequestValidation: requestId

### ✅ Task 6.4: Friend Routes
**File:** `src/routes/friends.routes.ts`
- [ ] GET / → auth → friends.getFriends
- [ ] GET /requests → auth → friends.getRequests
- [ ] GET /sent-requests → auth → friends.getSentRequests
- [ ] POST /request → auth → validate → friends.sendRequest
- [ ] PUT /request/:id/accept → auth → friends.acceptRequest
- [ ] PUT /request/:id/reject → auth → friends.rejectRequest
- [ ] DELETE /:id → auth → friends.removeFriend

---

## Phase 7: Reports & Suspension

### ✅ Task 7.1: Report Service
**File:** `src/services/report.service.ts`
- [ ] reportUser(reportedUserId, reportedBy, reason): Create report → Check auto-suspension
- [ ] checkAutoSuspension(reportedUserId):
  - Count distinct reporters (last 30 days)
  - If >= 5 distinct users → suspendUser(7 days)
- [ ] suspendUser(userId, days):
  - Set isSuspended = true
  - Set suspensionEndDate = now + days
  - Increment suspensionCount
- [ ] getMyReports(userId): Reports filed by user

### ✅ Task 7.2: Report Controller
**File:** `src/controllers/reports.controller.ts`
- [ ] reportUser(req, res): Body: reportedUserId, reason
- [ ] getMyReports(req, res)

### ✅ Task 7.3: Suspension Middleware
**File:** `src/middlewares/suspend.middleware.ts`
- [ ] checkSuspension(req, res, next):
  - If user.isSuspended && suspensionEndDate > now → Return 403
  - Else if suspensionEndDate < now → Update isSuspended = false
  - Call next()

### ✅ Task 7.4: Report Routes
**File:** `src/routes/reports.routes.ts`
- [ ] POST / → auth → checkSuspension → reports.reportUser
- [ ] GET /my-reports → auth → reports.getMyReports

---

## Phase 8: Investments Module

### ✅ Task 8.1: Investment Service
**File:** `src/services/investment.service.ts`
- [ ] getInvestments(userId)
- [ ] getInvestmentById(assetId, userId)
- [ ] createInvestment(data)
- [ ] updateInvestment(assetId, userId, data)
- [ ] deleteInvestment(assetId, userId)
- [ ] getTransactions(assetId, userId)
- [ ] createTransaction(assetId, userId, data)

### ✅ Task 8.2: Investment Controller
**File:** `src/controllers/investments.controller.ts`
- [ ] getInvestments(req, res)
- [ ] getInvestmentById(req, res)
- [ ] createInvestment(req, res)
- [ ] updateInvestment(req, res)
- [ ] deleteInvestment(req, res)
- [ ] getTransactions(req, res)
- [ ] createTransaction(req, res)

### ✅ Task 8.3: Investment Routes
**File:** `src/routes/investments.routes.ts`
- [ ] GET / → auth → investments.getInvestments
- [ ] GET /:id → auth → investments.getInvestmentById
- [ ] POST / → auth → validate → investments.createInvestment
- [ ] PUT /:id → auth → investments.updateInvestment
- [ ] DELETE /:id → auth → investments.deleteInvestment
- [ ] GET /:id/transactions → auth → investments.getTransactions
- [ ] POST /:id/transactions → auth → investments.createTransaction

---

## Phase 9: Contacts Module

### ✅ Task 9.1: Contact Service
**File:** `src/services/contact.service.ts`
- [ ] getContacts(userId)
- [ ] getContactById(contactId, userId)
- [ ] createContact(data)
- [ ] updateContact(contactId, userId, data)
- [ ] deleteContact(contactId, userId)

### ✅ Task 9.2: Contact Controller
**File:** `src/controllers/contacts.controller.ts`
- [ ] getContacts(req, res)
- [ ] getContactById(req, res)
- [ ] createContact(req, res)
- [ ] updateContact(req, res)
- [ ] deleteContact(req, res)

### ✅ Task 9.3: Contact Routes
**File:** `src/routes/contacts.routes.ts`
- [ ] GET / → auth → contacts.getContacts
- [ ] GET /:id → auth → contacts.getContactById
- [ ] POST / → auth → validate → contacts.createContact
- [ ] PUT /:id → auth → contacts.updateContact
- [ ] DELETE /:id → auth → contacts.deleteContact

---

## Phase 10: Settings Module

### ✅ Task 10.1: Settings Service
**File:** `src/services/settings.service.ts`
- [ ] getSettings(userId): Find or create default
- [ ] updateSettings(userId, data)

### ✅ Task 10.2: Settings Controller
**File:** `src/controllers/settings.controller.ts`
- [ ] getSettings(req, res)
- [ ] updateSettings(req, res)

### ✅ Task 10.3: Settings Routes
**File:** `src/routes/settings.routes.ts`
- [ ] GET / → auth → settings.getSettings
- [ ] PUT / → auth → settings.updateSettings

---

## Phase 11: Push Notifications (FCM)

### ✅ Task 11.1: FCM Configuration
**File:** `src/config/fcm.config.ts`
- [ ] Import firebase-admin
- [ ] Initialize with service account JSON
- [ ] Export admin.messaging()

### ✅ Task 11.2: Notification Service
**File:** `src/services/notification.service.ts`
- [ ] sendPushNotification(fcmToken, title, body, data)
- [ ] sendTaskAssignmentNotification(task, assignee)
- [ ] sendFriendRequestNotification(request)
- [ ] sendTaskReminderNotification(task) (for cron job)
- [ ] sendBirthdayReminderNotification(contact) (for cron job)
- [ ] sendAssignmentResponseNotification(task, response)

### ✅ Task 11.3: Integrate Notifications
- [ ] Call sendTaskAssignmentNotification() in task.service.ts → assignTask()
- [ ] Call sendFriendRequestNotification() in friend.service.ts → sendFriendRequest()
- [ ] Call sendAssignmentResponseNotification() in task.service.ts → respondToAssignment()

---

## Phase 12: Utilities & Middlewares

### ✅ Task 12.1: API Response Utility
**File:** `src/utils/apiResponse.util.ts`
- [ ] successResponse(data, message): Return { success: true, data, message }
- [ ] errorResponse(message, errors, statusCode): Return { success: false, message, errors }

### ✅ Task 12.2: Date Helpers
**File:** `src/utils/dateHelpers.util.ts`
- [ ] addDays(date, days)
- [ ] addMonths(date, months)
- [ ] formatDate(date)
- [ ] isDateInPast(date)

### ✅ Task 12.3: Logger Utility
**File:** `src/utils/logger.util.ts`
- [ ] Use winston or console.log with colors
- [ ] info(message, meta)
- [ ] error(message, meta)
- [ ] warn(message, meta)

### ✅ Task 12.4: Error Handler Middleware
**File:** `src/middlewares/errorHandler.middleware.ts`
- [ ] errorHandler(err, req, res, next):
  - Log error
  - Return errorResponse with proper status code
- [ ] notFoundHandler(req, res): 404 response

### ✅ Task 12.5: Rate Limiter
**File:** `src/middlewares/rateLimiter.middleware.ts`
- [ ] Import express-rate-limit
- [ ] Configure: windowMs: 1 min, max: 100 requests
- [ ] Export rateLimiter()

---

## Phase 13: Main Server & Routes

### ✅ Task 13.1: Routes Index
**File:** `src/routes/index.routes.ts`
- [ ] Import all route files
- [ ] Export setupRoutes(app):
  - app.use('/api/auth', authRoutes)
  - app.use('/api/users', usersRoutes)
  - app.use('/api/tasks', tasksRoutes)
  - app.use('/api/friends', friendsRoutes)
  - app.use('/api/reports', reportsRoutes)
  - app.use('/api/investments', investmentsRoutes)
  - app.use('/api/contacts', contactsRoutes)
  - app.use('/api/settings', settingsRoutes)

### ✅ Task 13.2: Server Entry Point
**File:** `src/server.ts`
- [ ] Import express, cors, helmet, morgan
- [ ] Load dotenv
- [ ] Connect to database
- [ ] Setup middlewares:
  - helmet()
  - cors({ origin: ALLOWED_ORIGINS })
  - express.json()
  - express.urlencoded()
  - morgan('dev')
  - rateLimiter()
- [ ] Setup routes: setupRoutes(app)
- [ ] Add error handlers: errorHandler, notFoundHandler
- [ ] Listen on PORT
- [ ] Log server URL

---

## Phase 14: Testing & Bug Fixes

### ✅ Task 14.1: Manual Testing
- [ ] Test all auth endpoints (register, login)
- [ ] Test tasks CRUD
- [ ] Test recurring tasks generation
- [ ] Test task assignment
- [ ] Test sub-tasks
- [ ] Test completion with attachments
- [ ] Test friends system
- [ ] Test reports & suspension
- [ ] Test investments
- [ ] Test contacts
- [ ] Test settings
- [ ] Test FCM notifications

### ✅ Task 14.2: Edge Cases
- [ ] Try to assign task to non-friend → Should fail
- [ ] Try to assign 11 tasks to same friend → Should fail
- [ ] Try to add sub-task as creator → Should fail
- [ ] Try to edit assigned task as assignee → Should fail
- [ ] Report same user 5 times → Should suspend
- [ ] Access endpoint while suspended → Should return 403

### ✅ Task 14.3: Bug Fixes
- [ ] Fix any errors found during testing
- [ ] Check query performance
- [ ] Optimize slow queries

---

## Phase 15: Documentation & Deployment

### ✅ Task 15.1: Code Documentation
- [ ] Add JSDoc comments to all functions
- [ ] Add inline comments for complex logic
- [ ] Update README.md

### ✅ Task 15.2: API Documentation (Optional)
- [ ] Install swagger or use Postman
- [ ] Document all endpoints
- [ ] Add request/response examples

### ✅ Task 15.3: Deployment Preparation
- [ ] Create .env.production.example
- [ ] Update MONGODB_URI for production
- [ ] Update ALLOWED_ORIGINS for production
- [ ] Create start script for PM2
- [ ] Test build: `npm run build`
- [ ] Test production run: `npm start`

### ✅ Task 15.4: Production Deployment
- [ ] Upload to server
- [ ] Install dependencies
- [ ] Setup MongoDB (MongoDB Atlas)
- [ ] Create .env file on server
- [ ] Run with PM2: `pm2 start dist/server.js`
- [ ] Setup nginx reverse proxy (optional)
- [ ] Enable HTTPS with Let's Encrypt
- [ ] Test all endpoints on production

---

## 🎯 Estimated Timeline

- **Phase 1-2 (Setup & Models):** 2-3 days
- **Phase 3-4 (Auth & Users):** 2 days
- **Phase 5 (Tasks):** 3-4 days
- **Phase 6 (Friends):** 1-2 days
- **Phase 7 (Reports):** 1 day
- **Phase 8-10 (Investments, Contacts, Settings):** 2 days
- **Phase 11 (FCM):** 1 day
- **Phase 12-13 (Utils & Server):** 1 day
- **Phase 14 (Testing):** 2 days
- **Phase 15 (Docs & Deploy):** 1-2 days

**Total:** ~16-20 days

---

## 📝 Notes

- لا تكتب أي كود الآن، هذه قائمة Tasks فقط
- اتبع الترتيب لتجنب التبعيات
- اختبر كل Phase قبل الانتقال للتالي
- استخدم Postman أو Thunder Client لاختبار الـ API
- احفظ التقدم في Git بعد كل Phase
