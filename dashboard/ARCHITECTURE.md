# Admin Dashboard - Architecture Document

## نظرة عامة
Dashboard إداري مبني على **React + TypeScript + Vite** لإدارة المستخدمين والمهام والتقارير

---

## 🏗️ البنية المعمارية

### Pattern: Feature-Based Architecture + Context API
```
src/
├── api/              # API calls & axios config
├── components/       # Reusable components
│   ├── common/       # Generic UI components
│   ├── layout/       # Layout components
│   └── charts/       # Chart components
├── features/         # Feature modules
│   ├── auth/         # Login, authentication
│   ├── users/        # Users management
│   ├── tasks/        # Tasks overview
│   ├── reports/      # Reports & suspensions
│   ├── investments/  # Investments data
│   └── analytics/    # Dashboard home
├── hooks/            # Custom React hooks
├── types/            # TypeScript types
├── utils/            # Helper functions
├── contexts/         # React contexts
├── config/           # App configuration
├── routes/           # Route definitions
├── styles/           # Global styles
├── App.tsx
└── main.tsx
```

---

## 📁 File Structure Details

### /src/api/
**الهدف:** HTTP client والاتصال بالـ Backend API

**الملفات المطلوبة:**
1. `apiClient.ts`
   - Create axios instance
   - baseURL: من .env → VITE_API_URL
   - timeout: 10000
   - Request interceptor: Add auth token
   - Response interceptor: Handle errors globally

2. `authApi.ts`
   - login(email, password): POST /api/auth/login
   - logout(): Clear local storage

3. `usersApi.ts`
   - getUsers(page, limit, filters): GET /api/users
   - getUserById(id): GET /api/users/:id
   - suspendUser(id, days): PUT /api/users/:id/suspend
   - unsuspendUser(id): PUT /api/users/:id/unsuspend

4. `tasksApi.ts`
   - getTasks(filters): GET /api/tasks
   - getTaskById(id): GET /api/tasks/:id
   - getTasksByUser(userId): GET /api/tasks?userId=...

5. `reportsApi.ts`
   - getReports(filters): GET /api/reports
   - getReportsByUser(userId): GET /api/reports?reportedUserId=...

6. `investmentsApi.ts`
   - getInvestments(filters): GET /api/investments
   - getInvestmentStats(): GET /api/investments/stats

7. `analyticsApi.ts`
   - getDashboardStats(): GET /api/analytics/dashboard
   - getUserGrowth(): GET /api/analytics/users/growth
   - getTasksStats(): GET /api/analytics/tasks

**المهام:**
- [ ] إنشاء axios instance مع interceptors
- [ ] إنشاء جميع API functions
- [ ] Handle token expiry (401 → logout)
- [ ] Handle network errors
- [ ] Add types for all API responses

---

### /src/components/

#### /components/common/
**الهدف:** Generic reusable components

**Components المطلوبة:**
1. `Button.tsx`
   - Props: variant (primary, secondary, danger), size, onClick, disabled, loading
   - مع loading spinner

2. `Input.tsx`
   - Props: label, type, placeholder, value, onChange, error
   - Error message display

3. `Select.tsx`
   - Props: label, options, value, onChange, error
   - Searchable dropdown

4. `Modal.tsx`
   - Props: isOpen, onClose, title, children, footer
   - Backdrop click to close

5. `ConfirmDialog.tsx`
   - Props: isOpen, title, message, onConfirm, onCancel
   - Dangerous actions confirmation

6. `DataTable.tsx`
   - Props: columns, data, loading, pagination, onPageChange
   - Generic table with sort/filter

7. `LoadingSpinner.tsx`
   - Fullscreen or inline loader

8. `ErrorBoundary.tsx`
   - Catch React errors
   - Show fallback UI

9. `StatsCard.tsx`
   - Props: title, value, icon, trend (up/down)
   - Dashboard stat cards

10. `SearchBar.tsx`
    - Props: value, onChange, placeholder
    - Debounced input (500ms)

#### /components/layout/
**Components المطلوبة:**
1. `DashboardLayout.tsx`
   - Sidebar + Header + Main content area
   - Responsive (collapsible sidebar)

2. `Sidebar.tsx`
   - Navigation menu
   - Active link highlight
   - Icons for each section

3. `Header.tsx`
   - User info (name, avatar)
   - Logout button
   - Notifications icon (future)

4. `Footer.tsx`
   - Copyright text
   - Version number

#### /components/charts/
**Components المطلوبة:**
1. `LineChart.tsx`
   - User growth chart
   - Props: data, xKey, yKey

2. `PieChart.tsx`
   - Tasks by category
   - Props: data, nameKey, valueKey

3. `BarChart.tsx`
   - Tasks completion rate
   - Props: data, xKey, yKey

