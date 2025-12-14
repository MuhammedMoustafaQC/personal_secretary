# Flutter Mobile App - API Migration Plan

## نظرة عامة
خطة الانتقال من Firebase إلى Backend API مع الحفاظ على جميع Features الحالية + إضافة Features جديدة

---

## Current State (Firebase)

### Firebase Services Used
- **Authentication:** Firebase Auth (Email/Password)
- **Database:** Cloud Firestore
- **Storage:** Firebase Storage (للصور)
- **Notifications:** Firebase Cloud Messaging (FCM)

### Collections Structure
- `users/`
- `tasks/`
- `investments/`
- `investment_transactions/`
- `contacts/`
- `settings/`

---

## Migration Strategy

### Phase 1: Backend Integration (Week 1-2)
1. إنشاء API service layer
2. دمج Authentication endpoints
3. استبدال Firestore queries بـ API calls
4. اختبار الـ CRUD operations

### Phase 2: New Features (Week 3-4)
1. Friends system implementation
2. Task assignment workflow
3. Sub-tasks management
4. Enhanced task completion with attachments
5. Recurrence pre-generation

### Phase 3: Testing & Migration (Week 5)
1. Data migration من Firestore إلى MongoDB
2. Testing جميع الـ flows
3. Performance optimization
4. Deployment

---

## Architecture Changes

### New Folder Structure
```
lib/
├── core/
│   ├── api/              # NEW: API layer
│   │   ├── api_client.dart
│   │   ├── api_endpoints.dart
│   │   ├── api_interceptors.dart
│   │   └── api_response.dart
│   ├── auth/             # UPDATED: JWT-based auth
│   │   ├── auth_repository.dart
│   │   ├── auth_service.dart
│   │   └── token_storage.dart
│   ├── errors/
│   └── utils/
├── features/
│   ├── auth/             # UPDATED: API auth
│   ├── tasks/            # UPDATED: API + new features
│   ├── friends/          # NEW: Friends system
│   ├── investments/      # UPDATED: API integration
│   ├── contacts/         # UPDATED: API integration
│   └── settings/         # UPDATED: API settings
└── main.dart
```

---

## API Integration Details

### 1. HTTP Client Setup
**Package:** `dio` (recommended) أو `http`

**Features:**
- Interceptors for auth token
- Error handling
- Retry logic
- Logging (في development)

**Example Structure:**
```dart
// lib/core/api/api_client.dart
class ApiClient {
  final Dio dio;
  
  ApiClient() {
    dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiUrl,
      connectTimeout: Duration(seconds: 10),
      receiveTimeout: Duration(seconds: 10),
    ));
    
    // Add interceptors
    dio.interceptors.add(AuthInterceptor());
    dio.interceptors.add(LoggingInterceptor());
  }
}
```

### 2. Authentication Migration

#### من Firebase Auth إلى JWT
- **Current:** `FirebaseAuth.instance.currentUser`
- **New:** JWT token stored in `FlutterSecureStorage`

#### Changes Required:
- Login/Register: Call API endpoints
- Token storage: Use `flutter_secure_storage`
- Token refresh: Implement refresh token logic
- Logout: Clear local token + call logout API

### 3. Data Layer Changes

#### Current (Firestore)
```dart
final tasks = await FirebaseFirestore.instance
  .collection('tasks')
  .where('userId', isEqualTo: userId)
  .get();
```

#### New (API)
```dart
final response = await apiClient.get('/tasks', 
  queryParameters: {'userId': userId});
final tasks = (response.data as List)
  .map((json) => TaskModel.fromJson(json))
  .toList();
```

---

## New Features Implementation

### 1. Friends System

#### UI Components
- **FriendsPage**: عرض قائمة الأصدقاء
- **FriendRequestsPage**: الطلبات الواردة/الصادرة
- **AddFriendDialog**: إرسال طلب صداقة
- **FriendSearchDelegate**: البحث عن أصدقاء

#### API Calls
- `GET /api/friends` - جلب الأصدقاء
- `POST /api/friends/request` - إرسال طلب
- `PUT /api/friends/request/:id/accept` - قبول
- `PUT /api/friends/request/:id/reject` - رفض

#### State Management
- `FriendsBloc` أو `FriendsProvider`
- States: Loading, Loaded, Error
- Events: LoadFriends, SendRequest, AcceptRequest, etc.

### 2. Task Assignment

