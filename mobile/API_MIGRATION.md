# Flutter Mobile - API Migration Tasks

## 📋 قائمة المهام الكاملة

---

## Phase 1: API Layer Setup

### ✅ Task 1.1: Update Dependencies
**File:** `pubspec.yaml`
- [ ] Remove Firebase dependencies:
  ```yaml
  # REMOVE:
  # firebase_core
  # firebase_auth
  # cloud_firestore
  # firebase_storage
  ```
- [ ] Add new dependencies:
  ```yaml
  # ADD:
  dio: ^5.4.0
  flutter_secure_storage: ^9.0.0
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  image_picker: ^1.0.7
  flutter_image_compress: ^2.1.0
  ```
- [ ] Keep existing:
  ```yaml
  # KEEP:
  firebase_messaging: ^14.7.10  # For FCM
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  intl: ^0.18.1
  ```
- [ ] Run `flutter pub get`

### ✅ Task 1.2: Create API Client
**File:** `lib/core/api/api_client.dart`
- [ ] Create Dio instance
- [ ] Set baseUrl from environment (development vs production)
- [ ] Set timeout: connectTimeout: 10s, receiveTimeout: 10s
- [ ] Export ApiClient class

### ✅ Task 1.3: Auth Interceptor
**File:** `lib/core/api/interceptors/auth_interceptor.dart`
- [ ] Extend Dio Interceptor
- [ ] onRequest:
  - Get token from FlutterSecureStorage
  - Add Authorization header: `Bearer $token`
- [ ] Export AuthInterceptor

### ✅ Task 1.4: Logging Interceptor
**File:** `lib/core/api/interceptors/logging_interceptor.dart`
- [ ] Extend Dio Interceptor
- [ ] Log requests: method, url, headers, body (في development فقط)
- [ ] Log responses: status code, data
- [ ] Log errors: status code, message
- [ ] Export LoggingInterceptor

### ✅ Task 1.5: API Endpoints
**File:** `lib/core/api/api_endpoints.dart`
- [ ] Define all endpoint constants:
  ```dart
  class ApiEndpoints {
    // Auth
    static const String login = '/auth/login';
    static const String register = '/auth/register';
    static const String logout = '/auth/logout';
    
    // Users
    static const String profile = '/users/profile';
    static const String uploadProfileImage = '/users/upload-profile-image';
    static const String updateFcmToken = '/users/fcm-token';
    
    // Tasks
    static const String tasks = '/tasks';
    static const String todayTasks = '/tasks/today';
    static const String completeTask = '/tasks/:id/complete';
    static const String assignTask = '/tasks/:id/assign';
    // ... etc
  }
  ```

### ✅ Task 1.6: API Response Model
**File:** `lib/core/api/api_response.dart`
- [ ] Create ApiResponse<T> class:
  ```dart
  class ApiResponse<T> {
    final bool success;
    final T? data;
    final String? message;
    final List<ApiError>? errors;
  }
  ```
- [ ] Create ApiError class:
  ```dart
  class ApiError {
    final String? field;
    final String message;
  }
  ```
- [ ] Add fromJson factory methods

### ✅ Task 1.7: Token Storage
**File:** `lib/core/auth/token_storage.dart`
- [ ] Use FlutterSecureStorage
- [ ] saveToken(String token): Write to secure storage
- [ ] getToken(): Read from secure storage
- [ ] deleteToken(): Delete token
- [ ] hasToken(): Check if token exists

---

## Phase 2: Authentication Migration

### ✅ Task 2.1: Auth Repository
**File:** `lib/core/auth/auth_repository.dart`
- [ ] login(email, password):
  - POST /auth/login
  - Save token using TokenStorage
  - Return user
- [ ] register(name, email, phone, password):
  - POST /auth/register
  - Save token
  - Return user
- [ ] logout():
  - POST /auth/logout (optional)
  - Delete token
- [ ] getCurrentUser():
  - GET /users/profile
  - Return user
- [ ] updateFcmToken(token):
  - PUT /users/fcm-token