**المهام:**
- [ ] إنشاء جميع Common components
- [ ] إنشاء Layout components
- [ ] إنشاء Chart components (using Recharts)
- [ ] Add TypeScript types for all props
- [ ] Style with MUI or custom CSS

---

### /src/features/

#### /features/auth/
**Files:**
1. `LoginPage.tsx`
   - Email/password form
   - Remember me checkbox
   - Submit → Call authApi.login()
   - Store token in localStorage
   - Redirect to dashboard

2. `AuthContext.tsx`
   - Context: { user, token, login, logout, isAuthenticated }
   - Persist token in localStorage
   - Load user on mount

**المهام:**
- [ ] Create LoginPage UI
- [ ] Create AuthContext
- [ ] Implement login logic
- [ ] Handle errors (wrong password, etc.)

#### /features/analytics/
**Files:**
1. `DashboardPage.tsx`
   - 4 StatsCards: Total Users, Active Tasks, Completed Today, Suspended Users
   - 3 Charts: User Growth, Tasks by Category, Completion Rate
   - Recent Activities table

2. `hooks/useDashboardStats.ts`
   - Fetch dashboard data using React Query
   - Return: stats, charts data, loading, error

**المهام:**
- [ ] Create DashboardPage layout
- [ ] Fetch data from analyticsApi
- [ ] Display stats cards
- [ ] Display charts
- [ ] Add loading/error states

#### /features/users/
**Files:**
1. `UsersPage.tsx`
   - DataTable with columns: Name, Email, Phone, Status, Created Date, Actions
   - Search bar
   - Filters: Status (All, Active, Suspended)
   - Pagination (50 users per page)
   - Actions: View, Suspend, Unsuspend

2. `UserDetailsModal.tsx`
   - Modal showing:
     - Profile info
     - Task stats (total, completed, pending)
     - Friend count
     - Suspension history
     - Reports received
   - Actions: Suspend/Unsuspend button

3. `hooks/useUsers.ts`
   - Fetch users with filters/pagination (React Query)
   - Return: users, loading, error, refetch

**المهام:**
- [ ] Create UsersPage with table
- [ ] Implement search/filter
- [ ] Create UserDetailsModal
- [ ] Implement suspend/unsuspend actions
- [ ] Add confirmation dialog for actions

#### /features/tasks/
**Files:**
1. `TasksPage.tsx`
   - DataTable: Title, User, Category, Priority, Status, Due Date, Actions
   - Filters: Status, Category, Priority, Date range
   - Search by title
   - Pagination (100 tasks per page)

2. `TaskDetailsModal.tsx`
   - Modal showing:
     - Task basic info
     - Sub-tasks list
     - Assignment info (if assigned)
     - Completion details (if completed)

3. `hooks/useTasks.ts`
   - Fetch tasks with filters (React Query)

**المهام:**
- [ ] Create TasksPage with table
- [ ] Implement filters
- [ ] Create TaskDetailsModal
- [ ] Display sub-tasks
- [ ] Display completion attachments

#### /features/reports/
**Files:**
1. `ReportsPage.tsx`
   - DataTable: Reported User, Reported By, Reason, Date, Actions
   - Filters: Date range, Reported User
   - Pagination
   - Actions: View Details, Suspend User

2. `ReportDetailsModal.tsx`
   - Show report details
   - Show all reports for this user
   - Manual suspend button (with days input)

3. `AutoSuspensionLog.tsx`
   - Table of users suspended by system (5 reports rule)
   - Columns: User, Suspension Date, End Date, Reports Count

4. `hooks/useReports.ts`
   - Fetch reports (React Query)

**المهام:**
- [ ] Create ReportsPage with table
- [ ] Create ReportDetailsModal
- [ ] Implement manual suspension
- [ ] Create AutoSuspensionLog
- [ ] Show all reports for a user

#### /features/investments/
**Files:**
1. `InvestmentsPage.tsx`
   - Stats cards: Total Assets, Total Value, Assets by Type
   - Pie chart: Assets by type
   - DataTable: User, Name, Type, Target Value, Created Date
   - Filters: Type, User
   - Search by name

2. `hooks/useInvestments.ts`
   - Fetch investments data

**المهام:**
- [ ] Create InvestmentsPage
- [ ] Display stats
- [ ] Display assets table
- [ ] Implement filters

---

### /src/hooks/
**الهدف:** Custom React hooks

**Hooks المطلوبة:**
1. `useAuth.ts`
   - Access AuthContext
   - Return: { user, token, login, logout, isAuthenticated }

2. `useDebounce.ts`
   - Debounce any value (for search inputs)
   - Delay: 500ms

3. `useLocalStorage.ts`
   - Store/retrieve data from localStorage
   - Sync across tabs

