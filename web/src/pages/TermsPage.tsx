import { Link } from 'react-router-dom'

export default function TermsPage() {
  return (
    <div className="min-h-screen bg-slate-50 py-12 px-4 sm:px-6 lg:px-8 text-slate-900">
      <div className="mx-auto max-w-3xl rounded-2xl border border-slate-200 bg-white p-8 shadow-sm sm:p-12">
        <div className="mb-8 flex flex-wrap items-center justify-between gap-4 border-b border-slate-200 pb-6">
          <div>
            <h1 className="text-3xl font-bold tracking-tight text-slate-900">
              CText (ChandakText) Terms &amp; Conditions
            </h1>
            <p className="mt-1 text-sm text-slate-500">
              Effective Date: November 24, 2026
            </p>
          </div>
          <Link
            to="/login"
            className="rounded-lg bg-slate-900 px-4 py-2 text-sm font-medium text-white hover:bg-slate-800"
          >
            Back to App
          </Link>
        </div>

        <div className="space-y-6 text-sm leading-relaxed text-slate-700">
          <section>
            <h2 className="text-lg font-semibold text-slate-900">1. Acceptance of Terms</h2>
            <p className="mt-2">
              By accessing or using the CText (ChandakText) web application, Android app, or iOS app, you agree to be bound by these Terms &amp; Conditions and our Privacy Policy.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">2. Account &amp; Organization Responsibility</h2>
            <p className="mt-2">
              You are responsible for safeguarding your login credentials and all activity under your account. Organization owners are responsible for managing team memberships, permissions, and shared links within their workspace.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">3. User Content &amp; Intellectual Property</h2>
            <p className="mt-2">
              You retain full ownership of all PDFs, legal briefs, notes, excerpts, and annotations you upload or create in CText. By uploading content, you grant us only the limited technical license needed to store, index, render, and export your content at your direction.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">4. Acceptable Use</h2>
            <p className="mt-2">
              You agree not to upload unlawful, infringing, or malicious content, attempt unauthorized access to other tenants&apos; workspaces, or abuse automated API rate limits.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">5. AI Assistant &amp; Legal Disclaimer</h2>
            <p className="mt-2">
              CText is a research and document-synthesis productivity tool. AI-generated summaries, suggested tags, or defined-term extractions are provided for assistance only and do not constitute legal advice. Always verify citations against original source documents.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">6. Subscriptions, Quotas &amp; Termination</h2>
            <p className="mt-2">
              Usage is subject to your active plan&apos;s project and storage limits. You may cancel or delete your account at any time via our{' '}
              <Link to="/delete-account" className="font-medium text-blue-700 underline">
                Delete Account page
              </Link>
              . We may suspend accounts that violate these terms or remain unpaid beyond applicable grace periods.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">7. Limitation of Liability</h2>
            <p className="mt-2">
              To the maximum extent permitted by law, ChandakInfotech provides CText &ldquo;as is&rdquo; and shall not be liable for indirect, incidental, or consequential damages arising from service interruptions or data loss beyond maintaining reasonable backups.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">8. Contact</h2>
            <p className="mt-2">
              Questions about these Terms may be sent to{' '}
              <a
                href="mailto:support@chandakinfotech.com"
                className="font-medium text-blue-700 underline"
              >
                support@chandakinfotech.com
              </a>
              .
            </p>
          </section>
        </div>

        <div className="mt-10 flex flex-wrap gap-4 border-t border-slate-200 pt-6 text-xs text-slate-500">
          <Link to="/privacy-policy" className="hover:text-slate-800 underline">Privacy Policy</Link>
          <Link to="/delete-account" className="hover:text-slate-800 underline">Delete Account</Link>
        </div>
      </div>
    </div>
  )
}