#### UI Changes
- **AssignTaskDialog**: اختيار صديق من القائمة مع search
- **AssignedTasksPage**: المهام المرسلة/المستلمة
- **AssignmentResponseDialog**: قبول/رفض مهمة معينة

#### API Calls
- `POST /api/tasks/:id/assign` - تعيين مهمة
- `GET /api/tasks/assigned/sent` - المهام المرسلة
- `GET /api/tasks/assigned/received` - المهام المستلمة
- `PUT /api/tasks/:id/assignment-response` - قبول/رفض

#### Validation
- Check: هل المستخدم صديق؟
- Check: عدد المهام المعينة < 10
- Show error if limit reached

### 3. Enhanced Task Completion

#### Current Flow
- Mark task as completed (checkbox)
- No additional data

#### New Flow
- **CompletionDialog** with:
  - Optional image upload
  - Optional contact selection (name + phone)
  - Optional notes
- Submit completion with attachments
- `POST /api/tasks/:id/complete` with FormData

#### UI Components
- Image picker (من Gallery أو Camera)
- Contact picker (من جهات الاتصال المحفوظة)
- Text field for notes
- Preview selected data

### 4. Sub-Tasks Management

#### UI Changes
- Sub-tasks list في TaskDetailsPage
- Add sub-task button (if assignee)
- Checkbox لإتمام sub-task
- Delete sub-task (swipe to delete)

#### Permissions
- Creator: يقدر يشوف بس
- Assignee: يقدر يضيف/يعدل/يحذف

#### API Calls
- `POST /api/tasks/:id/subtasks` - إضافة
- `PUT /api/tasks/:id/subtasks/:subtaskId` - تحديث
- `DELETE /api/tasks/:id/subtasks/:subtaskId` - حذف

### 5. Recurring Tasks

#### UI Changes
- **Recurrence settings** في AddTaskPage:
  - Pattern: Daily, Weekly, Monthly, Yearly
  - Interval: كل كام (يوم/أسبوع/شهر)
  - End date (optional, max 10 years)
- **Edit/Delete prompt**:
  - "This task only"
  - "All future tasks"

#### Backend Logic
- Backend يولد المهام المتكررة تلقائياً
- Mobile يعرض المهام بشكل طبيعي
- عند التعديل: إرسال choice للـ backend

---

## State Management Updates

### Current: BLoC Pattern
- Maintain BLoC pattern for consistency
- Update events to call API instead of Firebase

### Blocs to Update
1. **AuthBloc**
   - Events: Login, Register, Logout, RefreshToken
   - States: Authenticated, Unauthenticated, Loading, Error

2. **TasksBloc**
   - Events: LoadTasks, AddTask, UpdateTask, DeleteTask, CompleteTask, AssignTask
   - States: TasksLoaded, TasksLoading, TasksError

3. **FriendsBloc** (NEW)
   - Events: LoadFriends, SendRequest, AcceptRequest, RejectRequest
   - States: FriendsLoaded, FriendsLoading, FriendsError

4. **InvestmentsBloc**
   - Update to use API calls
   - Maintain existing events/states

---

## UI/UX Enhancements

### 1. Today + Overdue Tasks View
- **Current:** منفصلة (اليوم / متأخرة)
- **New:** قائمة واحدة مع فاصل
- Add inline stats (عدد المهام، المكتملة، المتبقية)

### 2. Task Search
- Search bar in TasksPage
- Search by: Title, Category, Date range
- Debounced input (500ms)

### 3. Completion Dialog
- Rich dialog with:
  - Image section (tap to add)
  - Contact section (tap to select)
  - Notes section (multiline input)
  - Preview attachments
- Confirm button: "إتمام المهمة"

### 4. Friends Section
- New section في HomePage
- Show: Friends count, Pending requests count
- Navigate to FriendsPage

---

## Data Migration Plan

### Step 1: Export from Firestore
- Script to export all collections to JSON
- Include users, tasks, investments, contacts

### Step 2: Transform Data
- Convert Firestore structure to MongoDB structure
- Generate IDs (UUID → ObjectId)
- Map field names if needed

### Step 3: Import to MongoDB
- Use mongoimport or custom script
- Validate data integrity
- Test with sample users

### Step 4: User Migration
- Users keep using Firebase Auth initially
- Prompt to "Upgrade to new version"
- On upgrade: Create account on new backend with same credentials

---

## Error Handling

### Network Errors
- Show retry button
- Cache last successful response (optional)
- Offline mode: Show cached data with indicator