### ✅ Task 2.2: Update Auth Bloc
**File:** `lib/features/auth/presentation/bloc/auth_bloc.dart`
- [ ] Update events:
  - LoginRequested(email, password)
  - RegisterRequested(name, email, phone, password)
  - LogoutRequested
  - CheckAuthStatus
- [ ] Update states:
  - Authenticated(user)
  - Unauthenticated
  - AuthLoading
  - AuthError(message)
- [ ] Update handlers:
  - Use AuthRepository instead of FirebaseAuth
  - Handle API errors
  - Store user in state

### ✅ Task 2.3: Update Login Page
**File:** `lib/features/auth/presentation/pages/login_page.dart`
- [ ] No major changes needed (form UI remains same)
- [ ] Ensure it dispatches LoginRequested event
- [ ] Handle AuthError state (show error message)

### ✅ Task 2.4: Update Register Page
**File:** `lib/features/auth/presentation/pages/register_page.dart`
- [ ] Add phone field to form
- [ ] Dispatch RegisterRequested event with phone
- [ ] Handle errors

### ✅ Task 2.5: Auth Persistence
**File:** `lib/main.dart`
- [ ] On app startup:
  - Check if token exists (TokenStorage.hasToken())
  - If yes, dispatch CheckAuthStatus event
  - If valid, navigate to home
  - If invalid/expired, navigate to login

---

## Phase 3: Tasks Module Migration

### ✅ Task 3.1: Task Repository
**File:** `lib/features/tasks/data/repositories/task_repository.dart`
- [ ] getTasks(filters):
  - GET /tasks?status=...&category=...
  - Return List<TaskModel>
- [ ] getTodayTasks():
  - GET /tasks/today
  - Return List<TaskModel>
- [ ] getTaskById(id):
  - GET /tasks/:id
  - Return TaskModel
- [ ] createTask(task):
  - POST /tasks
  - Return TaskModel
- [ ] updateTask(id, task):
  - PUT /tasks/:id
  - Return TaskModel
- [ ] deleteTask(id, option):
  - DELETE /tasks/:id?option=this|all
  - Return success
- [ ] completeTask(id, completionData):
  - POST /tasks/:id/complete (with FormData)
  - Return TaskModel
- [ ] assignTask(id, friendId):
  - POST /tasks/:id/assign
  - Return TaskModel
- [ ] respondToAssignment(id, response):
  - PUT /tasks/:id/assignment-response
  - Return TaskModel
- [ ] addSubTask(taskId, subTask):
  - POST /tasks/:id/subtasks
  - Return TaskModel
- [ ] updateSubTask(taskId, subTaskId, data):
  - PUT /tasks/:id/subtasks/:subTaskId
- [ ] deleteSubTask(taskId, subTaskId):
  - DELETE /tasks/:id/subtasks/:subTaskId
- [ ] getAssignedTasks(type):
  - GET /tasks/assigned/sent or /received
  - Return List<TaskModel>

### ✅ Task 3.2: Update Task Model
**File:** `lib/features/tasks/data/models/task_model.dart`
- [ ] Add new fields to TaskModel:
  ```dart
  final String? imageUrl;
  final String? contactName;
  final String? contactPhone;
  final String? recurrenceGroupId;
  final TaskCompletionDetails? completionDetails;
  final TaskAssignment? assignment;
  final List<SubTask> subTasks;
  ```
- [ ] Create SubTask model:
  ```dart
  class SubTask {
    final String id;
    final String title;
    final bool isCompleted;
    final String addedBy;
  }
  ```
- [ ] Create TaskAssignment model:
  ```dart
  class TaskAssignment {
    final String assignedBy;
    final String assignedTo;
    final String status; // pending, accepted, rejected
  }
  ```
- [ ] Create TaskCompletionDetails model:
  ```dart
  class TaskCompletionDetails {
    final DateTime completedAt;
    final String? imageUrl;
    final String? contactName;
    final String? contactPhone;
    final String? notes;
  }
  ```
- [ ] Update fromJson/toJson methods

