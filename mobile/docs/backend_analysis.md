# Backend API - تحليل تفصيلي

## نظرة عامة
Backend RESTful API مبني على Node.js + Express + TypeScript + MongoDB + Mongoose

**Database Name:** `personal_secretary_db`

---

## التقنيات المستخدمة

### Core Stack
- **Runtime:** Node.js (v18+)
- **Framework:** Express.js
- **Language:** TypeScript
- **Database:** MongoDB
- **ODM:** Mongoose
- **Authentication:** JWT (jsonwebtoken)
- **Validation:** express-validator أو Joi
- **Environment:** dotenv

### Additional Libraries
- **Password Hashing:** bcryptjs
- **CORS:** cors
- **Logging:** morgan / winston
- **File Upload:** multer (للصور والمرفقات)
- **Push Notifications:** firebase-admin (FCM)
- **Date Handling:** date-fns

---

## البنية المعمارية (Architecture Pattern)

### Pattern: MVC + Service Layer
```
backend/
├── src/
│   ├── config/         # Database, JWT, FCM configs
│   ├── models/         # Mongoose schemas
│   ├── controllers/    # Request handlers
│   ├── services/       # Business logic
│   ├── routes/         # API endpoints
│   ├── middlewares/    # Auth, validation, error handling
│   ├── utils/          # Helper functions
│   └── types/          # TypeScript types/interfaces
├── uploads/            # Uploaded files
├── .env.example
├── .gitignore
├── package.json
├── tsconfig.json
└── server.ts           # Entry point
```

---

## قاعدة البيانات - MongoDB Collections

### 1. Users Collection
```typescript
{
  _id: ObjectId,
  name: string,
  email: string,
  phone: string,
  password: string (hashed),
  profileImage?: string,
  fcmToken?: string,
  isActive: boolean,
  isSuspended: boolean,
  suspensionEndDate?: Date,
  suspensionCount: number,
  createdAt: Date,
  updatedAt: Date
}
```

### 2. Tasks Collection
```typescript
{
  _id: ObjectId,
  userId: ObjectId (ref: User),
  title: string,
  description?: string,
  category: enum ['personal', 'work', 'shopping', 'other'],
  priority: enum ['low', 'medium', 'high'],
  dueDate: Date,
  dueTime?: string,
  reminderEnabled: boolean,
  reminderTime?: Date,
  
  // Recurrence
  isRecurring: boolean,
  recurrencePattern?: enum ['daily', 'weekly', 'monthly', 'yearly'],
  recurrenceInterval?: number,
  recurrenceEndDate?: Date,
  recurrenceGroupId?: string,
  
  // Assignment
  isAssigned: boolean,
  assignedBy?: ObjectId (ref: User),
  assignedTo?: ObjectId (ref: User),
  assignmentStatus?: enum ['pending', 'accepted', 'rejected'],
  
  // Completion
  isCompleted: boolean,
  completedAt?: Date,
  completionImageUrl?: string,
  completionContactName?: string,
  completionContactPhone?: string,
  completionNotes?: string,
  
  // Sub-tasks
  subTasks: [{
    id: string,
    title: string,
    isCompleted: boolean,
    addedBy: ObjectId (ref: User)
  }],
  
  createdAt: Date,
  updatedAt: Date
}
```

### 3. Friends Collection
```typescript
{
  _id: ObjectId,
  userId: ObjectId (ref: User),
  friendId: ObjectId (ref: User),
  status: enum ['pending', 'accepted', 'rejected'],
  requestedAt: Date,
  respondedAt?: Date
}
```

### 4. Reports Collection
```typescript
{
  _id: ObjectId,
  reportedUserId: ObjectId (ref: User),
  reportedBy: ObjectId (ref: User),
  reason: string,
  createdAt: Date
}
```

### 5. Investments Collection
```typescript
{
  _id: ObjectId,
  userId: ObjectId (ref: User),
  name: string,
  type: enum ['stock', 'gold', 'certificate'],
  targetValue?: number,
  monthlyReturn?: number,
  notes?: string,
  createdAt: Date,
  updatedAt: Date
}
```

### 6. InvestmentTransactions Collection
```typescript
{
  _id: ObjectId,
  assetId: ObjectId (ref: Investment),
  userId: ObjectId (ref: User),
  type: enum ['buy', 'sell'],
  amount: number,
  price: number,
  quantity: number,
  date: Date,
  notes?: string,
  createdAt: Date
}
```

