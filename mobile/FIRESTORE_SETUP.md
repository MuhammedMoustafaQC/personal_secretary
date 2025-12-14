# 🔥 Firestore Database Setup Guide

## ✅ تم إنشاء قاعدة البيانات بنجاح!

Database ID: **personalsecretary**

---

## 📋 خطوات رفع Security Rules و Indexes

### الطريقة الأولى: Firebase Console (الأسهل) ✨

#### 1. رفع Security Rules:

1. افتح [Firebase Console](https://console.firebase.google.com/project/personalsecretary-2c41a/firestore)
2. اذهب إلى **Firestore Database** → **Rules**
3. احذف القواعد الموجودة
4. انسخ والصق محتوى ملف `firestore.rules` من مجلد المشروع
5. اضغط **Publish**

#### 2. رفع Indexes:

1. في نفس Firestore Console
2. اذهب إلى **Indexes** → **Composite**
3. لكل index في ملف `firestore.indexes.json`:
   - اضغط **Create Index**
   - اختر Collection
   - أضف الحقول بنفس الترتيب
   - اختر Ascending/Descending حسب الملف
   - اضغط **Create**

---

### الطريقة الثانية: Firebase CLI (أسرع)

إذا كان لديك Firebase CLI مثبت:

```bash
# تسجيل الدخول
firebase login

# التأكد من المشروع الصحيح
firebase use personalsecretary-2c41a

# رفع Rules و Indexes
firebase deploy --only firestore:rules,firestore:indexes
```

---

## 🔐 Security Rules المُطبقة

تم إنشاء قواعد أمان شاملة تشمل:

### ✅ القواعد الرئيسية:

| Collection | القراءة | الإنشاء | التعديل | الحذف |
|-----------|---------|---------|---------|--------|
| **users** | المالك أو Admin | المالك | المالك أو Admin | Admin فقط |
| **tasks** | المالك أو Admin | المالك | المالك أو Admin | المالك أو Admin |
| **accounts** | المالك أو Admin | المالك | المالك أو Admin | المالك أو Admin |
| **transactions** | المالك أو Admin | المالك | المالك أو Admin | المالك أو Admin |
| **investments** | المالك أو Admin | المالك | المالك أو Admin | المالك أو Admin |
| **prayer_tracking** | المالك أو Admin | المالك | المالك أو Admin | المالك أو Admin |
| **settings** | المالك أو Admin | المالك | المالك أو Admin | Admin فقط |

### 🛡️ ميزات الأمان:

- ✅ كل مستخدم يرى بياناته فقط
- ✅ Admin يمكنه الوصول لكل البيانات
- ✅ لا يمكن للمستخدم تعديل بيانات مستخدم آخر
- ✅ التحقق من `userId` في كل عملية
- ✅ منع الوصول غير المصرح به تماماً

---

## 📊 Indexes المُنشأة

تم إنشاء 8 indexes لتسريع الاستعلامات:

### 1️⃣ Tasks Indexes (3):
- `userId + status + dueDate` - للمهام المفلترة حسب الحالة
- `userId + dueDate + status` - للمهام المرتبة حسب التاريخ
- `userId + category + createdAt` - للمهام حسب الفئة

### 2️⃣ Transactions Indexes (2):
- `userId + date` - للمعاملات المرتبة حسب التاريخ
- `userId + accountId + date` - للمعاملات لحساب محدد

### 3️⃣ Accounts Index:
- `userId + accountType` - للحسابات حسب النوع

### 4️⃣ Investments Index:
- `userId + status + startDate` - للاستثمارات النشطة

### 5️⃣ Prayer Tracking Index:
- `userId + date` - لسجلات الصلاة اليومية

---

## 🧪 اختبار الاتصال

بعد رفع Rules و Indexes، اختبر التطبيق:

1. شغل التطبيق على المحاكي
2. سجل دخول
3. جرب فتح:
   - ✅ صفحة حسابي
   - ✅ صفحة المالية
   - ✅ صفحة الإعدادات
   - ✅ صفحة المهام

يجب أن تعمل جميع الصفحات **بدون أخطاء Firestore** الآن!

---

## ⚠️ ملاحظات مهمة:

### Database ID غير متطابق!

لاحظت أن Database ID الذي أنشأته: **`personalsecretary`**
بينما الكود يستخدم: **`(default)`**

**لإصلاح ذلك، لديك خيارين:**

#### الخيار 1: تعديل الكود (موصى به) ✅

في `firebase_options.dart`، أضف/عدل:

```dart
static const FirebaseOptions android = FirebaseOptions(
  // ... باقي الإعدادات
  databaseURL: 'https://personalsecretary.firebaseio.com', // إضافة هذا
);
```

#### الخيار 2: إنشاء قاعدة بيانات جديدة باسم (default)

إنشاء Firestore database جديد باسم `(default)` بدلاً من `personalsecretary`.

**الخيار 1 أفضل** لأن قاعدة البيانات موجودة بالفعل.

---

## 📚 مصادر إضافية:

- [Firestore Security Rules Docs](https://firebase.google.com/docs/firestore/security/get-started)
- [Firestore Indexes Docs](https://firebase.google.com/docs/firestore/query-data/indexing)
- [Firebase CLI Reference](https://firebase.google.com/docs/cli)

---

**تم إنشاء هذا الملف بواسطة Claude Code** 🤖