### ✅ Task 3.3: Update Tasks Bloc
**File:** `lib/features/tasks/presentation/bloc/tasks_bloc.dart`
- [ ] Update events:
  - LoadTasks(filters)
  - LoadTodayTasks
  - AddTask(task)
  - UpdateTask(id, task)
  - DeleteTask(id, option)
  - CompleteTask(id, completionData)
  - AssignTask(id, friendId)
  - RespondToAssignment(id, response)
  - AddSubTask(taskId, subTask)
  - UpdateSubTask(taskId, subTaskId, data)
  - DeleteSubTask(taskId, subTaskId)
- [ ] Update states:
  - TasksLoaded(tasks)
  - TasksLoading
  - TasksError(message)
- [ ] Update handlers:
  - Use TaskRepository instead of Firestore
  - Handle API errors

### ✅ Task 3.4: Update Tasks Page
**File:** `lib/features/tasks/presentation/pages/tasks_page.dart`
- [ ] Update to show today + overdue tasks in single list
- [ ] Add inline stats (total, completed, pending)
- [ ] Add search bar (SearchDelegate)
- [ ] Add filter chips (category, priority, status)
- [ ] Update list to use new TaskModel fields
- [ ] Add "Assigned Tasks" tab/section

### ✅ Task 3.5: Task Completion Dialog
**File:** `lib/features/tasks/presentation/widgets/task_completion_dialog.dart`
- [ ] Create new widget: TaskCompletionDialog
- [ ] Show:
  - Image upload section (optional)
  - Contact selection section (optional)
  - Notes text field (optional)
  - Confirm button: "إتمام المهمة"
- [ ] Use ImagePicker for image
- [ ] Use contacts picker for contact (or show list from Contacts feature)
- [ ] On confirm:
  - Upload image if selected (convert to base64 or multipart)
  - Call completeTask API
  - Show success toast

### ✅ Task 3.6: Sub-Tasks Widget
**File:** `lib/features/tasks/presentation/widgets/sub_tasks_list.dart`
- [ ] Create SubTasksList widget
- [ ] Display list of sub-tasks with checkboxes
- [ ] If user is assignee:
  - Show "Add SubTask" button
  - Allow edit/delete sub-tasks
- [ ] If user is creator:
  - Read-only view
- [ ] Update sub-task checkbox → call updateSubTask API
- [ ] Swipe to delete → call deleteSubTask API

### ✅ Task 3.7: Task Assignment Dialog
**File:** `lib/features/tasks/presentation/widgets/assign_task_dialog.dart`
- [ ] Create AssignTaskDialog widget
- [ ] Show list of friends (fetch from Friends module)
- [ ] Add search bar
- [ ] On select friend:
  - Check assignment limit (show error if >= 10)
  - Call assignTask API
  - Show success toast

### ✅ Task 3.8: Recurring Task Prompts
**File:** `lib/features/tasks/presentation/widgets/recurring_task_dialog.dart`
- [ ] When deleting recurring task:
  - Show dialog: "Delete this task only" or "Delete all future tasks"
  - Pass option to deleteTask API
- [ ] When editing recurring task:
  - Show dialog: "Edit this task only" or "Edit all future tasks"
  - Pass option to updateTask API

---

## Phase 4: Friends Module (NEW)

### ✅ Task 4.1: Create Friends Feature Structure
```
lib/features/friends/
├── data/
│   ├── models/
│   │   └── friend_model.dart
│   └── repositories/
│       └── friend_repository.dart
├── domain/
│   └── entities/
│       └── friend.dart
└── presentation/
    ├── bloc/
    │   └── friends_bloc.dart
    ├── pages/
    │   ├── friends_page.dart
    │   └── friend_requests_page.dart
    └── widgets/
        ├── friend_card.dart
        └── friend_request_card.dart
```

### ✅ Task 4.2: Friend Model
**File:** `lib/features/friends/data/models/friend_model.dart`
- [ ] Create FriendModel:
  ```dart
  class FriendModel {
    final String id;
    final String userId;
    final String friendId;
    final String status; // pending, accepted, rejected
    final DateTime requestedAt;
    final DateTime? respondedAt;
    // Populated user data:
    final String? friendName;
    final String? friendPhone;
    final String? friendProfileImage;
  }
  ```
