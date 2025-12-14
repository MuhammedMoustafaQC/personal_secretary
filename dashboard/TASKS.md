# Dashboard - Development Tasks

## 📋 قائمة المهام الكاملة

---

## Phase 1: Project Setup

### ✅ Task 1.1: Initialize Project
- [ ] `npm create vite@latest . -- --template react-ts`
- [ ] Accept overwrite if needed
- [ ] `npm install`
- [ ] Test dev server: `npm run dev`

### ✅ Task 1.2: Install Dependencies
**Production:**
- [ ] `npm install react-router-dom`
- [ ] `npm install @tanstack/react-query`
- [ ] `npm install axios`
- [ ] `npm install @mui/material @emotion/react @emotion/styled`
- [ ] `npm install @mui/icons-material`
- [ ] `npm install recharts`
- [ ] `npm install react-hook-form zod @hookform/resolvers`
- [ ] `npm install date-fns`
- [ ] `npm install react-toastify`

**Development:**
- [ ] `npm install -D @types/node`
- [ ] `npm install -D eslint prettier`

### ✅ Task 1.3: Create Folder Structure
```
src/
├── api/
├── components/
│   ├── common/
│   ├── layout/
│   └── charts/
├── features/
│   ├── auth/
│   ├── analytics/
│   ├── users/
│   ├── tasks/
│   ├── reports/
│   └── investments/
├── hooks/
├── types/
├── contexts/
├── config/
├── routes/
└── styles/
```
- [ ] Create all folders
- [ ] Create .gitkeep files

### ✅ Task 1.4: Environment Setup
- [ ] Create `.env.example`:
  ```env
  VITE_API_URL=http://localhost:5000/api
  VITE_APP_NAME=Personal Secretary Dashboard
  ```
