import { useEffect, useRef } from 'react'
import { Link } from 'react-router-dom'
import gsap from 'gsap'
import { ScrollTrigger } from 'gsap/ScrollTrigger'
import {
  ArrowRight,
  BookOpen,
  FileText,
  Layers,
  Link2,
  Minimize2,
  ShieldCheck,
  Sparkles,
  Smartphone,
  FileDown,
} from 'lucide-react'

gsap.registerPlugin(ScrollTrigger)

const FEATURES = [
  {
    icon: Minimize2,
    title: 'Document Squeeze Mode',
    desc: 'Collapse hundreds of unannotated pages into compact accordion strips so only your highlighted evidence stays in view.',
    accent: 'from-blue-500/20 to-cyan-500/10 border-blue-500/30 text-cyan-300',
  },
  {
    icon: Layers,
    title: 'Infinite Canvas & Card Stacks',
    desc: 'Pull verbatim excerpts onto an unlimited 2D canvas, snap related exhibits into magnetic card decks, and organize multi-board workspaces.',
    accent: 'from-amber-500/20 to-orange-500/10 border-amber-500/30 text-amber-300',
  },
  {
    icon: BookOpen,
    title: 'Defined Terms Glossary',
    desc: 'Auto-extract contractual definitions ("Borrower" means...) from massive credit agreements and jump straight to the source clause.',
    accent: 'from-emerald-500/20 to-teal-500/10 border-emerald-500/30 text-emerald-300',
  },
  {
    icon: FileDown,
    title: '1-Click Word (.docx) Briefs',
    desc: 'Export entire workspace boards into structured Microsoft Word briefs with blockquoted citations, page numbers, and a glossary appendix.',
    accent: 'from-indigo-500/20 to-violet-500/10 border-indigo-500/30 text-indigo-300',
  },
  {
    icon: Link2,
    title: 'Elastic Tethers & Deep Links',
    desc: 'Live bezier rays connect every canvas card back to its exact PDF page. Copy chandaktext:// deep links to share smoking-gun quotes.',
    accent: 'from-sky-500/20 to-blue-500/10 border-sky-500/30 text-sky-300',
  },
  {
    icon: Smartphone,
    title: 'Web, iOS & Android Sync',
    desc: 'Start reviewing case files on desktop, continue annotating in court on iPad or Android, and stay 100% synced across every device.',
    accent: 'from-rose-500/20 to-pink-500/10 border-rose-500/30 text-rose-300',
  },
]

const WORKFLOW_STEPS = [
  {
    step: '01',
    title: 'Upload & Auto-Index',
    text: 'Drop bulky contracts, petitions, or case files. Full-text search and Defined Terms extraction run automatically.',
  },
  {
    step: '02',
    title: 'Squeeze, Highlight & Pull',
    text: 'Highlight key clauses, collapse irrelevant pages with Squeeze Mode, and drag excerpts straight onto your visual board.',
  },
  {
    step: '03',
    title: 'Stack, Link & Export Brief',
    text: 'Group contradicting exhibits into stacks, connect arguments with bezier links, and export a court-ready .docx brief.',
  },
]