### 7. Contacts Collection
```typescript
{
  _id: ObjectId,
  userId: ObjectId (ref: User),
  name: string,
  phone: string,
  email?: string,
  address?: string,
  birthDate?: Date,
  reminderEnabled: boolean,
  notes?: string,
  createdAt: Date,
  updatedAt: Date
}
```

---

## API Endpoints Structure

### Authentication
- `POST /api/auth/register` - تسجيل مستخدم جديد
- `POST /api/auth/login` - تسجيل الدخول
- `POST /api/auth/logout` - تسجيل الخروج
- `POST /api/auth/refresh-token` - تجديد الـ token
- `POST /api/auth/forgot-password` - نسيت كلمة المرور
- `POST /api/auth/reset-password` - إعادة تعيين كلمة المرور

### Users
- `GET /api/users/profile` - جلب بيانات المستخدم
- `PUT /api/users/profile` - تحديث البيانات
- `POST /api/users/upload-profile-image` - رفع صورة البروفايل
- `PUT /api/users/fcm-token` - تحديث FCM token
- `GET /api/users/search` - البحث عن مستخدمين (بالاسم/رقم)

### Tasks
- `GET /api/tasks` - جلب المهام (query: status, date, category)
- `GET /api/tasks/today` - مهام اليوم + المتأخرة
- `GET /api/tasks/:id` - تفاصيل مهمة
- `POST /api/tasks` - إنشاء مهمة
- `PUT /api/tasks/:id` - تحديث مهمة
- `DELETE /api/tasks/:id` - حذف مهمة
- `POST /api/tasks/:id/complete` - إتمام مهمة (مع المرفقات)
- `POST /api/tasks/:id/assign` - تعيين مهمة لصديق
- `PUT /api/tasks/:id/assignment-response` - قبول/رفض مهمة معينة
- `POST /api/tasks/:id/subtasks` - إضافة sub-task
- `PUT /api/tasks/:id/subtasks/:subtaskId` - تحديث sub-task
- `DELETE /api/tasks/:id/subtasks/:subtaskId` - حذف sub-task
- `GET /api/tasks/assigned/sent` - المهام المُرسلة للأصدقاء
- `GET /api/tasks/assigned/received` - المهام المُستلمة من الأصدقاء

### Friends
- `GET /api/friends` - قائمة الأصدقاء
- `GET /api/friends/requests` - طلبات الصداقة الواردة
- `GET /api/friends/sent-requests` - طلبات الصداقة المُرسلة
- `POST /api/friends/request` - إرسال طلب صداقة
- `PUT /api/friends/request/:id/accept` - قبول طلب
- `PUT /api/friends/request/:id/reject` - رفض طلب
- `DELETE /api/friends/:id` - إزالة صديق

### Reports
- `POST /api/reports` - الإبلاغ عن مستخدم
- `GET /api/reports/my-reports` - تقارير المستخدم

### Investments
- `GET /api/investments` - جلب الاستثمارات
- `GET /api/investments/:id` - تفاصيل استثمار
- `POST /api/investments` - إضافة استثمار
- `PUT /api/investments/:id` - تحديث استثمار
- `DELETE /api/investments/:id` - حذف استثمار
- `GET /api/investments/:id/transactions` - معاملات استثمار
- `POST /api/investments/:id/transactions` - إضافة معاملة

### Contacts
- `GET /api/contacts` - جلب جهات الاتصال
- `GET /api/contacts/:id` - تفاصيل جهة اتصال
- `POST /api/contacts` - إضافة جهة اتصال
- `PUT /api/contacts/:id` - تحديث جهة اتصال
- `DELETE /api/contacts/:id` - حذف جهة اتصال

### Settings
- `GET /api/settings` - جلب إعدادات المستخدم
- `PUT /api/settings` - تحديث الإعدادات

---

## Business Logic Rules

### Task Assignment Rules
- المستخدم يقدر يعين مهمة **فقط للأصدقاء** (status = 'accepted')
- الحد الأقصى للمهام المعينة لصديق واحد: **10 مهام** (pending + accepted)
- المستلم يقدر يقبل أو يرفض المهمة
- المعين **لا يقدر** يعدل المهمة المعينة (title, category, priority)
- المعين يقدر **فقط** يضيف sub-tasks

### Recurrence Rules
- الحد الأقصى للتكرار: **3650 يوم** (10 سنوات)
- لو مفيش recurrenceEndDate، النظام يولد 3650 يوم تلقائياً
- عند التعديل/الحذف: prompt "this only" vs "all future"
- جميع المهام المتكررة تشترك في `recurrenceGroupId`

