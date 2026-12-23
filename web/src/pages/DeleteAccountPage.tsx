import { useState, type FormEvent } from 'react'
import { Link } from 'react-router-dom'
import axios from 'axios'

const API_BASE = import.meta.env.VITE_API_BASE_URL ?? '/api/v1'

export default function DeleteAccountPage() {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [confirmed, setConfirmed] = useState(false)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [success, setSuccess] = useState(false)

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    if (!confirmed) {
      setError('Please confirm that you understand account deletion is permanent.')
      return
    }
    setLoading(true)
    setError(null)
    try {
      const loginRes = await axios.post<{ data: { token: string } }>(`${API_BASE}/auth/login`, {
        email: email.trim(),
        password,
      })
      const token = loginRes.data?.data?.token
      if (!token) {
        throw new Error('Authentication failed.')
      }

      await axios.delete(`${API_BASE}/me`, {
        headers: {
          Authorization: `Bearer ${token}`,
          Accept: 'application/json',
        },
        data: { password },
      })

      localStorage.removeItem('auth_token')
      localStorage.removeItem('organization_id')
      setSuccess(true)
    } catch (err: unknown) {
      if (axios.isAxiosError(err)) {
        const msg =
          (err.response?.data as { message?: string } | undefined)?.message ||
          'Unable to verify credentials or delete account.'
        setError(msg)
      } else {
        setError('An unexpected error occurred. Please contact support.')
      }
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen bg-slate-50 py-12 px-4 sm:px-6 lg:px-8 text-slate-900">
      <div className="mx-auto max-w-2xl rounded-2xl border border-slate-200 bg-white p-8 shadow-sm sm:p-12">
        <div className="mb-8 flex flex-wrap items-center justify-between gap-4 border-b border-slate-200 pb-6">
          <div>
            <h1 className="text-3xl font-bold tracking-tight text-slate-900">
              Delete Your CText Account
            </h1>
            <p className="mt-1 text-sm text-slate-500">
              Self-service account &amp; data deletion request
            </p>
          </div>
          <Link
            to="/login"
            className="rounded-lg bg-slate-900 px-4 py-2 text-sm font-medium text-white hover:bg-slate-800"
          >
            Back to App
          </Link>
        </div>

        <div className="mb-8 space-y-3 rounded-xl border border-amber-200 bg-amber-50 p-4 text-sm text-amber-950">
          <p className="font-semibold">What happens when you delete your account:</p>
          <ul className="list-disc space-y-1 pl-5">
            <li>Your user profile, login credentials, and active API tokens are removed immediately.</li>
            <li>If you are the sole member of an organization, its projects, workspace boards, excerpts, notes, and uploaded PDFs are deleted (soft-deleted PDFs are permanently purged within 30 days).</li>
            <li>If your organization has other members, you must transfer ownership to another member before deleting your account.</li>
          </ul>
        </div>

        {success ? (
          <div className="rounded-xl border border-emerald-200 bg-emerald-50 p-6 text-emerald-950">
            <h2 className="text-lg font-semibold">Account Deleted Successfully</h2>
            <p className="mt-2 text-sm">
              Your CText account and active access tokens have been permanently removed. If you need any further assistance, email{' '}
              <a href="mailto:support@chandakinfotech.com" className="font-medium underline">
                support@chandakinfotech.com
              </a>
              .
            </p>
          </div>
        ) : (
          <form onSubmit={handleSubmit} className="space-y-4">
            {error && (
              <div className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
                {error}
              </div>
            )}

            <div>
              <label htmlFor="email" className="block text-sm font-medium text-slate-700">
                Account Email
              </label>
              <input
                id="email"
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="you@example.com"
                className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-blue-600 focus:outline-none"
              />
            </div>

            <div>
              <label htmlFor="password" className="block text-sm font-medium text-slate-700">
                Password
              </label>
              <input
                id="password"
                type="password"
                required
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Enter your account password"
                className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm focus:border-blue-600 focus:outline-none"
              />
            </div>

            <label className="flex items-start gap-2.5 pt-2 text-sm text-slate-700">
              <input
                type="checkbox"
                checked={confirmed}
                onChange={(e) => setConfirmed(e.target.checked)}
                className="mt-1 h-4 w-4 rounded border-slate-300 text-red-600"
              />
              <span>
                I understand that deleting my CText account is irreversible and will remove my workspace access and personal data.
              </span>
            </label>

            <button
              type="submit"
              disabled={loading}
              className="w-full rounded-lg bg-red-600 px-4 py-2.5 text-sm font-semibold text-white hover:bg-red-700 disabled:opacity-60"
            >
              {loading ? 'Deleting Account...' : 'Permanently Delete My Account'}
            </button>

            <p className="pt-2 text-center text-xs text-slate-500">
              Prefer email support? Send your deletion request to{' '}
              <a href="mailto:support@chandakinfotech.com" className="text-blue-700 underline">
                support@chandakinfotech.com
              </a>
              .
            </p>
          </form>
        )}

        <div className="mt-10 flex flex-wrap gap-4 border-t border-slate-200 pt-6 text-xs text-slate-500">
          <Link to="/privacy-policy" className="hover:text-slate-800 underline">Privacy Policy</Link>
          <Link to="/terms" className="hover:text-slate-800 underline">Terms &amp; Conditions</Link>
        </div>
      </div>
    </div>
  )
}