4. `usePagination.ts`
   - Handle pagination state
   - Return: { page, pageSize, setPage, setPageSize }

**المهام:**
- [ ] Create all custom hooks
- [ ] Add TypeScript types
- [ ] Test hooks in components

---

### /src/types/
**الهدف:** TypeScript types & interfaces

**Files المطلوبة:**
1. `user.types.ts`
   - IUser: { _id, name, email, phone, profileImage, isActive, isSuspended, createdAt, ... }

2. `task.types.ts`
   - ITask: { _id, userId, title, category, priority, status, dueDate, ... }

3. `report.types.ts`
   - IReport: { _id, reportedUserId, reportedBy, reason, createdAt }

4. `investment.types.ts`
   - IInvestment: { _id, userId, name, type, targetValue, ... }

5. `api.types.ts`
   - ApiResponse<T>: { success, data: T, message }
   - PaginatedResponse<T>: { data: T[], total, page, pageSize }
   - ErrorResponse: { success: false, message, errors }

**المهام:**
- [ ] Define all types
- [ ] Use types in API calls
- [ ] Use types in components

---

### /src/contexts/
**الهدف:** React Contexts

**Contexts المطلوبة:**
1. `AuthContext.tsx`
   - State: { user, token, isAuthenticated }
   - Actions: login(email, password), logout()
   - Load token from localStorage on mount

2. `ThemeContext.tsx` (Optional)
   - State: { theme: 'light' | 'dark' }
   - Actions: toggleTheme()

**المهام:**
- [ ] Create AuthContext with provider
- [ ] Persist token in localStorage
- [ ] Create ThemeContext (optional)

---

### /src/config/
**الهدف:** App configuration

**Files:**
1. `api.config.ts`
   - export const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:5000/api'

2. `app.config.ts`
   - export const APP_NAME = 'Personal Secretary Dashboard'
   - export const VERSION = '1.0.0'

**المهام:**
- [ ] Create config files
- [ ] Use in app

---

### /src/routes/
**الهدف:** Route definitions

**Files:**
1. `AppRoutes.tsx`
   - Define all routes using React Router v6
   - Routes:
     - / → DashboardPage (protected)
     - /users → UsersPage (protected)
     - /tasks → TasksPage (protected)
     - /reports → ReportsPage (protected)
     - /investments → InvestmentsPage (protected)
     - /login → LoginPage (public)

2. `ProtectedRoute.tsx`
   - HOC to protect routes
   - Check isAuthenticated
   - Redirect to /login if not authenticated

**المهام:**
- [ ] Setup React Router
- [ ] Create all routes
- [ ] Create ProtectedRoute wrapper
- [ ] Test navigation

---

### /src/styles/
**الهدف:** Global styles

**Files:**
1. `global.css`
   - Reset CSS
   - Font imports
   - Global styles

2. `variables.css`
   - CSS variables for colors, spacing, etc.

**المهام:**
- [ ] Create global styles
- [ ] Import in main.tsx

---

## 🎨 UI/UX Design

### Color Palette
- Primary: #3B82F6 (Blue)
- Secondary: #10B981 (Green)
- Danger: #EF4444 (Red)
- Warning: #F59E0B (Yellow)
- Background: #F9FAFB
- Text: #111827

### Typography
- Font: Inter or Roboto
- Headings: Bold
- Body: Regular

### Components Style
- Border radius: 8px
- Shadows: subtle
- Buttons: 40px height
- Inputs: 40px height

---

## 🔐 Authentication Flow

### Login
1. User enters email/password
2. Call authApi.login()
3. Store token in localStorage
4. Set AuthContext: { user, token }
5. Redirect to dashboard

### Logout
1. Call authContext.logout()
2. Clear localStorage
3. Redirect to /login

### Protected Pages
- All pages except /login
- ProtectedRoute checks isAuthenticated
- Redirect to /login if not authenticated

---

## 📊 Data Fetching Strategy

### React Query
- Use `@tanstack/react-query`
- Benefits:
  - Automatic caching
  - Background refetching
  - Loading/error states
  - Retry on failure

### Example:
```typescript
const { data, isLoading, error, refetch } = useQuery({
  queryKey: ['users', page, filters],
  queryFn: () => usersApi.getUsers(page, 50, filters),
  staleTime: 5 * 60 * 1000, // 5 minutes
});
```

---

## 🧪 Testing (Future)

### Unit Tests
- Components rendering
- Hooks logic
- Utility functions

### Integration Tests
- API calls
- Form submissions
- Navigation

### E2E Tests
- Login flow
- User management
- Report handling

---

## 📦 Dependencies

