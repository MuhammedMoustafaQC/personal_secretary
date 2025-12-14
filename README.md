# Personal Secretary - Monorepo

مشروع Personal Secretary الشامل يحتوي على 3 مشاريع مستقلة في Monorepo واحد.

## المشاريع

### 📱 Mobile App
- **المسار:** `mobile/`
- **التقنية:** Flutter
- **الوصف:** تطبيق الموبايل الرئيسي لإدارة المهام والاستثمارات والجهات

### 🖥️ Backend API
- **المسار:** `backend/`
- **التقنية:** Node.js + Express + TypeScript + MongoDB
- **الوصف:** Backend API للتطبيق مع جميع الـ endpoints

### 📊 Admin Dashboard
- **المسار:** `dashboard/`
- **التقنية:** React + TypeScript + Vite
- **الوصف:** لوحة تحكم لإدارة المستخدمين والمهام والتقارير

---

## البدء السريع

### 1. Backend API
```bash
cd backend
npm install
cp .env.example .env
# عدّل ملف .env بالبيانات الخاصة بك
npm run dev
```

### 2. Admin Dashboard
```bash
cd dashboard
npm install
cp .env.example .env
# عدّل ملف .env بالبيانات الخاصة بك
npm run dev
```

### 3. Mobile App
```bash
cd mobile
flutter pub get
flutter run
```

---

## متطلبات التشغيل

### Backend
- Node.js v18+
- MongoDB 6.0+
- npm أو yarn

### Dashboard
- Node.js v18+
- npm أو yarn

### Mobile
- Flutter 3.16+
- Dart 3.2+
- Android Studio أو VS Code

---

## البنية العامة

```
personal_secretary/
├── backend/              # Node.js API
│   ├── src/
│   ├── uploads/
│   ├── package.json
│   └── .env.example
│
├── dashboard/            # React Admin
│   ├── src/
│   ├── public/
│   ├── package.json
│   └── .env.example
│
├── mobile/               # Flutter App
│   ├── lib/
│   ├── android/
│   ├── ios/
│   ├── pubspec.yaml
│   └── .env.example
│
├── docs/                 # وثائق المشروع
│   ├── backend_analysis.md
│   ├── dashboard_analysis.md
│   └── mobile_api_migration.md
│
└── README.md
```

---

## الـ Deployment

### Backend
```bash
cd backend
npm run build
npm start
```

### Dashboard
```bash
cd dashboard
npm run build
# رفع مجلد dist/ على الـ hosting
```

### Mobile
```bash
cd mobile
flutter build apk --release
# الملف في: build/app/outputs/flutter-apk/
```

---

## المساهمة

هذا مشروع شخصي، لكن يمكن المساهمة عبر:
1. فتح Issue للإبلاغ عن مشكلة
2. إرسال Pull Request مع وصف التعديلات

---

## الرخصة

هذا المشروع للاستخدام الشخصي.

---

## الدعم

للأسئلة والدعم، يُرجى فتح Issue في المستودع.

---

## 📋 حالة التطوير

### ✅ تم إنجازه

#### Backend API
- ✅ تهيئة المشروع والتبعيات
- ✅ إعداد TypeScript و MongoDB
- ✅ نماذج البيانات (User, Task, Friend)
- ✅ نظام المصادقة (Register, Login, JWT)
- ✅ إدارة المهام (CRUD operations)
- ✅ المهام الفرعية (Subtasks)
- ✅ إكمال المهام مع التفاصيل
- ✅ نظام الأصدقاء (Friend requests)
- ✅ البحث عن المستخدمين
- ✅ Middleware للحماية
- ✅ Validation للبيانات

#### Admin Dashboard
- ✅ تهيئة React + Vite + TypeScript
- ✅ تركيب Material-UI
- ✅ إعداد React Router
- ✅ إعداد React Query
- ✅ API Client مع Axios
- ✅ نظام المصادقة
- ✅ Protected Routes
- ✅ Dashboard Layout
- ✅ صفحة Analytics
- ✅ Toast Notifications

### 🔄 قيد التطوير

#### Backend
- ⏳ رفع الملفات (Multer)
- ⏳ إشعارات FCM
- ⏳ Recurring Tasks
- ⏳ Reports System

#### Dashboard
- ⏳ صفحة إدارة المستخدمين
- ⏳ صفحة إدارة المهام
- ⏳ Charts و Analytics
- ⏳ Reports Generation
- ⏳ Real-time updates

#### Mobile
- ⏳ Migration من Firebase إلى API
- ⏳ تكامل الـ API endpoints
- ⏳ نظام الأصدقاء
- ⏳ إكمال المهام مع الصور

---

## 🚀 الأوامر السريعة

### تشغيل جميع المشاريع معاً

```bash
# Terminal 1 - Backend
cd backend && npm run dev

# Terminal 2 - Dashboard
cd dashboard && npm run dev

# Terminal 3 - MongoDB
mongod

# Terminal 4 - Mobile
cd mobile && flutter run
```

---

## 🔗 API Endpoints

### Authentication
- `POST /api/auth/register` - تسجيل مستخدم جديد
- `POST /api/auth/login` - تسجيل دخول
- `GET /api/auth/profile` - جلب الملف الشخصي
- `PUT /api/auth/profile` - تحديث الملف الشخصي
- `PUT /api/auth/fcm-token` - تحديث FCM token

### Tasks
- `POST /api/tasks` - إنشاء مهمة
- `GET /api/tasks` - جلب المهام
- `GET /api/tasks/today` - مهام اليوم
- `GET /api/tasks/overdue` - المهام المتأخرة
- `GET /api/tasks/:id` - مهمة محددة
- `PUT /api/tasks/:id` - تحديث مهمة
- `DELETE /api/tasks/:id` - حذف مهمة
- `POST /api/tasks/:id/complete` - إكمال مهمة
- `POST /api/tasks/:id/subtasks` - إضافة مهمة فرعية
- `PATCH /api/tasks/:id/subtasks/:subTaskId/toggle` - تبديل حالة مهمة فرعية

### Friends
- `POST /api/friends/request` - إرسال طلب صداقة
- `GET /api/friends/requests` - جلب طلبات الصداقة
- `POST /api/friends/requests/:id/respond` - قبول/رفض طلب
- `GET /api/friends` - قائمة الأصدقاء
- `DELETE /api/friends/:id` - إزالة صديق
- `GET /api/friends/search` - البحث عن مستخدمين