- [ ] Add fromJson/toJson

### ✅ Task 4.3: Friend Repository
**File:** `lib/features/friends/data/repositories/friend_repository.dart`
- [ ] getFriends():
  - GET /friends
  - Return List<FriendModel> (status: accepted)
- [ ] getRequests():
  - GET /friends/requests
  - Return List<FriendModel> (status: pending, received)
- [ ] getSentRequests():
  - GET /friends/sent-requests
  - Return List<FriendModel> (status: pending, sent)
- [ ] sendRequest(friendId):
  - POST /friends/request
  - Return FriendModel
- [ ] acceptRequest(requestId):
  - PUT /friends/request/:id/accept
  - Return FriendModel
- [ ] rejectRequest(requestId):
  - PUT /friends/request/:id/reject
  - Return FriendModel
- [ ] removeFriend(friendId):
  - DELETE /friends/:id
  - Return success
- [ ] searchUsers(query):
  - GET /users/search?q=...
  - Return List<UserModel> (for sending requests)

### ✅ Task 4.4: Friends Bloc
**File:** `lib/features/friends/presentation/bloc/friends_bloc.dart`
- [ ] Create events:
  - LoadFriends
  - LoadRequests
  - LoadSentRequests
  - SendRequest(friendId)
  - AcceptRequest(requestId)
  - RejectRequest(requestId)
  - RemoveFriend(friendId)
  - SearchUsers(query)
- [ ] Create states:
  - FriendsLoaded(friends)
  - RequestsLoaded(requests)
  - SentRequestsLoaded(requests)
  - UsersSearchResults(users)
  - FriendsLoading
  - FriendsError(message)
- [ ] Implement handlers using FriendRepository

### ✅ Task 4.5: Friends Page
**File:** `lib/features/friends/presentation/pages/friends_page.dart`
- [ ] Create UI:
  - AppBar with title: "الأصدقاء"
  - Tabs: "Friends" | "Requests" | "Sent"
  - Add friend button (search users dialog)
- [ ] Friends tab:
  - List of accepted friends
  - Each friend card shows: avatar, name, phone
  - Swipe to remove friend (with confirmation)
- [ ] Requests tab:
  - List of pending requests (received)
  - Each request card shows: avatar, name, phone
  - Accept/Reject buttons
- [ ] Sent tab:
  - List of pending requests (sent)
  - Each request card shows: avatar, name, phone
  - Cancel button (optional)

### ✅ Task 4.6: Add Friend Dialog
**File:** `lib/features/friends/presentation/widgets/add_friend_dialog.dart`
- [ ] Create AddFriendDialog widget
- [ ] Show search bar
- [ ] Dispatch SearchUsers event on text change (debounced)
- [ ] Display search results (list of users)
- [ ] On select user:
  - Dispatch SendRequest event
  - Show success toast
  - Close dialog

### ✅ Task 4.7: Update Home Page
**File:** `lib/features/home/presentation/pages/home_page.dart`
- [ ] Add "Friends" section card:
  - Icon: People
  - Title: "الأصدقاء"
  - Subtitle: "X friends, Y pending requests"
  - Navigate to FriendsPage on tap

---

## Phase 5: Other Modules Migration

### ✅ Task 5.1: Investments Migration
**File:** `lib/features/investment/data/repositories/investment_repository.dart`
- [ ] Replace Firestore calls with API calls:
  - getInvestments(): GET /investments
  - getInvestmentById(id): GET /investments/:id
  - createInvestment(data): POST /investments
  - updateInvestment(id, data): PUT /investments/:id
  - deleteInvestment(id): DELETE /investments/:id
  - getTransactions(assetId): GET /investments/:id/transactions
  - createTransaction(assetId, data): POST /investments/:id/transactions
- [ ] Update InvestmentsBloc to use new repository
- [ ] No UI changes needed

