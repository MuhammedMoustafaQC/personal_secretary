import React from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';
import LoginPage from '../features/auth/LoginPage';
import DashboardLayout from '../components/layout/DashboardLayout';
import AnalyticsPage from '../features/analytics/AnalyticsPage';
import { CircularProgress, Box } from '@mui/material';

const ProtectedRoute: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const { token, isLoading } = useAuth();

  if (isLoading) {
    return (
      <Box
        sx={{
          display: 'flex',
          justifyContent: 'center',
          alignItems: 'center',
          height: '100vh',
        }}
      >
        <CircularProgress />
      </Box>
    );
  }

  return token ? <>{children}</> : <Navigate to="/login" replace />;
};

const AppRoutes: React.FC = () => {
  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />

      <Route
        path="/"
        element={
          <ProtectedRoute>
            <DashboardLayout />
          </ProtectedRoute>
        }
      >
        <Route index element={<AnalyticsPage />} />
        <Route
          path="users"
          element={
            <div>
              <h1>Users Page (Coming Soon)</h1>
            </div>
          }
        />
        <Route
          path="tasks"
          element={
            <div>
              <h1>Tasks Page (Coming Soon)</h1>
            </div>
          }
        />
        <Route
          path="reports"
          element={
            <div>
              <h1>Reports Page (Coming Soon)</h1>
            </div>
          }
        />
      </Route>

      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
};

export default AppRoutes;