export default function HomePage() {
  const rootRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    const ctx = gsap.context(() => {
      // Hero entrance timeline
      const tl = gsap.timeline({ defaults: { ease: 'power3.out' } })
      tl.from('.hero-badge', { y: -16, opacity: 0, duration: 0.5 })
        .from('.hero-title', { y: 28, opacity: 0, duration: 0.7 }, '-=0.25')
        .from('.hero-sub', { y: 20, opacity: 0, duration: 0.6 }, '-=0.4')
        .from('.hero-cta', { y: 18, opacity: 0, stagger: 0.1, duration: 0.5 }, '-=0.35')
        .from('.hero-preview', { y: 40, opacity: 0, scale: 0.97, duration: 0.8 }, '-=0.35')

      // Continuous floating cards inside the interactive preview
      gsap.to('.float-card-a', {
        y: -8,
        duration: 2.6,
        repeat: -1,
        yoyo: true,
        ease: 'sine.inOut',
      })
      gsap.to('.float-card-b', {
        y: 8,
        duration: 3.1,
        repeat: -1,
        yoyo: true,
        ease: 'sine.inOut',
      })

      // Animated dashed tether line
      gsap.to('.tether-line', {
        strokeDashoffset: -36,
        duration: 1.8,
        repeat: -1,
        ease: 'none',
      })

      // Scroll-triggered feature cards
      gsap.from('.feature-card', {
        scrollTrigger: {
          trigger: '.features-grid',
          start: 'top 82%',
        },
        y: 32,
        opacity: 0,
        duration: 0.6,
        stagger: 0.1,
        ease: 'power2.out',
      })

      // Scroll-triggered workflow steps
      gsap.from('.workflow-step', {
        scrollTrigger: {
          trigger: '.workflow-section',
          start: 'top 82%',
        },
        x: -24,
        opacity: 0,
        duration: 0.55,
        stagger: 0.15,
        ease: 'power2.out',
      })
    }, rootRef)

    return () => ctx.revert()
  }, [])

  return (
    <div ref={rootRef} className="min-h-screen bg-slate-950 text-slate-100 selection:bg-amber-400 selection:text-slate-950">
      {/* Ambient Background Glows */}
      <div className="pointer-events-none fixed inset-0 overflow-hidden">
        <div className="absolute -top-40 left-1/4 h-96 w-96 rounded-full bg-blue-700/20 blur-3xl" />
        <div className="absolute top-1/3 right-1/6 h-80 w-80 rounded-full bg-amber-500/10 blur-3xl" />
      </div>

      {/* Navbar */}
      <header className="sticky top-0 z-40 border-b border-white/10 bg-slate-950/80 backdrop-blur-md">
        <div className="mx-auto flex max-w-7xl items-center justify-between px-4 py-4 sm:px-6 lg:px-8">
          <Link to="/" className="flex items-center gap-2.5">
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-gradient-to-br from-blue-600 to-indigo-800 shadow-lg shadow-blue-900/40">
              <FileText className="h-5 w-5 text-amber-400" />
            </div>
            <div>
              <span className="text-lg font-extrabold tracking-tight text-white">CText</span>
              <span className="ml-1.5 hidden text-xs font-medium text-slate-400 sm:inline">
                by ChandakInfotech
              </span>
            </div>
          </Link>

          <nav className="hidden items-center gap-7 text-sm font-medium text-slate-300 md:flex">
            <a href="#features" className="transition hover:text-white">Features</a>
            <a href="#workflow" className="transition hover:text-white">Workflow</a>
            <Link to="/privacy-policy" className="transition hover:text-white">Privacy</Link>
          </nav>

          <div className="flex items-center gap-3">
            <Link
              to="/login"
              className="rounded-lg px-3.5 py-2 text-sm font-medium text-slate-200 transition hover:bg-white/10 hover:text-white"
            >
              Sign In
            </Link>
            <Link
              to="/register"
              className="inline-flex items-center gap-1.5 rounded-lg bg-amber-500 px-4 py-2 text-sm font-semibold text-slate-950 shadow-md shadow-amber-500/20 transition hover:bg-amber-400"
            >
              Start Free <ArrowRight className="h-4 w-4" />
            </Link>
          </div>
        </div>
      </header>

      {/* Hero Section */}
      <section className="relative mx-auto max-w-7xl px-4 pt-16 pb-20 sm:px-6 lg:px-8 lg:pt-24">
        <div className="mx-auto max-w-3xl text-center">
          <div className="hero-badge mb-6 inline-flex items-center gap-2 rounded-full border border-amber-400/30 bg-amber-400/10 px-4 py-1.5 text-xs font-semibold tracking-wide text-amber-300">
            <Sparkles className="h-3.5 w-3.5" />
            LEGAL &amp; ACADEMIC PDF SYNTHESIS WORKSPACE
          </div>

          <h1 className="hero-title text-4xl font-extrabold tracking-tight text-white sm:text-6xl">
            Read Deeply.{' '}
            <span className="bg-gradient-to-r from-amber-300 via-amber-400 to-cyan-300 bg-clip-text text-transparent">
              Synthesize Visually.
            </span>
          </h1>

          <p className="hero-sub mt-6 text-base leading-relaxed text-slate-300 sm:text-lg">
            CText transforms dense 300-page contracts, case law, and research PDFs into an interactive split-screen workspace. Squeeze irrelevant pages, stack evidence on an infinite canvas, and export court-ready Word briefs in one click.
          </p>

          <div className="mt-8 flex flex-wrap items-center justify-center gap-4">
            <Link
              to="/register"
              className="hero-cta inline-flex items-center gap-2 rounded-xl bg-blue-600 px-6 py-3.5 text-sm font-semibold text-white shadow-lg shadow-blue-600/30 transition hover:bg-blue-500"
            >
              Create Free Workspace <ArrowRight className="h-4 w-4" />
            </Link>
            <Link
              to="/login"
              className="hero-cta inline-flex items-center gap-2 rounded-xl border border-white/15 bg-white/5 px-6 py-3.5 text-sm font-semibold text-slate-100 backdrop-blur transition hover:bg-white/10"
            >
              Open Web App
            </Link>
          </div>
        </div>

        {/* Animated Interactive Split-Workspace Preview */}
        <div className="hero-preview relative mx-auto mt-14 max-w-5xl rounded-2xl border border-white/15 bg-slate-900/90 p-3 shadow-2xl shadow-blue-950/60 backdrop-blur sm:p-5">
          <div className="mb-3 flex items-center justify-between border-b border-white/10 pb-3">
            <div className="flex items-center gap-2">
              <span className="h-3 w-3 rounded-full bg-rose-500/80" />
              <span className="h-3 w-3 rounded-full bg-amber-400/80" />
              <span className="h-3 w-3 rounded-full bg-emerald-400/80" />
              <span className="ml-3 text-xs font-medium text-slate-400">
                Apex Credit Agreement — Arbitration Brief
              </span>
            </div>
            <div className="hidden items-center gap-2 text-xs sm:flex">
              <span className="rounded-md bg-blue-500/20 px-2.5 py-1 text-blue-300">Squeeze Mode ON</span>
              <span className="rounded-md bg-amber-500/20 px-2.5 py-1 text-amber-300">Glossary (14 Terms)</span>
            </div>
          </div>

          <div className="relative grid gap-4 md:grid-cols-2">
            {/* Left Pane: PDF Reader Mock */}
            <div className="rounded-xl border border-white/10 bg-slate-950/80 p-4">
              <div className="mb-2 flex items-center justify-between text-[11px] font-semibold uppercase tracking-wider text-slate-400">
                <span>Document Reader · Page 14</span>
                <span className="text-cyan-400">2-Way Tether Active</span>
              </div>
              <div className="space-y-2.5 text-xs leading-relaxed text-slate-300">
                <p>
                  <span className="rounded bg-amber-400/25 px-1 text-amber-200 underline decoration-amber-400">
                    &ldquo;Material Adverse Effect&rdquo;
                  </span>{' '}
                  means any event, occurrence, or condition that has a materially adverse impact on the Borrower&apos;s consolidated assets.
                </p>
                <div className="rounded-lg border border-dashed border-slate-700 bg-slate-900/70 px-3 py-1.5 text-center text-[11px] text-slate-400">
                  ⋯ Pages 15–41 Collapsed (Squeeze Mode) ⋯
                </div>
                <p>
                  <span className="rounded bg-cyan-400/20 px-1 text-cyan-200">
                    Section 7.04 Governing Law:
                  </span>{' '}
                  This Agreement shall be construed in accordance with the laws of New York.
                </p>
              </div>
            </div>

            {/* Right Pane: Infinite Canvas Mock */}
            <div className="relative rounded-xl border border-white/10 bg-slate-950/80 p-4">
              <div className="mb-3 flex items-center justify-between text-[11px] font-semibold uppercase tracking-wider text-slate-400">
                <span>Research Canvas · Main Board</span>
                <span className="rounded bg-indigo-500/25 px-2 py-0.5 text-indigo-300">📚 Stack (3 items)</span>
              </div>

              {/* Animated SVG Tether */}
              <svg
                className="pointer-events-none absolute inset-0 h-full w-full"
                viewBox="0 0 400 180"
                fill="none"
              >
                <path
                  d="M 110 75 C 190 40, 220 130, 290 95"
                  stroke="#22d3ee"
                  strokeWidth="2"
                  strokeDasharray="6 6"
                  className="tether-line"
                />
              </svg>

              <div className="relative grid grid-cols-2 gap-3 pt-1">
                <div className="float-card-a rounded-xl border border-amber-400/40 bg-slate-900 p-3 shadow-lg">
                  <div className="text-[10px] font-bold uppercase text-amber-400">Excerpt · p.14</div>
                  <p className="mt-1 text-xs text-slate-200">
                    MAE carve-out applies only if disproportionate to industry peers.
                  </p>
                </div>
                <div className="float-card-b mt-6 rounded-xl border border-cyan-400/40 bg-slate-900 p-3 shadow-lg">
                  <div className="text-[10px] font-bold uppercase text-cyan-400">Advocate Note</div>
                  <p className="mt-1 text-xs text-slate-200">
                    Cite SDNY precedent on MAE burden of proof in Opening Brief.
                  </p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Features Bento Grid */}
      <section id="features" className="mx-auto max-w-7xl px-4 py-20 sm:px-6 lg:px-8">
        <div className="mb-12 text-center">
          <h2 className="text-3xl font-bold tracking-tight text-white sm:text-4xl">
            Built for Advocates, Researchers &amp; Analysts
          </h2>
          <p className="mt-3 text-slate-400">
            Every tool you need to dissect complex documents without losing context.
          </p>
        </div>

        <div className="features-grid grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {FEATURES.map((f) => {
            const Icon = f.icon
            return (
              <div
                key={f.title}
                className="feature-card group rounded-2xl border border-white/10 bg-slate-900/70 p-6 transition hover:border-white/25 hover:bg-slate-900"
              >
                <div
                  className={`mb-4 inline-flex h-11 w-11 items-center justify-center rounded-xl border bg-gradient-to-br ${f.accent}`}
                >
                  <Icon className="h-5 w-5" />
                </div>
                <h3 className="text-lg font-semibold text-white">{f.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-slate-400">{f.desc}</p>
              </div>
            )
          })}
        </div>
      </section>

      {/* Workflow Section */}
      <section id="workflow" className="workflow-section border-y border-white/10 bg-slate-900/40 py-20">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="mb-12 max-w-2xl">
            <h2 className="text-3xl font-bold tracking-tight text-white">
              From Raw PDFs to Court-Ready Briefs in 3 Steps
            </h2>
          </div>
          <div className="grid gap-8 md:grid-cols-3">
            {WORKFLOW_STEPS.map((s) => (
              <div
                key={s.step}
                className="workflow-step rounded-2xl border border-white/10 bg-slate-950/80 p-6"
              >
                <div className="text-3xl font-black text-amber-400/80">{s.step}</div>
                <h3 className="mt-3 text-lg font-semibold text-white">{s.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-slate-400">{s.text}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* CTA Banner */}
      <section className="mx-auto max-w-5xl px-4 py-20 sm:px-6 lg:px-8">
        <div className="rounded-3xl border border-blue-500/30 bg-gradient-to-br from-blue-900/50 via-slate-900 to-slate-950 p-8 text-center sm:p-14">
          <ShieldCheck className="mx-auto h-10 w-10 text-amber-400" />
          <h2 className="mt-4 text-3xl font-bold text-white sm:text-4xl">
            Ready to upgrade your document workflow?
          </h2>
          <p className="mx-auto mt-3 max-w-xl text-sm text-slate-300 sm:text-base">
            Sign in on Web, Android, or iOS and keep all your briefs, highlights, and canvas boards synchronized.
          </p>
          <div className="mt-8 flex flex-wrap justify-center gap-4">
            <Link
              to="/register"
              className="rounded-xl bg-amber-500 px-7 py-3 text-sm font-bold text-slate-950 transition hover:bg-amber-400"
            >
              Get Started Free
            </Link>
            <Link
              to="/login"
              className="rounded-xl border border-white/20 px-7 py-3 text-sm font-semibold text-white transition hover:bg-white/10"
            >
              Sign In
            </Link>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-white/10 py-10 text-sm text-slate-400">
        <div className="mx-auto flex max-w-7xl flex-col items-center justify-between gap-4 px-4 sm:flex-row sm:px-6 lg:px-8">
          <p>© {new Date().getFullYear()} CText · ChandakInfotech. All rights reserved.</p>
          <div className="flex flex-wrap items-center gap-6">
            <Link to="/privacy-policy" className="transition hover:text-white">Privacy Policy</Link>
            <Link to="/terms" className="transition hover:text-white">Terms &amp; Conditions</Link>
            <Link to="/delete-account" className="transition hover:text-white">Delete Account</Link>
            <a href="mailto:support@chandakinfotech.com" className="transition hover:text-white">
              Support
            </a>
          </div>
        </div>
      </footer>
    </div>
  )
}