### API Errors
- 400: Show validation errors
- 401: Logout and redirect to login
- 403: Show "Access denied" message
- 404: Show "Not found"
- 500: Show "Server error, try again later"

### User Feedback
- Toast messages for success/error
- Loading indicators during API calls
- Shimmer effect while loading lists

---

## Notifications

### FCM Integration (Keep)
- Firebase Messaging plugin remains
- Token sent to backend: `PUT /api/users/fcm-token`
- Backend sends notifications via Firebase Admin SDK

### Notification Types
1. Task assigned to you
2. Friend request received
3. Task reminder (30 min before)
4. Assignment response (accepted/rejected)
5. Contact birthday reminder

---

## Performance Considerations

### API Caching
- Cache responses locally (using Hive or SharedPreferences)
- Cache duration: 5 minutes
- Invalidate on user action (add, update, delete)

### Pagination
- Load tasks in batches (50 per page)
- Infinite scroll or "Load more" button
- Implement in TasksPage

### Image Optimization
- Compress images before upload (using flutter_image_compress)
- Max size: 1MB
- Resize to reasonable dimensions (1024x1024)

---

## Testing Plan

### Unit Tests
- API client
- Models (fromJson, toJson)
- Blocs (events, states)
- Utility functions

### Widget Tests
- UI components
- Forms validation
- Navigation

### Integration Tests
- Login flow
- Task CRUD operations
- Assignment workflow
- Completion flow

---

## Dependencies Changes

### Remove (Firebase)
```yaml
firebase_core: ^x.x.x       # REMOVE
firebase_auth: ^x.x.x       # REMOVE
cloud_firestore: ^x.x.x     # REMOVE
firebase_storage: ^x.x.x    # REMOVE
```

### Add (API & New Features)
```yaml
# HTTP Client
dio: ^5.4.0                 # ADD
pretty_dio_logger: ^1.3.1   # ADD (dev only)

# Storage
flutter_secure_storage: ^9.0.0  # ADD (JWT tokens)
hive: ^2.2.3                # ADD (caching)
hive_flutter: ^1.1.0        # ADD

# Image Handling
image_picker: ^1.0.7        # KEEP
flutter_image_compress: ^2.1.0  # ADD

# Contacts
contacts_service: ^0.6.3    # KEEP (or use new plugin)

# Keep Existing
firebase_messaging: ^14.7.10  # KEEP (FCM)
flutter_bloc: ^8.1.3        # KEEP
equatable: ^2.0.5           # KEEP
intl: ^0.18.1               # KEEP
```

---

## Configuration

### API URL Configuration
```dart
// lib/core/config/app_config.dart
class AppConfig {
  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:5000/api',
  );
  
  static const String apiUrlProduction = 'https://your-domain.com/api';
  
  static String get baseUrl {
    return const bool.fromEnvironment('dart.vm.product')
        ? apiUrlProduction
        : apiUrl;
  }
}
```

### Build Flavors (Optional)
- Development: localhost API
- Staging: staging server
- Production: production server

---

## Rollout Strategy

### Beta Testing
- Release to 10-20 beta users
- Collect feedback
- Fix critical bugs
- Monitor API performance

### Gradual Rollout
- Week 1: 10% of users
- Week 2: 25% of users
- Week 3: 50% of users
- Week 4: 100% of users

### Rollback Plan
- Keep Firebase dependency as fallback
- Feature flag to switch between Firebase/API
- Quick rollback if critical issues

---

## Documentation Updates

### User-Facing
- Update README with new features
- Create user guide for:
  - Friends system
  - Task assignment
  - Enhanced completion

### Developer-Facing
- API integration guide
- State management flow
- Testing guidelines
- Deployment instructions

---

## Success Metrics

### Performance
- API response time < 500ms
- App startup time < 3s
- Smooth animations (60 FPS)

### Reliability
- Crash-free rate > 99.5%
- API success rate > 99%
- Notification delivery > 95%

### User Engagement
- Daily active users
- Tasks created/completed per user
- Friends added per user
- Feature adoption rate

---

## Future Mobile Features (Phase 3+)

### Advanced Features
- Offline mode with sync
- Voice input for tasks
- Smart task suggestions (ML)
- Calendar integration
- Widget support (home screen)
- Wear OS app
- Dark theme
- Custom themes

### Social Features
- Task templates sharing
- Public achievements
- Leaderboards (optional)
