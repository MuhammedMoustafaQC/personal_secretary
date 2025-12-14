# Mobile API Migration - Tasks Summary

## ملخص سريع للمهام

هذا الملف يحتوي على ملخص مبسط للمهام. للتفاصيل الكاملة، راجع `API_MIGRATION.md`

---

## 🎯 الهدف
الانتقال من Firebase (Auth, Firestore) إلى Backend API مع إضافة Features جديدة

---

## ✅ Phase 1: API Setup (2 days)
- [ ] إزالة Firebase dependencies (ما عدا FCM)
- [ ] إضافة dio, flutter_secure_storage, hive
- [ ] إنشاء ApiClient مع interceptors
- [ ] إنشاء TokenStorage
- [ ] تعريف API endpoints

---

## ✅ Phase 2: Auth Migration (2 days)
- [ ] إنشاء AuthRepository (API-based)
- [ ] تحديث AuthBloc
- [ ] تحديث Login/Register pages
- [ ] Persist token في secure storage

---

## ✅ Phase 3: Tasks Migration (4 days)
- [ ] إنشاء TaskRepository (API-based)
- [ ] تحديث TaskModel (إضافة حقول جديدة)
- [ ] تحديث TasksBloc
- [ ] تحديث TasksPage (عرض اليوم + المتأخرة)
- [ ] إنشاء TaskCompletionDialog (صورة + جهة اتصال + ملاحظات)
- [ ] إنشاء SubTasksList widget
- [ ] إنشاء AssignTaskDialog
- [ ] إضافة search functionality

---

## ✅ Phase 4: Friends Module (3 days)
- [ ] إنشاء Friends feature structure
- [ ] إنشاء FriendModel & FriendRepository
- [ ] إنشاء FriendsBloc
- [ ] إنشاء FriendsPage (Tabs: Friends, Requests, Sent)
- [ ] إنشاء AddFriendDialog
- [ ] تحديث HomePage (إضافة Friends section)

---

## ✅ Phase 5: Other Modules (2 days)
- [ ] Investments migration (API calls)
- [ ] Contacts migration (API calls)
- [ ] Settings migration (API calls)

---

## ✅ Phase 6: FCM (1 day)
- [ ] FCM token management
- [ ] إرسال token للـ backend
- [ ] Notification handlers (التنقل عند الضغط)

---

## ✅ Phase 7: Config & Errors (1 day)
- [ ] Environment config (dev/prod URLs)
- [ ] Custom exceptions
- [ ] Error handling في Blocs

---

## ✅ Phase 8: Data Migration (2 days)
- [ ] تصدير البيانات من Firestore
- [ ] تحويل البيانات
- [ ] استيراد إلى MongoDB
- [ ] User migration flow

---

## ✅ Phase 9: UI Enhancements (2 days)
- [ ] Today + Overdue view مع stats
- [ ] Search functionality
- [ ] Loading states (shimmer)
- [ ] Empty states

---

## ✅ Phase 10: Testing (3 days)
- [ ] Unit tests
- [ ] Widget tests
- [ ] Integration tests
- [ ] Manual testing

---

## ✅ Phase 11: Optimization (2 days)
- [ ] Caching (Hive)
- [ ] Image compression
- [ ] Pagination

---

## ✅ Phase 12: Deployment (2 days)
- [ ] Build configuration
- [ ] Android APK
- [ ] iOS IPA (optional)
- [ ] Upload to stores

---

## 📊 Timeline: ~26 days

---

## 🔗 الملفات المرتبطة
- **التحليل الكامل:** `/docs/mobile_api_migration.md`
- **التفاصيل الكاملة:** `API_MIGRATION.md`
- **Backend Endpoints:** `/backend/ARCHITECTURE.md`
