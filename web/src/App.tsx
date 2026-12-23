import { Suspense, lazy } from 'react'
import { Navigate, Route, Routes } from 'react-router-dom'
import ProtectedRoute from '@/components/ProtectedRoute'
import AppShell from '@/components/AppShell'
import LoginPage from '@/pages/LoginPage'
import RegisterPage from '@/pages/RegisterPage'
import DashboardPage from '@/pages/DashboardPage'
import SharePage from '@/pages/SharePage'
import PrivacyPolicyPage from '@/pages/PrivacyPolicyPage'
import DeleteAccountPage from '@/pages/DeleteAccountPage'
import TermsPage from '@/pages/TermsPage'
import HomePage from '@/pages/HomePage'
import { Spinner } from '@/components/ui'
import { useAuthStore } from '@/stores/auth'

// FE-002: ProjectWorkspacePage pulls in pdfjs-dist (a ~1.3MB worker plus its
// own loader code) purely for the PDF viewer. Lazy-loading it means
// Login/Register/Dashboard - which never touch a PDF - don't pay for that
// download at all.
const ProjectWorkspacePage = lazy(() => import('@/pages/ProjectWorkspacePage'))

function RootRoute() {
  const token = useAuthStore((s) => s.token)
  if (!token) {
    return <HomePage />
  }
  return <Navigate to="/dashboard" replace />
}

function App() {
  return (
    <Routes>
      <Route path="/" element={<RootRoute />} />
      <Route path="/home" element={<HomePage />} />
      <Route path="/login" element={<LoginPage />} />
      <Route path="/register" element={<RegisterPage />} />
      <Route path="/share/:token" element={<SharePage />} />
      <Route path="/privacy-policy" element={<PrivacyPolicyPage />} />
      <Route path="/delete-account" element={<DeleteAccountPage />} />
      <Route path="/terms" element={<TermsPage />} />
      <Route path="/terms-and-conditions" element={<TermsPage />} />

      <Route element={<ProtectedRoute />}>
        <Route element={<AppShell />}>
          <Route path="/dashboard" element={<DashboardPage />} />
          <Route
            path="/projects/:projectId"
            element={
              <Suspense
                fallback={
                  <div className="flex h-full items-center justify-center">
                    <Spinner />
                  </div>
                }
              >
                <ProjectWorkspacePage />
              </Suspense>
            }
          />
        </Route>
      </Route>

      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  )
}

export default App