- [ ] Create `.env` file (don't commit)
- [ ] Add `.env` to .gitignore

### ✅ Task 1.5: TypeScript Configuration
- [ ] Update `tsconfig.json`:
  - Add path aliases: `@/*` → `./src/*`
  - Enable strict mode
- [ ] Update `vite.config.ts` with path resolve

---

## Phase 2: Configuration & Utils

### ✅ Task 2.1: API Client Setup
**File:** `src/api/apiClient.ts`
- [ ] Create axios instance
- [ ] Set baseURL from env: `import.meta.env.VITE_API_URL`
- [ ] Set timeout: 10000
- [ ] Add request interceptor:
  - Get token from localStorage
  - Add Authorization header: `Bearer ${token}`
- [ ] Add response interceptor:
  - Handle 401: logout and redirect to login
  - Handle network errors
- [ ] Export apiClient

### ✅ Task 2.2: App Config
**File:** `src/config/app.config.ts`
- [ ] Export API_URL
- [ ] Export APP_NAME
- [ ] Export VERSION

### ✅ Task 2.3: TypeScript Types
**Files:** `src/types/*.types.ts`
- [ ] `user.types.ts`: IUser interface
- [ ] `task.types.ts`: ITask, TaskCategory, TaskPriority enums
- [ ] `report.types.ts`: IReport interface
- [ ] `investment.types.ts`: IInvestment, InvestmentType enum
- [ ] `api.types.ts`: ApiResponse<T>, PaginatedResponse<T>, ErrorResponse

---

## Phase 3: Authentication

### ✅ Task 3.1: Auth Context
**File:** `src/contexts/AuthContext.tsx`
- [ ] Create AuthContext with:
  - State: { user: IUser | null, token: string | null, isAuthenticated: boolean }
  - Actions: login(email, password), logout()
- [ ] Load token from localStorage on mount
- [ ] If token exists, fetch user profile
- [ ] Create AuthProvider component
- [ ] Export useAuth hook

### ✅ Task 3.2: Auth API
**File:** `src/api/authApi.ts`
- [ ] login(email, password):
  - POST /auth/login
  - Return { user, token }
- [ ] logout():
  - Clear localStorage
  - (Optional: POST /auth/logout)
- [ ] Export functions

### ✅ Task 3.3: Login Page
**File:** `src/features/auth/LoginPage.tsx`
- [ ] Create login form:
  - Email input (with validation)
  - Password input (with validation)
  - Remember me checkbox (optional)
  - Submit button
- [ ] Use react-hook-form + zod validation
- [ ] On submit:
  - Call authApi.login()
  - Store token in localStorage
  - Call authContext.login()
  - Redirect to dashboard
- [ ] Handle errors (toast notification)
- [ ] Add loading state on button

### ✅ Task 3.4: Protected Route
**File:** `src/routes/ProtectedRoute.tsx`
- [ ] Check isAuthenticated from useAuth()
- [ ] If not authenticated, redirect to /login
- [ ] Else, render children
- [ ] Export ProtectedRoute component

---

## Phase 4: Routing

### ✅ Task 4.1: Route Definitions
**File:** `src/routes/AppRoutes.tsx`
- [ ] Import BrowserRouter, Routes, Route
- [ ] Define routes:
  - `/login` → LoginPage (public)
  - `/` → DashboardLayout (protected)
    - `` (index) → DashboardPage
    - `/users` → UsersPage
    - `/tasks` → TasksPage
    - `/reports` → ReportsPage
    - `/investments` → InvestmentsPage
- [ ] Wrap protected routes with ProtectedRoute

### ✅ Task 4.2: Update App.tsx
- [ ] Wrap app with:
  - AuthProvider
  - QueryClientProvider (React Query)
  - ToastContainer (react-toastify)
- [ ] Render AppRoutes

---

## Phase 5: Layout Components

### ✅ Task 5.1: Dashboard Layout
**File:** `src/components/layout/DashboardLayout.tsx`
- [ ] Create layout structure:
  - Sidebar (left)
  - Header (top)
  - Main content (center)
  - Footer (bottom)
- [ ] Make responsive (collapsible sidebar on mobile)
- [ ] Use <Outlet /> from react-router for nested routes

### ✅ Task 5.2: Sidebar
**File:** `src/components/layout/Sidebar.tsx`
- [ ] Create navigation menu with links:
  - Dashboard (/)
  - Users (/users)
  - Tasks (/tasks)
  - Reports (/reports)
  - Investments (/investments)
- [ ] Add icons from @mui/icons-material
- [ ] Highlight active link (useLocation)
- [ ] Collapsible on mobile (state: isOpen)

### ✅ Task 5.3: Header
**File:** `src/components/layout/Header.tsx`
- [ ] Display user name (from useAuth)
- [ ] Logout button
- [ ] (Optional) Notifications icon
- [ ] Responsive: hamburger menu on mobile

### ✅ Task 5.4: Footer
**File:** `src/components/layout/Footer.tsx`
- [ ] Display copyright text
- [ ] Display app version

---

## Phase 6: Common Components

### ✅ Task 6.1: Button Component
**File:** `src/components/common/Button.tsx`
- [ ] Props: children, variant (primary, secondary, danger), size, onClick, disabled, loading
- [ ] Show spinner when loading
- [ ] Style with CSS or MUI Button

### ✅ Task 6.2: Input Component
**File:** `src/components/common/Input.tsx`
- [ ] Props: label, type, placeholder, value, onChange, error
- [ ] Display error message below input
- [ ] Style with CSS or MUI TextField

### ✅ Task 6.3: Select Component
**File:** `src/components/common/Select.tsx`
- [ ] Props: label, options, value, onChange, error
- [ ] Use MUI Select or custom dropdown

### ✅ Task 6.4: Modal Component
**File:** `src/components/common/Modal.tsx`
- [ ] Props: isOpen, onClose, title, children, footer
- [ ] Backdrop overlay
- [ ] Close on backdrop click or X button
- [ ] Use MUI Modal or custom

### ✅ Task 6.5: ConfirmDialog Component
**File:** `src/components/common/ConfirmDialog.tsx`
- [ ] Props: isOpen, title, message, onConfirm, onCancel
- [ ] Show message with Yes/No buttons
- [ ] Used for dangerous actions (delete, suspend)

### ✅ Task 6.6: DataTable Component
**File:** `src/components/common/DataTable.tsx`
- [ ] Props: columns, data, loading, pagination, onPageChange
- [ ] Generic table with:
  - Column headers
  - Sortable columns (optional)
  - Loading skeleton
  - Pagination controls
- [ ] Use MUI Table or custom

### ✅ Task 6.7: LoadingSpinner Component
**File:** `src/components/common/LoadingSpinner.tsx`
- [ ] Fullscreen or inline spinner
- [ ] Use MUI CircularProgress

### ✅ Task 6.8: ErrorBoundary Component
**File:** `src/components/common/ErrorBoundary.tsx`
- [ ] Catch React errors
- [ ] Display fallback UI
- [ ] Log error to console

### ✅ Task 6.9: StatsCard Component
**File:** `src/components/common/StatsCard.tsx`
- [ ] Props: title, value, icon, trend (up/down)
- [ ] Display in dashboard
- [ ] Style with card design

### ✅ Task 6.10: SearchBar Component
**File:** `src/components/common/SearchBar.tsx`
- [ ] Props: value, onChange, placeholder
- [ ] Debounced input (500ms) using useDebounce hook
- [ ] Search icon

---

## Phase 7: Hooks

### ✅ Task 7.1: useAuth Hook
**File:** `src/hooks/useAuth.ts`
- [ ] Access AuthContext
- [ ] Return { user, token, isAuthenticated, login, logout }
- [ ] Already created with AuthContext

### ✅ Task 7.2: useDebounce Hook
**File:** `src/hooks/useDebounce.ts`
- [ ] Accept value and delay (default 500ms)
- [ ] Return debounced value
- [ ] Use for search inputs

### ✅ Task 7.3: usePagination Hook
**File:** `src/hooks/usePagination.ts`
- [ ] State: { page, pageSize }
- [ ] Actions: setPage, setPageSize, nextPage, prevPage
- [ ] Return all state and actions

---

## Phase 8: API Modules

### ✅ Task 8.1: Users API
**File:** `src/api/usersApi.ts`
- [ ] getUsers(page, limit, filters): GET /users
- [ ] getUserById(id): GET /users/:id
- [ ] suspendUser(id, days): PUT /users/:id/suspend
- [ ] unsuspendUser(id): PUT /users/:id/unsuspend
- [ ] Export all functions

### ✅ Task 8.2: Tasks API
**File:** `src/api/tasksApi.ts`
- [ ] getTasks(filters): GET /tasks
- [ ] getTaskById(id): GET /tasks/:id
- [ ] getTasksByUser(userId): GET /tasks?userId=...
- [ ] Export functions

### ✅ Task 8.3: Reports API
**File:** `src/api/reportsApi.ts`
- [ ] getReports(filters): GET /reports
- [ ] getReportsByUser(userId): GET /reports?reportedUserId=...
- [ ] Export functions

### ✅ Task 8.4: Investments API
**File:** `src/api/investmentsApi.ts`
- [ ] getInvestments(filters): GET /investments
- [ ] getInvestmentStats(): GET /investments/stats (or calculate client-side)
- [ ] Export functions

### ✅ Task 8.5: Analytics API
**File:** `src/api/analyticsApi.ts`
- [ ] getDashboardStats(): GET /analytics/dashboard
  - Return: { totalUsers, activeTasks, completedToday, suspendedUsers }
- [ ] getUserGrowth(): GET /analytics/users/growth
  - Return: array of { date, count }
- [ ] getTasksStats(): GET /analytics/tasks
  - Return: { byCategory: [], completionRate: [] }
- [ ] Export functions

---

## Phase 9: Dashboard/Analytics

### ✅ Task 9.1: Dashboard Page
**File:** `src/features/analytics/DashboardPage.tsx`
- [ ] Fetch dashboard stats using React Query
- [ ] Display 4 StatsCards:
  - Total Users
  - Active Tasks
  - Completed Today
  - Suspended Users
- [ ] Display 3 Charts:
  - User Growth (LineChart)
  - Tasks by Category (PieChart)
  - Completion Rate (BarChart)
- [ ] Add loading/error states

### ✅ Task 9.2: Chart Components
**Files:**
- `src/components/charts/LineChart.tsx`
- `src/components/charts/PieChart.tsx`
- `src/components/charts/BarChart.tsx`

- [ ] Create LineChart using Recharts
- [ ] Create PieChart using Recharts
- [ ] Create BarChart using Recharts
- [ ] Props: data, xKey, yKey, colors

### ✅ Task 9.3: Dashboard Stats Hook
**File:** `src/features/analytics/hooks/useDashboardStats.ts`
- [ ] Use React Query to fetch dashboard stats
- [ ] queryKey: ['dashboardStats']
- [ ] queryFn: analyticsApi.getDashboardStats()
- [ ] Return: { stats, loading, error }

---

## Phase 10: Users Management

### ✅ Task 10.1: Users Page
**File:** `src/features/users/UsersPage.tsx`
- [ ] Create DataTable with columns:
  - Name (with avatar)
  - Email
  - Phone
  - Status (Active/Suspended)
  - Created Date
  - Actions (View, Suspend/Unsuspend)
- [ ] Add SearchBar (debounced)
- [ ] Add filters:
  - Status dropdown (All, Active, Suspended)
- [ ] Add pagination (50 users per page)
- [ ] Fetch users using useUsers hook

### ✅ Task 10.2: useUsers Hook
**File:** `src/features/users/hooks/useUsers.ts`
- [ ] Use React Query
- [ ] queryKey: ['users', page, filters]
- [ ] queryFn: usersApi.getUsers(page, 50, filters)
- [ ] Return: { users, loading, error, refetch }

### ✅ Task 10.3: User Details Modal
**File:** `src/features/users/UserDetailsModal.tsx`
- [ ] Props: userId, isOpen, onClose
- [ ] Fetch user details using React Query
- [ ] Display:
  - Profile info (name, email, phone, avatar)
  - Task stats (total, completed, pending)
  - Friend count
  - Suspension history (if any)
  - Reports received
- [ ] Actions:
  - Suspend button (input: days)
  - Unsuspend button
- [ ] Show ConfirmDialog before suspend/unsuspend

### ✅ Task 10.4: Suspend/Unsuspend Actions
- [ ] Create suspendUser mutation using React Query
- [ ] Create unsuspendUser mutation
- [ ] On success:
  - Show toast notification
  - Refetch users list
  - Close modal

---

## Phase 11: Tasks Overview

### ✅ Task 11.1: Tasks Page
**File:** `src/features/tasks/TasksPage.tsx`
- [ ] Create DataTable with columns:
  - ID
  - Title
  - User (link to user details)
  - Category (chip/badge)
  - Priority (colored badge)
  - Status (Pending/Completed)
  - Due Date
  - Actions (View Details)
- [ ] Add filters:
  - Status (All, Pending, Completed)
  - Category (All, Personal, Work, Shopping, Other)
  - Priority (All, Low, Medium, High)
  - Date range picker
- [ ] Add SearchBar (search by title)
- [ ] Add pagination (100 tasks per page)
- [ ] Fetch tasks using useTasks hook

### ✅ Task 11.2: useTasks Hook
**File:** `src/features/tasks/hooks/useTasks.ts`
- [ ] Use React Query
- [ ] queryKey: ['tasks', page, filters]
- [ ] queryFn: tasksApi.getTasks(filters)
- [ ] Return: { tasks, loading, error }

### ✅ Task 11.3: Task Details Modal
**File:** `src/features/tasks/TaskDetailsModal.tsx`
- [ ] Props: taskId, isOpen, onClose
- [ ] Fetch task details
- [ ] Display:
  - Basic info (title, description, category, priority, due date)
  - Sub-tasks list (if any)
  - Assignment info (assigned by, assigned to)
  - Completion details (completion date, image, contact, notes)
- [ ] No edit/delete actions (read-only)

---

## Phase 12: Reports Management

### ✅ Task 12.1: Reports Page
**File:** `src/features/reports/ReportsPage.tsx`
- [ ] Create DataTable with columns:
  - ID
  - Reported User (link to user)
  - Reported By (link to user)
  - Reason
  - Date
  - Actions (View Details, Suspend User)
- [ ] Add filters:
  - Date range picker
  - Reported User (dropdown or search)
- [ ] Add pagination (50 reports per page)
- [ ] Fetch reports using useReports hook

### ✅ Task 12.2: useReports Hook
**File:** `src/features/reports/hooks/useReports.ts`
- [ ] Use React Query
- [ ] queryKey: ['reports', page, filters]
- [ ] queryFn: reportsApi.getReports(filters)
- [ ] Return: { reports, loading, error }

### ✅ Task 12.3: Report Details Modal
**File:** `src/features/reports/ReportDetailsModal.tsx`
- [ ] Props: reportId, isOpen, onClose
- [ ] Fetch report details
- [ ] Display:
  - Report info
  - Reported user details
  - All reports for this user (count)
- [ ] Actions:
  - Manual suspend button (input: days)
  - Show ConfirmDialog

### ✅ Task 12.4: Auto-Suspension Log
**File:** `src/features/reports/AutoSuspensionLog.tsx`
- [ ] Optional: Separate page or section in ReportsPage
- [ ] Display users suspended by system (5 reports rule)
- [ ] Columns: User, Suspension Date, End Date, Reports Count
- [ ] Fetch from backend or filter reports client-side

---

## Phase 13: Investments Overview

### ✅ Task 13.1: Investments Page
**File:** `src/features/investments/InvestmentsPage.tsx`
- [ ] Display 3 StatsCards:
  - Total Assets
  - Total Value (sum of targetValue)
  - Assets by Type (text or mini chart)
- [ ] Display PieChart: Assets by Type
- [ ] Create DataTable with columns:
  - User (name)
  - Name
  - Type (chip/badge)
  - Target Value
  - Created Date
  - Actions (View Details - optional)
- [ ] Add filters:
  - Type (All, Stock, Gold, Certificate)
  - User (dropdown or search)
- [ ] Add SearchBar (search by name)
- [ ] Add pagination (50 assets per page)
- [ ] Fetch investments using useInvestments hook

### ✅ Task 13.2: useInvestments Hook
**File:** `src/features/investments/hooks/useInvestments.ts`
- [ ] Use React Query
- [ ] queryKey: ['investments', page, filters]
- [ ] queryFn: investmentsApi.getInvestments(filters)
- [ ] Return: { investments, loading, error }

---

## Phase 14: Global Features

### ✅ Task 14.1: Toast Notifications
- [ ] Import ToastContainer in App.tsx
- [ ] Use `react-toastify`:
  - toast.success('User suspended successfully')
  - toast.error('Failed to load users')
  - toast.warning('This action cannot be undone')
  - toast.info('Data updated')
- [ ] Configure position, autoClose, etc.

### ✅ Task 14.2: Loading States
- [ ] Use LoadingSpinner in pages while fetching data
- [ ] Use loading prop in DataTable
- [ ] Use skeleton loaders (optional, MUI Skeleton)

### ✅ Task 14.3: Error Handling
- [ ] Display error messages in UI
- [ ] Use ErrorBoundary for React errors
- [ ] Handle network errors in axios interceptor
- [ ] Show retry button on error

---

## Phase 15: Styling & UI Polish

### ✅ Task 15.1: Global Styles
**File:** `src/styles/global.css`
- [ ] CSS reset
- [ ] Font imports (Inter or Roboto)
- [ ] Global styles (body, html)
- [ ] Import in main.tsx

### ✅ Task 15.2: Variables
**File:** `src/styles/variables.css`
- [ ] Define CSS variables:
  - Colors (primary, secondary, danger, etc.)
  - Spacing (--spacing-sm, --spacing-md, etc.)
  - Border radius
  - Shadows
- [ ] Use variables in components

### ✅ Task 15.3: Component Styling
- [ ] Style all components consistently
- [ ] Use MUI theme customization (optional)
- [ ] Ensure responsive design
- [ ] Test on mobile, tablet, desktop

### ✅ Task 15.4: Icons & Images
- [ ] Use @mui/icons-material for icons
- [ ] Add app logo (optional)
- [ ] Add favicon

---

## Phase 16: Testing

### ✅ Task 16.1: Manual Testing
- [ ] Test login/logout flow
- [ ] Test navigation between pages
- [ ] Test users management:
  - Search users
  - Filter users
  - View user details
  - Suspend/Unsuspend user
- [ ] Test tasks overview:
  - Filter tasks
  - Search tasks
  - View task details
- [ ] Test reports management:
  - Filter reports
  - View report details
  - Manual suspend
- [ ] Test investments overview:
  - Filter investments
  - View stats
- [ ] Test dashboard/analytics:
  - View stats cards
  - View charts

### ✅ Task 16.2: Edge Cases
- [ ] Test with no data (empty states)
- [ ] Test with large datasets (pagination)
- [ ] Test network errors (disconnect internet)
- [ ] Test unauthorized access (logout and try to access protected routes)

### ✅ Task 16.3: Responsive Testing
- [ ] Test on desktop (1920x1080)
- [ ] Test on tablet (768x1024)
- [ ] Test on mobile (375x667)

---

## Phase 17: Deployment

### ✅ Task 17.1: Build for Production
- [ ] Run `npm run build`
- [ ] Check `dist/` folder
- [ ] Test production build: `npm run preview`

### ✅ Task 17.2: Environment Variables
- [ ] Create .env.production with production API URL
- [ ] Update VITE_API_URL to production backend

### ✅ Task 17.3: Deploy to Hosting
**Option 1: Netlify**
- [ ] Connect GitHub repo
- [ ] Configure build command: `npm run build`
- [ ] Configure publish directory: `dist`
- [ ] Set environment variables in Netlify UI
- [ ] Deploy

**Option 2: Vercel**
- [ ] Import GitHub repo
- [ ] Configure build settings
- [ ] Set environment variables
- [ ] Deploy

**Option 3: Static Server**
- [ ] Upload `dist/` folder to server
- [ ] Configure nginx to serve SPA:
  ```nginx
  location / {
    try_files $uri $uri/ /index.html;
  }
  ```
- [ ] Test deployment

### ✅ Task 17.4: Post-Deployment
- [ ] Test all features on production
- [ ] Check browser console for errors
- [ ] Test API connectivity
- [ ] Monitor performance

---

## 🎯 Estimated Timeline

- **Phase 1-2 (Setup & Config):** 1 day
- **Phase 3-4 (Auth & Routing):** 1 day
- **Phase 5-7 (Layout, Components, Hooks):** 2 days
- **Phase 8 (API Modules):** 1 day
- **Phase 9 (Dashboard/Analytics):** 1 day
- **Phase 10 (Users):** 2 days
- **Phase 11 (Tasks):** 1 day
- **Phase 12 (Reports):** 1 day
- **Phase 13 (Investments):** 1 day
- **Phase 14 (Global Features):** 1 day
- **Phase 15 (Styling):** 1 day
- **Phase 16 (Testing):** 1 day
- **Phase 17 (Deployment):** 1 day

**Total:** ~15 days

---

## 📝 Notes

- لا تكتب أي كود الآن، هذه قائمة Tasks فقط
- اتبع الترتيب لتجنب التبعيات
- اختبر كل Phase قبل الانتقال للتالي
- استخدم Git commits بعد كل Phase
- استخدم React Developer Tools لـ debugging