### ✅ Task 5.2: Contacts Migration
**File:** `lib/features/contacts/data/repositories/contact_repository.dart`
- [ ] Replace Firestore calls with API calls:
  - getContacts(): GET /contacts
  - getContactById(id): GET /contacts/:id
  - createContact(data): POST /contacts
  - updateContact(id, data): PUT /contacts/:id
  - deleteContact(id): DELETE /contacts/:id
- [ ] Update ContactsBloc to use new repository
- [ ] No UI changes needed

### ✅ Task 5.3: Settings Migration
**File:** `lib/features/settings/data/repositories/settings_repository.dart`
- [ ] Replace Firestore calls with API calls:
  - getSettings(): GET /settings
  - updateSettings(data): PUT /settings
- [ ] Update SettingsBloc to use new repository
- [ ] No UI changes needed

---

## Phase 6: FCM Integration

### ✅ Task 6.1: FCM Token Management
**File:** `lib/core/notifications/fcm_service.dart`
- [ ] Initialize Firebase Messaging
- [ ] Get FCM token
- [ ] On token refresh:
  - Call authRepository.updateFcmToken(token)
- [ ] Listen to foreground notifications:
  - Show local notification or in-app banner

### ✅ Task 6.2: Notification Handlers
- [ ] Handle notification taps:
  - Task assignment → Navigate to TaskDetailsPage
  - Friend request → Navigate to FriendsPage (Requests tab)
  - Task reminder → Navigate to TaskDetailsPage
  - Birthday reminder → Navigate to ContactDetailsPage
- [ ] Parse notification data and route accordingly

---

## Phase 7: App Configuration

### ✅ Task 7.1: Environment Config
**File:** `lib/core/config/app_config.dart`
- [ ] Define API URLs:
  ```dart
  class AppConfig {
    static const String apiUrlDev = 'http://localhost:5000/api';
    static const String apiUrlProd = 'https://your-domain.com/api';
    
    static String get apiUrl {
      return const bool.fromEnvironment('dart.vm.product')
          ? apiUrlProd
          : apiUrlDev;
    }
  }
  ```
- [ ] Use in ApiClient

### ✅ Task 7.2: Error Handling
**File:** `lib/core/errors/exceptions.dart`
- [ ] Create custom exceptions:
  - ServerException
  - NetworkException
  - UnauthorizedException
  - ValidationException
- [ ] Handle in repositories
- [ ] Convert to user-friendly messages in Blocs

---

## Phase 8: Data Migration

### ✅ Task 8.1: Export Firestore Data
- [ ] Create script to export all data from Firestore to JSON
- [ ] Collections: users, tasks, investments, transactions, contacts
- [ ] Save JSON files locally

### ✅ Task 8.2: Transform Data
- [ ] Create script to transform Firestore structure to MongoDB structure
- [ ] Map field names if different
- [ ] Generate new IDs (UUID → ObjectId)

### ✅ Task 8.3: Import to MongoDB
- [ ] Use mongoimport or custom Node.js script
- [ ] Import users first
- [ ] Import related data (tasks, investments, contacts)
- [ ] Verify data integrity

### ✅ Task 8.4: User Migration Flow
- [ ] Keep Firebase Auth temporarily
- [ ] Prompt users: "Upgrade to new version"
- [ ] On upgrade:
  - User logs in with Firebase credentials
  - Backend creates account with same credentials
  - User token saved
  - Redirect to home
- [ ] (Alternative: Force upgrade, disable old version)

---

## Phase 9: UI/UX Enhancements

### ✅ Task 9.1: Today + Overdue View
**File:** `lib/features/tasks/presentation/pages/tasks_page.dart`
- [ ] Fetch today + overdue tasks in single call
- [ ] Display in single list with sections:
  - "Overdue" section (red)
  - "Today" section
- [ ] Add inline stats card:
  - Total: X tasks
  - Completed: Y tasks
  - Remaining: Z tasks

### ✅ Task 9.2: Search Functionality
**File:** `lib/features/tasks/presentation/pages/search_tasks_page.dart`
- [ ] Create SearchDelegate for tasks
- [ ] Search by: title, category, date
- [ ] Debounced API call (500ms)
- [ ] Display results in list
- [ ] Navigate to task details on tap