### Production
```json
{
  "react": "^18.2.0",
  "react-dom": "^18.2.0",
  "react-router-dom": "^6.20.0",
  "@tanstack/react-query": "^5.14.0",
  "axios": "^1.6.0",
  "@mui/material": "^5.15.0",
  "@mui/icons-material": "^5.15.0",
  "recharts": "^2.10.0",
  "react-hook-form": "^7.48.0",
  "zod": "^3.22.0",
  "date-fns": "^3.0.0",
  "react-toastify": "^9.1.0"
}
```

### Development
```json
{
  "typescript": "^5.3.0",
  "vite": "^5.0.0",
  "@types/react": "^18.2.0",
  "@types/react-dom": "^18.2.0",
  "@vitejs/plugin-react": "^4.2.0",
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
    "dev": "vite",
    "build": "tsc && vite build",
    "preview": "vite preview",
    "lint": "eslint . --ext ts,tsx",
    "format": "prettier --write \"src/**/*.{ts,tsx}\""
  }
}
```

---

## 📝 Environment Variables

### .env.example
```env
VITE_API_URL=http://localhost:5000/api
VITE_APP_NAME=Personal Secretary Dashboard
VITE_APP_VERSION=1.0.0
```

---

## 🎯 Development Phases

### Phase 1: Setup (Day 1)
- [ ] Initialize Vite project
- [ ] Install dependencies
- [ ] Setup folder structure
- [ ] Configure TypeScript
- [ ] Setup React Router

### Phase 2: API Layer (Day 2)
- [ ] Create axios client
- [ ] Create all API modules
- [ ] Add interceptors
- [ ] Test API calls

### Phase 3: Auth (Day 3)
- [ ] Create LoginPage
- [ ] Create AuthContext
- [ ] Implement login/logout
- [ ] Create ProtectedRoute

### Phase 4: Common Components (Day 4)
- [ ] Create all common components
- [ ] Create layout components
- [ ] Style components

### Phase 5: Dashboard/Analytics (Day 5)
- [ ] Create DashboardPage
- [ ] Fetch dashboard stats
- [ ] Display charts
- [ ] Recent activities

### Phase 6: Users Management (Day 6-7)
- [ ] Create UsersPage with table
- [ ] Implement search/filter
- [ ] Create UserDetailsModal
- [ ] Suspend/Unsuspend actions

### Phase 7: Tasks Overview (Day 8)
- [ ] Create TasksPage
- [ ] Implement filters
- [ ] Create TaskDetailsModal

### Phase 8: Reports Management (Day 9)
- [ ] Create ReportsPage
- [ ] Create ReportDetailsModal
- [ ] Manual suspension
- [ ] Auto-suspension log

### Phase 9: Investments (Day 10)
- [ ] Create InvestmentsPage
- [ ] Display stats
- [ ] Assets table

### Phase 10: Testing & Polish (Day 11)
- [ ] Test all features
- [ ] Fix bugs
- [ ] Improve UI/UX
- [ ] Add loading states

### Phase 11: Deployment (Day 12)
- [ ] Build for production
- [ ] Test production build
- [ ] Deploy to hosting
- [ ] Configure environment

---

## 🌐 Deployment

### Build
```bash
npm run build
```
- Output: `dist/` folder
- Contains: index.html, assets (JS, CSS)

### Deployment Options
1. **Netlify/Vercel:**
   - Connect GitHub repo
   - Auto-deploy on push
   - Set environment variables

2. **Static Server:**
   - Upload `dist/` folder
   - Configure nginx to serve SPA
   - Redirect all routes to index.html

### Nginx Config (SPA)
```nginx
location / {
  try_files $uri $uri/ /index.html;
}
```

---

## 🔒 Security

- [ ] Validate all inputs
- [ ] Sanitize user data display
- [ ] Store token securely (httpOnly cookies preferred, but localStorage OK)
- [ ] Use HTTPS in production
- [ ] Implement CSRF protection (if needed)
- [ ] Rate limiting on backend

---

## 📱 Responsive Design

### Breakpoints
- Mobile: < 768px
- Tablet: 768px - 1024px
- Desktop: > 1024px

### Mobile Adjustments
- Sidebar: Collapsible drawer
- Tables: Horizontal scroll or card view
- Charts: Smaller, stacked
- Forms: Full-width

---

## 🎨 Accessibility

- [ ] Keyboard navigation
- [ ] ARIA labels
- [ ] Color contrast (WCAG AA)
- [ ] Focus indicators
- [ ] Screen reader support

---

## 📈 Performance

- [ ] Code splitting (React.lazy)
- [ ] Image optimization
- [ ] Lazy load charts
- [ ] Debounced search
- [ ] React Query caching
- [ ] Virtual scrolling for large tables (optional)

---

## 🧩 Future Features

- Real-time notifications (WebSocket)
- Dark mode
- Multi-language support
- Export data (PDF, CSV)
- Bulk actions
- Advanced filters
- User activity timeline
- Email notifications
