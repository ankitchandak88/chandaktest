import { Link } from 'react-router-dom'

export default function PrivacyPolicyPage() {
  return (
    <div className="min-h-screen bg-slate-50 py-12 px-4 sm:px-6 lg:px-8 text-slate-900">
      <div className="mx-auto max-w-3xl rounded-2xl border border-slate-200 bg-white p-8 shadow-sm sm:p-12">
        <div className="mb-8 flex flex-wrap items-center justify-between gap-4 border-b border-slate-200 pb-6">
          <div>
            <h1 className="text-3xl font-bold tracking-tight text-slate-900">
              CText (ChandakText) Privacy Policy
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
            <h2 className="text-lg font-semibold text-slate-900">1. What We Collect</h2>
            <ul className="mt-2 list-disc space-y-1.5 pl-5">
              <li>
                <strong>Account information:</strong> Your name and email address provided during registration.
              </li>
              <li>
                <strong>Your documents:</strong> PDF files you upload and the text extracted from them so you can search, excerpt, and annotate them.
              </li>
              <li>
                <strong>Your workspace content:</strong> Notes, excerpts, annotations, tags, defined terms, citations, and workspace board layouts you create.
              </li>
              <li>
                <strong>Share links:</strong> When you create a read-only share link, its token, optional password protection, and expiry date are stored. Share links expose notes and excerpts only—never the original PDF file.
              </li>
            </ul>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">2. How Your Content Is Used</h2>
            <p className="mt-2">
              Your documents and research content are used solely to provide CText workspace features to you and authorized members of your organization. We do not sell your personal data or use your uploaded documents to train any AI models.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">3. Third-Party AI Processing</h2>
            <p className="mt-2">
              If your organization administrator enables an external AI provider (such as OpenAI or Anthropic), using the AI assistant sends the active document excerpt/text, chat history, and your prompt to that provider solely to generate your requested response. No data is sent to third-party AI providers automatically or in the background.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">4. Data Retention &amp; Account Deletion</h2>
            <p className="mt-2">
              You may delete your account and associated workspace data at any time using our{' '}
              <Link to="/delete-account" className="font-medium text-blue-700 underline">
                Account Deletion page
              </Link>{' '}
              or from within the app. Deleted documents are soft-deleted and permanently purged along with derived excerpts and annotations after our retention window (30 days by default).
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">5. Security</h2>
            <p className="mt-2">
              All communications between the CText web/mobile apps and our servers are encrypted in transit via HTTPS/TLS. Passwords are securely hashed, and API access uses scoped bearer tokens.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">6. Children&apos;s Privacy</h2>
            <p className="mt-2">
              CText is a professional legal and academic research tool and is not directed at children under 13. We do not knowingly collect personal information from children.
            </p>
          </section>

          <section>
            <h2 className="text-lg font-semibold text-slate-900">7. Contact Us</h2>
            <p className="mt-2">
              For privacy inquiries or data deletion requests, contact{' '}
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
          <Link to="/terms" className="hover:text-slate-800 underline">Terms &amp; Conditions</Link>
          <Link to="/delete-account" className="hover:text-slate-800 underline">Delete Account</Link>
        </div>
      </div>
    </div>
  )
}