### ✅ Task 9.3: Loading States
- [ ] Add shimmer loaders for lists (using shimmer package)
- [ ] Add loading indicators for buttons
- [ ] Add pull-to-refresh for lists

### ✅ Task 9.4: Empty States
- [ ] Design empty state widgets:
  - No tasks: "لا توجد مهام، اضف مهمة جديدة"
  - No friends: "ابدأ بإضافة أصدقاء"
  - No requests: "لا توجد طلبات صداقة"
- [ ] Add illustrations (optional)

---

## Phase 10: Testing

### ✅ Task 10.1: Unit Tests
- [ ] Test repositories (mock Dio)
- [ ] Test Blocs (mock repositories)
- [ ] Test models (fromJson, toJson)
- [ ] Test utilities

### ✅ Task 10.2: Widget Tests
- [ ] Test login page
- [ ] Test tasks page
- [ ] Test friends page
- [ ] Test dialogs

### ✅ Task 10.3: Integration Tests
- [ ] Test login flow
- [ ] Test task creation flow
- [ ] Test task assignment flow
- [ ] Test friend request flow

### ✅ Task 10.4: Manual Testing
- [ ] Test all features end-to-end
- [ ] Test on Android
- [ ] Test on iOS (if available)
- [ ] Test network error scenarios
- [ ] Test token expiry (logout after 24h)

---

## Phase 11: Performance Optimization

### ✅ Task 11.1: Caching
**File:** `lib/core/cache/cache_manager.dart`
- [ ] Use Hive for local caching
- [ ] Cache API responses (tasks, friends, etc.)
- [ ] Cache duration: 5 minutes
- [ ] Invalidate cache on user actions (create, update, delete)

### ✅ Task 11.2: Image Optimization
- [ ] Compress images before upload using flutter_image_compress
- [ ] Target size: 1MB max
- [ ] Resize to: 1024x1024

### ✅ Task 11.3: Pagination
- [ ] Implement pagination in tasks list
- [ ] Load 50 tasks per page
- [ ] "Load more" button or infinite scroll

---

## Phase 12: Deployment

### ✅ Task 12.1: Build Configuration
- [ ] Update app version in pubspec.yaml
- [ ] Update app name
- [ ] Update app icon
- [ ] Update splash screen

### ✅ Task 12.2: Android Build
- [ ] Configure signing keys
- [ ] Update build.gradle with release config
- [ ] Build APK: `flutter build apk --release`
- [ ] Test APK on device

### ✅ Task 12.3: iOS Build (Optional)
- [ ] Configure signing in Xcode
- [ ] Build IPA: `flutter build ios --release`
- [ ] Test on iOS device

### ✅ Task 12.4: Deployment
- [ ] Upload to Google Play Store (internal testing first)
- [ ] Upload to Apple App Store (if iOS)
- [ ] Monitor crash reports

---

## 🎯 Estimated Timeline

- **Phase 1 (API Setup):** 2 days
- **Phase 2 (Auth Migration):** 2 days
- **Phase 3 (Tasks Migration):** 4 days
- **Phase 4 (Friends Module):** 3 days
- **Phase 5 (Other Modules):** 2 days
- **Phase 6 (FCM):** 1 day
- **Phase 7 (Config & Errors):** 1 day
- **Phase 8 (Data Migration):** 2 days
- **Phase 9 (UI Enhancements):** 2 days
- **Phase 10 (Testing):** 3 days
- **Phase 11 (Optimization):** 2 days
- **Phase 12 (Deployment):** 2 days

**Total:** ~26 days

---

## 📝 Notes

- لا تكتب أي كود الآن، هذه قائمة Tasks فقط
- اتبع الترتيب لتجنب التبعيات
- اختبر كل Phase قبل الانتقال للتالي
- احفظ التقدم في Git بعد كل Phase
- استخدم hot reload للتطوير السريع
- استخدم Flutter DevTools للـ debugging