### Spam Prevention
- 5 بلاغات من **5 مستخدمين مختلفين** = إيقاف 7 أيام
- أثناء الإيقاف: لا يقدر يرسل مهام أو طلبات صداقة
- يقدر يكمل المهام الحالية المعينة له

### Friend Requests
- لا يقدر يرسل طلب صداقة لنفس الشخص مرتين
- يقدر يلغي الطلب قبل الرد
- بعد الرفض، يقدر يرسل طلب جديد

### File Uploads
- الصور: max 5MB، formats: jpg, png, jpeg
- مجلد uploads يحتوي على: profiles/, tasks/, investments/

---

## Authentication & Authorization

### JWT Strategy
- **Access Token:** expires in 24h
- **Refresh Token:** expires in 7 days (optional)
- Token يحتوي على: userId, email, name

### Middleware Protection
- جميع الـ endpoints محمية بـ `authMiddleware` ما عدا:
  - `/api/auth/register`
  - `/api/auth/login`
  - `/api/auth/forgot-password`

### Authorization Checks
- المستخدم يقدر يوصل **فقط** لبياناته
- عند حذف/تعديل task: check ownership
- عند assign task: check friendship status

---

## Error Handling

### Error Response Format
```json
{
  "success": false,
  "message": "Error message in Arabic",
  "errors": [
    {
      "field": "email",
      "message": "البريد الإلكتروني غير صالح"
    }
  ]
}
```

### HTTP Status Codes
- `200` - Success
- `201` - Created
- `400` - Bad Request (validation errors)
- `401` - Unauthorized
- `403` - Forbidden
- `404` - Not Found
- `409` - Conflict (duplicate entry)
- `500` - Internal Server Error

---

## Push Notifications (FCM)

### Notification Triggers
1. **Task Assignment:** لما حد يعينلك مهمة
2. **Friend Request:** لما حد يرسلك طلب صداقة
3. **Task Reminder:** قبل موعد المهمة بـ 30 دقيقة (configurable)
4. **Assignment Response:** لما صديق يقبل/يرفض مهمة معينة
5. **Contact Birthday:** في يوم عيد ميلاد جهة اتصال

### FCM Integration
- Backend يستخدم `firebase-admin` SDK
- المستخدم يرسل FCM token من الـ mobile app
- Token يتحفظ في `users.fcmToken`

---

## Environment Variables (.env)

```env
# Server
PORT=5000
NODE_ENV=development

# Database
MONGODB_URI=mongodb://localhost:27017/personal_secretary_db

# JWT
JWT_SECRET=your-super-secret-key-change-in-production
JWT_EXPIRES_IN=24h

# File Upload
MAX_FILE_SIZE=5242880
UPLOAD_PATH=./uploads

# FCM
FIREBASE_SERVICE_ACCOUNT_PATH=./firebase-service-account.json

# CORS
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173
```

---

## Security Considerations

### Input Validation
- جميع الـ inputs يتم validate قبل الحفظ
- استخدام express-validator أو Joi
- Sanitize HTML في الـ notes والـ descriptions

### Password Security
- كلمة المرور min 8 characters
- يتم hash باستخدام bcrypt (salt rounds: 10)
- لا يتم إرجاع password في أي response

### Rate Limiting
- تحديد عدد الطلبات في الدقيقة (مثلاً 100 request/min)
- استخدام `express-rate-limit`

### SQL/NoSQL Injection Prevention
- استخدام Mongoose يحمي من NoSQL injection
- عدم استخدام `$where` بدون validation

---

## Testing Strategy (Future)

### Unit Tests
- Models validation
- Services business logic
- Utility functions

### Integration Tests
- API endpoints
- Database operations
- Authentication flow

### Testing Libraries
- Jest
- Supertest
- MongoDB Memory Server

---

## Deployment Considerations

### Production Setup
- استخدام PM2 لإدارة الـ process
- Enable HTTPS
- استخدام nginx كـ reverse proxy
- MongoDB Atlas للـ production database
- Environment variables في server config (لا تحفظ في git)

### Logging
- استخدام winston للـ logging
- Log levels: error, warn, info, debug
- حفظ logs في ملفات منفصلة

### Monitoring
- Health check endpoint: `GET /health`
- Monitor CPU, Memory, Response time
- Database connection status

---

## Future Enhancements

### Phase 2 Features
- Real-time notifications (Socket.IO)
- Email notifications
- Export data (PDF, Excel)
- Backup/Restore functionality
- Multi-language support in API
- API versioning (/api/v1, /api/v2)

### Performance Optimizations
- Caching (Redis)
- Database indexing
- Pagination optimization
- Image compression
- CDN for static files
