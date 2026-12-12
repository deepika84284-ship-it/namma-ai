import { useMemo, useState } from 'react';
import {
  Check,
  ChevronDown,
  ChevronUp,
  Download,
  ExternalLink,
  FileArchive,
  FileCode2,
  FileSpreadsheet,
  FileText,
  FolderGit2,
  Search,
} from 'lucide-react';
import {
  DELIVERABLES,
  ENDPOINTS,
  PROJECT_META,
  THIRTY_SECTIONS,
  VERIFICATION_MATRIX,
} from './data/nammaData';

const DIAGRAMS = [
  {
    id: '01_overall_system_architecture',
    label: '01. Overall System',
    title: 'Overall System Architecture',
    summary:
      'Three-tier architecture connecting the Flutter Android client (19 screens + local sqflite cache) over HTTPS to FastAPI v2.0.2 on Vercel and Gemini, Groq, Open-Meteo, and Firebase providers.',
  },
  {
    id: '02_flutter_fastapi_communication',
    label: '02. Flutter ↔ FastAPI',
    title: 'Flutter-to-FastAPI Communication Pipeline',
    summary:
      'ZenithApiService manages Bearer JWT headers, 15s–30s timeouts, and Multipart uploads while NammaDataService gracefully falls back to sqflite on offline errors.',
  },
  {
    id: '03_authentication_workflow',
    label: '03. Authentication',
    title: 'Multi-Path Authentication Workflow',
    summary:
      'Supports PBKDF2-SHA256 local login, dual DB + stateless HMAC Email OTP, Firebase Google Sign-In (X.509 verify), Guest browsing, and Vercel cold-start JWT re-hydration.',
  },
  {
    id: '04_ai_request_response_workflow',
    label: '04. AI & Fallback',
    title: 'AI Request–Response & Fallback Workflow',
    summary:
      'Routes weather intent, injects 5-min TTL SQLite RAG context for schemes and crops, calls Google Gemini primary models, and automatically falls back to Groq on 429 quota limits.',
  },
  {
    id: '05_ocr_document_processing',
    label: '05. OCR Pipeline',
    title: 'OCR Document Processing & Verification Status',
    summary:
      'Backend /api/ocr/scan validates up to 10 MB uploads via magic bytes and Pillow resize before Gemini/Groq Vision extraction. Flutter namma_ocr_screen.dart currently uses a mock stub; live OCR verification is pending.',
  },
  {
    id: '06_voice_assistant_processing',
    label: '06. Voice Assistant',
    title: 'Bilingual Voice Assistant Processing Workflow',
    summary:
      'speech_to_text captures editable ta-IN / en-IN transcripts, /api/voice/query short-circuits live weather without LLM cost or invokes ask_ai_model(), and flutter_tts speaks at 0.48 rate.',
  },
  {
    id: '07_database_workflow',
    label: '07. Database & Sync',
    title: 'Dual-Tier SQLite & Offline Sync Workflow',
    summary:
      'Maps 13 backend SQLite tables (database.py) and 2 device sqflite tables (cached_kv, offline_history) synced via POST /api/offline/sync.',
  },
  {
    id: '08_deployment_architecture',
    label: '08. Deployment & OTA',
    title: 'Production Deployment & OTA Distribution',
    summary:
      'GitHub main (eef173e) deploys backend-api/ to Vercel (@vercel/python), while /api/app/update and /api/app/admin manage Android OTA APK releases.',
  },
] as const;

const SCREEN_ASSETS = [
  { file: '01_splash.png', label: '01 · Splash' },
  { file: '06_home.png', label: '06 · Home' },
  { file: '08_agriculture.png', label: '08 · Agriculture' },
  { file: '13_government_schemes.png', label: '13 · Schemes' },
  { file: '15_voice_assistant.png', label: '15 · Voice' },
  { file: '16_ai_chat.png', label: '16 · AI Chat' },
  { file: '18_crop_disease.png', label: '18 · Crop Disease' },
  { file: '19_document_ocr.png', label: '19 · Document OCR' },
  { file: '20_health.png', label: '20 · Health' },
  { file: '22_nearby_centers.png', label: '22 · Nearby Centers' },
] as const;

const APP_SCREENSHOTS = [
  { file: 'verify_login.png', label: 'Authentication & Login' },
  { file: 'home_dashboard.png', label: 'Home Dashboard' },
  { file: 'home_active.png', label: 'Active Modules View' },
  { file: 'chat_screen.png', label: 'Bilingual AI Chat' },
  { file: 'namma_live.png', label: 'Live Rural Services' },
] as const;

export default function App() {
  const [downloadedIds, setDownloadedIds] = useState<Record<string, boolean>>({});

  const [activeDiagramId, setActiveDiagramId] = useState<string>(DIAGRAMS[0].id);
  const [endpointQuery, setEndpointQuery] = useState('');
  const [endpointTagFilter, setEndpointTagFilter] = useState('all');
  const [workflowQuery, setWorkflowQuery] = useState('');
  const [expandedSection, setExpandedSection] = useState<string | null>('01');

  const activeDiagram = useMemo(
    () => DIAGRAMS.find((d) => d.id === activeDiagramId) ?? DIAGRAMS[0],
    [activeDiagramId]
  );

  const routerTags = useMemo(() => {
    const unique = Array.from(new Set(ENDPOINTS.map((e) => e.tag))).sort();
    return ['all', ...unique];
  }, []);

  const filteredEndpoints = useMemo(() => {
    const q = endpointQuery.trim().toLowerCase();
    return ENDPOINTS.filter((ep) => {
      const tagMatch = endpointTagFilter === 'all' || ep.tag === endpointTagFilter;
      if (!tagMatch) return false;
      if (!q) return true;
      return (
        ep.path.toLowerCase().includes(q) ||
        ep.summary.toLowerCase().includes(q) ||
        ep.tag.toLowerCase().includes(q) ||
        ep.method.toLowerCase().includes(q)
      );
    });
  }, [endpointQuery, endpointTagFilter]);

  const filteredSections = useMemo(() => {
    const q = workflowQuery.trim().toLowerCase();
    if (!q) return THIRTY_SECTIONS;
    return THIRTY_SECTIONS.filter(
      (s) =>
        s.num.includes(q) ||
        s.title.toLowerCase().includes(q) ||
        s.ta.includes(q) ||
        s.summary.toLowerCase().includes(q)
    );
  }, [workflowQuery]);

  function markDownloaded(id: string) {
    setDownloadedIds((prev) => ({ ...prev, [id]: true }));
  }

  return (
    <div className="min-h-screen bg-white text-[#122318]">
      {/* Strict 3-Zone Top Bar Contract */}
      <header className="sticky top-0 z-30 border-b border-[#DCE7DF] bg-white/95 backdrop-blur-sm">
        <div className="mx-auto flex max-w-[1280px] items-center justify-between gap-8 px-6 py-3.5">
          <a
            href="#top"
            className="whitespace-nowrap shrink-0 text-lg font-extrabold tracking-tight text-[#0F5132] focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-[#16834A]"
          >
            Namma AI
          </a>

          <nav
            aria-label="Primary sections"
            className="hidden items-center gap-6 text-sm font-medium text-[#53695A] md:flex"
          >
            <a
              href="#deliverables"
              className="whitespace-nowrap shrink-0 transition-colors duration-150 hover:text-[#0F5132] hover:underline hover:underline-offset-4"
            >
              Deliverables
            </a>
            <a
              href="#architecture"
              className="whitespace-nowrap shrink-0 transition-colors duration-150 hover:text-[#0F5132] hover:underline hover:underline-offset-4"
            >
              Architecture
            </a>
            <a
              href="#api"
              className="whitespace-nowrap shrink-0 transition-colors duration-150 hover:text-[#0F5132] hover:underline hover:underline-offset-4"
            >
              API Contract
            </a>
            <a
              href="#workflow"
              className="whitespace-nowrap shrink-0 transition-colors duration-150 hover:text-[#0F5132] hover:underline hover:underline-offset-4"
            >
              Workflow
            </a>
            <a
              href="#audit"
              className="whitespace-nowrap shrink-0 transition-colors duration-150 hover:text-[#0F5132] hover:underline hover:underline-offset-4"
            >
              Audit
            </a>
          </nav>

          <div className="shrink-0">
            <a
              href="/downloads/Namma_AI_Documentation_PDFs.zip"
              download="Namma_AI_Documentation_PDFs.zip"
              onClick={() => markDownloaded('pdfs-zip')}
              className="inline-flex min-h-[40px] items-center gap-2 whitespace-nowrap shrink-0 rounded-lg bg-[#16834A] px-4 py-2 text-xs font-semibold text-white transition-colors duration-150 hover:bg-[#0F5132] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#16834A]"
            >
              <Download className="h-4 w-4" aria-hidden="true" />
              <span>Download All PDFs (ZIP)</span>
            </a>
          </div>
        </div>
      </header>

      <main id="top">
        {/* Hero Split Section */}
        <section className="border-b border-[#DCE7DF] bg-[#F7FAF5]">
          <div className="mx-auto max-w-[1280px] px-6 py-12 lg:py-16">
            <div className="grid grid-cols-1 items-stretch gap-8 lg:grid-cols-12">
              <div className="flex flex-col justify-center lg:col-span-7">
                <p className="mb-3 text-xs font-semibold tracking-wide text-[#16834A]">
                  Client Handover Documentation · Tamil &amp; English · Verified Source Audit
                </p>
                <h1 className="text-balance text-3xl font-extrabold tracking-tight text-[#122318] sm:text-4xl lg:text-[2.85rem] lg:leading-[1.12]">
                  NAMMA AI – Rural Accessible Multimodal AI Assistant
                </h1>
                <p className="mt-3 text-base font-semibold text-[#0F5132]">
                  நம்ம AI – கிராமப்புற மக்களுக்கான தமிழ் &amp; ஆங்கில AI உதவியாளர்
                </p>
                <p className="mt-4 max-w-2xl text-[15px] leading-relaxed text-[#3F5347]">
                  Complete client-ready technical documentation, 30-slide corporate presentation,
                  system architecture diagrams, OpenAPI specification, and editable Word/PowerPoint
                  handover files generated directly from the verified Flutter and FastAPI source code.
                </p>

                <div className="mt-7 flex flex-wrap items-center gap-3">
                  <a
                    href="/downloads/Namma_AI_Documentation_PDFs.zip"
                    download="Namma_AI_Documentation_PDFs.zip"
                    onClick={() => markDownloaded('pdfs-zip')}
                    className="inline-flex min-h-[44px] items-center gap-2 whitespace-nowrap shrink-0 rounded-lg bg-[#16834A] px-5 py-2.5 text-sm font-semibold text-white transition-colors duration-150 hover:bg-[#0F5132] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#16834A]"
                  >
                    <FileArchive className="h-4 w-4" aria-hidden="true" />
                    <span>Download All PDFs (ZIP)</span>
                  </a>

                  <a
                    href="/downloads/Namma_AI_Complete_Handover_Kit.zip"
                    download="Namma_AI_Complete_Handover_Kit.zip"
                    onClick={() => markDownloaded('full-zip')}
                    className="inline-flex min-h-[44px] items-center gap-2 whitespace-nowrap shrink-0 rounded-lg border border-[#16834A] bg-white px-5 py-2.5 text-sm font-semibold text-[#0F5132] transition-colors duration-150 hover:bg-[#E8F5E9] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#16834A]"
                  >
                    <Download className="h-4 w-4" aria-hidden="true" />
                    <span>Complete Kit (PDF + PPTX + DOCX)</span>
                  </a>
                </div>

                <div className="mt-6 flex flex-wrap items-center gap-x-4 gap-y-2 text-xs text-[#53695A]">
                  <a
                    href={PROJECT_META.githubUrl}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-1.5 font-medium text-[#0F5132] hover:underline"
                  >
                    <FolderGit2 className="h-3.5 w-3.5" aria-hidden="true" />
                    <span>GitHub · commit {PROJECT_META.commitSha}</span>
                    <ExternalLink className="h-3 w-3" aria-hidden="true" />
                  </a>
                  <span aria-hidden="true">·</span>
                  <a
                    href={`${PROJECT_META.backendLiveUrl}/docs`}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-1.5 font-medium text-[#0F5132] hover:underline"
                  >
                    <span>Live FastAPI Docs</span>
                    <ExternalLink className="h-3 w-3" aria-hidden="true" />
                  </a>
                  <span aria-hidden="true">·</span>
                  <span className="font-mono">
                    {PROJECT_META.frontendPkg} v{PROJECT_META.frontendVersion}
                  </span>
                </div>
              </div>

              <div className="flex flex-col justify-between rounded-xl border border-[#DCE7DF] bg-white p-6 lg:col-span-5">
                <div className="flex flex-1 items-center justify-center rounded-lg bg-[#F7FAF5] p-6">
                  <img
                    src="/namma-assets/branding/namma_ai_logo.png"
                    alt="Namma AI official mascot and farmer handshake logo"
                    referrerPolicy="no-referrer"
                    className="h-52 w-52 object-contain"
                  />
                </div>
                <div className="mt-5 grid grid-cols-2 gap-3 border-t border-[#DCE7DF] pt-4 text-xs">
                  <div>
                    <div className="text-[#53695A]">Backend API</div>
                    <div className="mt-0.5 font-mono font-semibold text-[#122318]">
                      FastAPI v{PROJECT_META.backendVersion}
                    </div>
                  </div>
                  <div>
                    <div className="text-[#53695A]">Delivery Portal</div>
                    <div className="mt-0.5 font-semibold text-[#122318]">
                      Vercel Production Suite
                    </div>
                  </div>
                </div>
              </div>
            </div>

            {/* Full-width 4-column KPI strip below hero split */}
            <div className="mt-8 grid grid-cols-2 gap-4 lg:grid-cols-4">
              <div className="rounded-xl border border-[#DCE7DF] bg-white px-5 py-4">
                <div className="text-2xl font-extrabold text-[#0F5132] tabular-nums">
                  {PROJECT_META.totalScreens}
                </div>
                <div className="mt-1 text-xs font-medium text-[#53695A]">
                  Flutter Mobile Screens
                </div>
              </div>
              <div className="rounded-xl border border-[#DCE7DF] bg-white px-5 py-4">
                <div className="text-2xl font-extrabold text-[#0F5132] tabular-nums">
                  {PROJECT_META.totalEndpoints}
                </div>
                <div className="mt-1 text-xs font-medium text-[#53695A]">
                  Verified OpenAPI Operations ({PROJECT_META.totalRouters} Routers)
                </div>
              </div>
              <div className="rounded-xl border border-[#DCE7DF] bg-white px-5 py-4">
                <div className="text-2xl font-extrabold text-[#0F5132] tabular-nums">
                  {PROJECT_META.totalDbTables}
                </div>
                <div className="mt-1 text-xs font-medium text-[#53695A]">
                  Backend SQLite Tables + 2 Client
                </div>
              </div>
              <div className="rounded-xl border border-[#DCE7DF] bg-white px-5 py-4">
                <div className="text-2xl font-extrabold text-[#0F5132] tabular-nums">
                  {PROJECT_META.totalDistricts}
                </div>
                <div className="mt-1 text-xs font-medium text-[#53695A]">
                  Tamil Nadu Districts Supported
                </div>
              </div>
            </div>
          </div>

          <div className="mt-6 grid grid-cols-1 gap-4 md:grid-cols-2">
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Android APK Build Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Release APK Pending
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                Debug APK (<span className="font-mono">namma-ai-debug.apk</span>, 228 MB) is built
                locally in the Flutter workspace. Signed Release APK distribution is pending upload
                to GitHub Releases or Firebase App Distribution (binaries &gt;100 MB exceed static
                repo limits).
              </p>
            </div>
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Product Demo Video Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Pending Recording
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                No Namma AI demo video file is present in the repository yet. Live app screenshots
                and the compiled Screenshots PDF are available for immediate download above.
              </p>
            </div>
          </div>
        </section>

        {/* Deliverables Download Section */}
        <section id="deliverables" className="mx-auto max-w-[1280px] px-6 py-14">
          <div className="flex flex-col justify-between gap-4 border-b border-[#DCE7DF] pb-5 md:flex-row md:items-end">
            <div>
              <p className="text-xs font-semibold text-[#16834A]">
                Direct Laptop Downloads · Bilingual A4 PDFs, PPTX, DOCX &amp; ZIP
              </p>
              <h2 className="mt-1 text-2xl font-bold text-[#122318]">
                Download Project Documentation Files
              </h2>
            </div>
            <p className="max-w-md text-xs text-[#53695A]">
              Every PDF uses A4 page geometry (16:9 for slides), running headers and page numbers,
              embedded Noto Sans Tamil fonts, and verified diagrams.
            </p>
          </div>

          <div className="mt-6 grid grid-cols-1 gap-4 md:grid-cols-2 lg:grid-cols-3">
            {DELIVERABLES.map((item) => {
              const isDone = downloadedIds[item.id];
              const isPrimary = item.kind === 'zip';
              const Icon =
                item.kind === 'zip'
                  ? FileArchive
                  : item.kind === 'pdf'
                  ? FileText
                  : item.filename.endsWith('.pptx')
                  ? FileSpreadsheet
                  : FileCode2;

              return (
                <div
                  key={item.id}
                  className={`flex flex-col justify-between rounded-xl border p-5 transition-colors duration-150 ${
                    isPrimary
                      ? 'border-[#16834A] bg-[#F7FAF5]'
                      : 'border-[#DCE7DF] bg-white'
                  }`}
                >
                  <div>
                    <div className="flex items-center justify-between gap-3 text-xs text-[#53695A]">
                      <span>{item.format}</span>
                      <span className="font-mono font-semibold text-[#0F5132] tabular-nums">
                        {item.size}
                      </span>
                    </div>
                    <h3 className="mt-2.5 text-base font-bold text-[#122318]">{item.title}</h3>
                    <p className="mt-1.5 text-sm leading-relaxed text-[#475569]">
                      {item.subtitle}
                    </p>
                  </div>

                  <div className="mt-5 flex items-center justify-between gap-3 border-t border-[#DCE7DF] pt-4">
                    <span className="truncate font-mono text-[11px] text-[#53695A]">
                      {item.filename}
                    </span>
                    <div className="flex items-center gap-2 shrink-0">
                      <a
                        href={item.url}
                        download={item.filename}
                        data-download={item.filename}
                        onClick={() => markDownloaded(item.id)}
                        className={`inline-flex min-h-[40px] items-center gap-1.5 whitespace-nowrap shrink-0 rounded-lg px-3.5 py-2 text-xs font-semibold transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#16834A] ${
                          isPrimary
                            ? 'bg-[#16834A] text-white hover:bg-[#0F5132]'
                            : 'border border-[#16834A] bg-white text-[#0F5132] hover:bg-[#E8F5E9]'
                        }`}
                      >
                        {isDone ? (
                          <Check className="h-3.5 w-3.5" aria-hidden="true" />
                        ) : (
                          <Icon className="h-3.5 w-3.5" aria-hidden="true" />
                        )}
                        <span>
                          {isDone
                            ? 'Downloaded'
                            : item.kind === 'pdf'
                            ? 'Download PDF'
                            : item.kind === 'zip'
                            ? 'Download ZIP'
                            : 'Download File'}
                        </span>
                      </a>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>

          <div className="mt-6 grid grid-cols-1 gap-4 md:grid-cols-2">
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Android APK Build Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Release APK Pending
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                Debug APK (<span className="font-mono">namma-ai-debug.apk</span>, 228 MB) is built
                locally in the Flutter workspace. Signed Release APK distribution is pending upload
                to GitHub Releases or Firebase App Distribution (binaries &gt;100 MB exceed static
                repo limits).
              </p>
            </div>
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Product Demo Video Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Pending Recording
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                No Namma AI demo video file is present in the repository yet. Live app screenshots
                and the compiled Screenshots PDF are available for immediate download above.
              </p>
            </div>
          </div>
        </section>

        {/* Architecture & Workflow Diagrams Section */}
        <section id="architecture" className="border-y border-[#DCE7DF] bg-[#F7FAF5] py-14">
          <div className="mx-auto max-w-[1280px] px-6">
            <div className="flex flex-col justify-between gap-4 md:flex-row md:items-end">
              <div>
                <p className="text-xs font-semibold text-[#16834A]">
                  8 Technical Vector Diagrams · Included in PDFs &amp; PPTX
                </p>
                <h2 className="mt-1 text-2xl font-bold text-[#122318]">
                  System Architecture &amp; Processing Workflows
                </h2>
              </div>
              <a
                href="/downloads/Namma_AI_System_Architecture.pdf"
                download="Namma_AI_System_Architecture.pdf"
                onClick={() => markDownloaded('arch-pdf')}
                className="inline-flex min-h-[40px] items-center gap-2 self-start whitespace-nowrap shrink-0 rounded-lg border border-[#16834A] bg-white px-4 py-2 text-xs font-semibold text-[#0F5132] transition-colors hover:bg-[#E8F5E9]"
              >
                <Download className="h-3.5 w-3.5" aria-hidden="true" />
                <span>Download Architecture PDF</span>
              </a>
            </div>

            <div className="mt-6 flex flex-wrap gap-1.5 rounded-xl border border-[#DCE7DF] bg-white p-1.5">
              {DIAGRAMS.map((d) => {
                const active = d.id === activeDiagram.id;
                return (
                  <button
                    key={d.id}
                    type="button"
                    onClick={() => setActiveDiagramId(d.id)}
                    className={`min-h-[38px] whitespace-nowrap shrink-0 rounded-lg px-3 py-1.5 text-xs font-semibold transition-colors duration-150 ${
                      active
                        ? 'bg-[#16834A] text-white'
                        : 'text-[#53695A] hover:bg-[#F7FAF5] hover:text-[#122318]'
                    }`}
                  >
                    {d.label}
                  </button>
                );
              })}
            </div>

            <div className="mt-5 rounded-xl border border-[#DCE7DF] bg-white p-5">
              <div className="flex flex-col justify-between gap-3 border-b border-[#DCE7DF] pb-4 md:flex-row md:items-center">
                <div>
                  <h3 className="text-lg font-bold text-[#0F5132]">{activeDiagram.title}</h3>
                  <p className="mt-1 text-sm text-[#475569]">{activeDiagram.summary}</p>
                </div>
                <div className="flex items-center gap-2 shrink-0">
                  <a
                    href={`/namma-assets/diagrams/${activeDiagram.id}.svg`}
                    download={`${activeDiagram.id}.svg`}
                    className="inline-flex min-h-[38px] items-center gap-1.5 whitespace-nowrap shrink-0 rounded-lg border border-[#DCE7DF] bg-[#F7FAF5] px-3 py-1.5 text-xs font-semibold text-[#0F5132] hover:bg-[#E8F5E9]"
                  >
                    <Download className="h-3.5 w-3.5" aria-hidden="true" />
                    <span>SVG</span>
                  </a>
                  <a
                    href={`/namma-assets/diagrams/${activeDiagram.id}.png`}
                    download={`${activeDiagram.id}.png`}
                    className="inline-flex min-h-[38px] items-center gap-1.5 whitespace-nowrap shrink-0 rounded-lg border border-[#DCE7DF] bg-[#F7FAF5] px-3 py-1.5 text-xs font-semibold text-[#0F5132] hover:bg-[#E8F5E9]"
                  >
                    <Download className="h-3.5 w-3.5" aria-hidden="true" />
                    <span>PNG (2x)</span>
                  </a>
                </div>
              </div>

              <div className="mt-4 overflow-hidden rounded-lg bg-white">
                <img
                  src={`/namma-assets/diagrams/${activeDiagram.id}.png`}
                  alt={activeDiagram.title}
                  referrerPolicy="no-referrer"
                  className="mx-auto w-full max-w-[1060px] object-contain"
                />
              </div>
            </div>
          </div>

          <div className="mt-6 grid grid-cols-1 gap-4 md:grid-cols-2">
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Android APK Build Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Release APK Pending
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                Debug APK (<span className="font-mono">namma-ai-debug.apk</span>, 228 MB) is built
                locally in the Flutter workspace. Signed Release APK distribution is pending upload
                to GitHub Releases or Firebase App Distribution (binaries &gt;100 MB exceed static
                repo limits).
              </p>
            </div>
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Product Demo Video Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Pending Recording
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                No Namma AI demo video file is present in the repository yet. Live app screenshots
                and the compiled Screenshots PDF are available for immediate download above.
              </p>
            </div>
          </div>
        </section>

        {/* Verified API Endpoint Explorer */}
        <section id="api" className="mx-auto max-w-[1280px] px-6 py-14">
          <div className="flex flex-col justify-between gap-4 md:flex-row md:items-end">
            <div>
              <p className="text-xs font-semibold text-[#16834A]">
                OpenAPI 3.1 Verified Contract · {PROJECT_META.backendLiveUrl}
              </p>
              <h2 className="mt-1 text-2xl font-bold text-[#122318]">
                FastAPI Endpoint Inventory ({ENDPOINTS.length} Operations)
              </h2>
            </div>
            <a
              href="/downloads/Namma_AI_API_Documentation.pdf"
              download="Namma_AI_API_Documentation.pdf"
              onClick={() => markDownloaded('api-pdf')}
              className="inline-flex min-h-[40px] items-center gap-2 self-start whitespace-nowrap shrink-0 rounded-lg border border-[#16834A] bg-white px-4 py-2 text-xs font-semibold text-[#0F5132] transition-colors hover:bg-[#E8F5E9]"
            >
              <Download className="h-3.5 w-3.5" aria-hidden="true" />
              <span>Download API PDF</span>
            </a>
          </div>

          <div className="mt-6 flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
            <div className="relative max-w-sm flex-1">
              <Search
                className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#53695A]"
                aria-hidden="true"
              />
              <input
                type="search"
                value={endpointQuery}
                onChange={(e) => setEndpointQuery(e.target.value)}
                placeholder="Filter by path, method, or router..."
                aria-label="Filter API endpoints"
                className="min-h-[40px] w-full rounded-lg border border-[#DCE7DF] bg-white py-2 pl-9 pr-3 text-sm text-[#122318] placeholder:text-[#53695A] focus:border-[#16834A] focus:outline-none"
              />
            </div>
            <div className="text-xs font-medium text-[#53695A] tabular-nums">
              Showing {filteredEndpoints.length} of {ENDPOINTS.length} operations
            </div>
          </div>

          <div className="mt-3 flex flex-wrap gap-1.5">
            {routerTags.map((tag) => (
              <button
                key={tag}
                type="button"
                onClick={() => setEndpointTagFilter(tag)}
                className={`whitespace-nowrap shrink-0 rounded-md px-2.5 py-1 text-xs font-medium transition-colors ${
                  endpointTagFilter === tag
                    ? 'bg-[#0F5132] text-white'
                    : 'bg-[#F7FAF5] text-[#53695A] hover:text-[#122318]'
                }`}
              >
                {tag === 'all' ? 'All Routers' : tag}
              </button>
            ))}
          </div>

          <div className="mt-4 overflow-x-auto rounded-xl border border-[#DCE7DF]">
            <table className="w-full border-collapse text-left text-sm">
              <thead>
                <tr className="border-b border-[#DCE7DF] bg-[#F7FAF5] text-xs font-semibold text-[#0F5132]">
                  <th className="px-4 py-3">Method</th>
                  <th className="px-4 py-3">Endpoint Path</th>
                  <th className="px-4 py-3">Summary</th>
                  <th className="px-4 py-3">Router</th>
                  <th className="px-4 py-3">Auth &amp; Schema</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#DCE7DF] bg-white text-[13px]">
                {filteredEndpoints.length === 0 ? (
                  <tr>
                    <td colSpan={5} className="px-4 py-8 text-center text-[#53695A]">
                      No endpoints match "{endpointQuery}". Clear the search filter to view all{' '}
                      {ENDPOINTS.length} verified operations.
                    </td>
                  </tr>
                ) : (
                  filteredEndpoints.map((ep) => (
                    <tr key={`${ep.method}-${ep.path}`} className="hover:bg-[#F7FAF5]">
                      <td className="px-4 py-2.5 font-mono text-xs font-bold text-[#0F5132]">
                        {ep.method}
                      </td>
                      <td className="px-4 py-2.5 font-mono text-xs text-[#122318]">{ep.path}</td>
                      <td className="px-4 py-2.5 text-[#3F5347]">{ep.summary}</td>
                      <td className="px-4 py-2.5 text-xs text-[#53695A]">{ep.tag}</td>
                      <td className="px-4 py-2.5 text-xs text-[#53695A]">
                        {ep.auth} · <span className="font-mono">{ep.schema}</span>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>

          <div className="mt-6 grid grid-cols-1 gap-4 md:grid-cols-2">
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Android APK Build Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Release APK Pending
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                Debug APK (<span className="font-mono">namma-ai-debug.apk</span>, 228 MB) is built
                locally in the Flutter workspace. Signed Release APK distribution is pending upload
                to GitHub Releases or Firebase App Distribution (binaries &gt;100 MB exceed static
                repo limits).
              </p>
            </div>
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Product Demo Video Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Pending Recording
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                No Namma AI demo video file is present in the repository yet. Live app screenshots
                and the compiled Screenshots PDF are available for immediate download above.
              </p>
            </div>
          </div>
        </section>

        {/* 30-Section Documentation Workflow */}
        <section id="workflow" className="border-t border-[#DCE7DF] bg-[#F7FAF5] py-14">
          <div className="mx-auto max-w-[1280px] px-6">
            <div className="flex flex-col justify-between gap-4 md:flex-row md:items-end">
              <div>
                <p className="text-xs font-semibold text-[#16834A]">
                  Complete 01–30 Report &amp; Workflow Structure · English &amp; தமிழ்
                </p>
                <h2 className="mt-1 text-2xl font-bold text-[#122318]">
                  30-Section Documentation Workflow
                </h2>
              </div>
              <div className="relative w-full max-w-xs">
                <Search
                  className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#53695A]"
                  aria-hidden="true"
                />
                <input
                  type="search"
                  value={workflowQuery}
                  onChange={(e) => setWorkflowQuery(e.target.value)}
                  placeholder="Search 30 sections..."
                  aria-label="Search documentation sections"
                  className="min-h-[40px] w-full rounded-lg border border-[#DCE7DF] bg-white py-2 pl-9 pr-3 text-sm text-[#122318] placeholder:text-[#53695A] focus:border-[#16834A] focus:outline-none"
                />
              </div>
            </div>

            <div className="mt-6 divide-y divide-[#DCE7DF] overflow-hidden rounded-xl border border-[#DCE7DF] bg-white">
              {filteredSections.map((sec) => {
                const isOpen = expandedSection === sec.num;
                return (
                  <div key={sec.num}>
                    <button
                      type="button"
                      onClick={() => setExpandedSection(isOpen ? null : sec.num)}
                      aria-expanded={isOpen}
                      className="flex w-full items-center justify-between gap-4 px-5 py-3.5 text-left transition-colors hover:bg-[#F7FAF5]"
                    >
                      <div className="flex flex-wrap items-baseline gap-x-3 gap-y-1">
                        <span className="font-mono text-xs font-bold text-[#16834A] tabular-nums">
                          {sec.num}
                        </span>
                        <span className="text-sm font-bold text-[#122318]">{sec.title}</span>
                        <span className="text-xs font-medium text-[#53695A]">{sec.ta}</span>
                      </div>
                      {isOpen ? (
                        <ChevronUp className="h-4 w-4 shrink-0 text-[#53695A]" aria-hidden="true" />
                      ) : (
                        <ChevronDown
                          className="h-4 w-4 shrink-0 text-[#53695A]"
                          aria-hidden="true"
                        />
                      )}
                    </button>
                    {isOpen && (
                      <div className="border-t border-[#DCE7DF] bg-[#F7FAF5] px-5 py-4">
                        <p className="text-sm leading-relaxed text-[#122318]">{sec.summary}</p>
                        <ul className="mt-3 list-disc space-y-1.5 pl-5 text-xs leading-relaxed text-[#3F5347]">
                          {sec.bullets.map((b, idx) => (
                            <li key={idx}>{b}</li>
                          ))}
                        </ul>
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          </div>

          <div className="mt-6 grid grid-cols-1 gap-4 md:grid-cols-2">
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Android APK Build Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Release APK Pending
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                Debug APK (<span className="font-mono">namma-ai-debug.apk</span>, 228 MB) is built
                locally in the Flutter workspace. Signed Release APK distribution is pending upload
                to GitHub Releases or Firebase App Distribution (binaries &gt;100 MB exceed static
                repo limits).
              </p>
            </div>
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Product Demo Video Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Pending Recording
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                No Namma AI demo video file is present in the repository yet. Live app screenshots
                and the compiled Screenshots PDF are available for immediate download above.
              </p>
            </div>
          </div>
        </section>

        {/* Source Audit & Bundled UI Assets */}
        <section id="audit" className="mx-auto max-w-[1280px] px-6 py-14">
          <div>
            <p className="text-xs font-semibold text-[#16834A]">
              Step 7 Quality Check · Implemented vs. Tested vs. Deployed vs. Pending
            </p>
            <h2 className="mt-1 text-2xl font-bold text-[#122318]">
              Source-Code Verification &amp; Gap Audit
            </h2>
          </div>

          <div className="mt-6 overflow-x-auto rounded-xl border border-[#DCE7DF]">
            <table className="w-full border-collapse text-left text-sm">
              <thead>
                <tr className="border-b border-[#DCE7DF] bg-[#F7FAF5] text-xs font-semibold text-[#0F5132]">
                  <th className="px-4 py-3">Module / Area</th>
                  <th className="px-4 py-3">Verified Status</th>
                  <th className="px-4 py-3">Evidence &amp; Pending Notes</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#DCE7DF] bg-white text-[13px]">
                {VERIFICATION_MATRIX.map((row) => {
                  const isPending =
                    row.status.includes('Pending') ||
                    row.status.includes('Stub') ||
                    row.status.includes('Not Present');
                  return (
                    <tr key={row.module} className="hover:bg-[#F7FAF5]">
                      <td className="px-4 py-3 font-semibold text-[#122318]">{row.module}</td>
                      <td
                        className={`px-4 py-3 text-xs font-bold ${
                          isPending ? 'text-[#B45309]' : 'text-[#0F5132]'
                        }`}
                      >
                        {row.status}
                      </td>
                      <td className="px-4 py-3 text-xs leading-relaxed text-[#3F5347]">
                        <div>{row.evidence}</div>
                        <div className="mt-1 text-[#53695A]">{row.notes}</div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>

          {/* Live Android App Screenshots */}
          <div className="mt-12">
            <h3 className="text-lg font-bold text-[#122318]">
              Live Android App Screenshots
            </h3>
            <p className="mt-1 text-sm text-[#53695A]">
              Actual device captures from the Flutter client build (also bundled in{' '}
              <span className="font-mono">Namma_AI_Screenshots.pdf</span>).
            </p>
            <div className="mt-5 grid grid-cols-2 gap-4 sm:grid-cols-5">
              {APP_SCREENSHOTS.map((shot) => (
                <div
                  key={shot.file}
                  className="rounded-xl border border-[#DCE7DF] bg-white p-3 text-center"
                >
                  <img
                    src={`/namma-assets/screenshots/${shot.file}`}
                    alt={`Namma AI live screenshot: ${shot.label}`}
                    referrerPolicy="no-referrer"
                    className="mx-auto h-44 w-auto rounded-lg border border-[#DCE7DF] object-cover"
                  />
                  <div className="mt-2 text-xs font-semibold text-[#0F5132]">{shot.label}</div>
                </div>
              ))}
            </div>
          </div>

          {/* Bundled Flutter Screen Backdrop Assets */}
          <div className="mt-12">
            <h3 className="text-lg font-bold text-[#122318]">
              Bundled Flutter Visual Assets (frontend-apk/assets/backgrounds/)
            </h3>
            <p className="mt-1 text-sm text-[#53695A]">
              918×1632 screen backdrop assets bundled inside the Flutter APK project.
            </p>
            <div className="mt-5 grid grid-cols-2 gap-4 sm:grid-cols-5">
              {SCREEN_ASSETS.map((asset) => (
                <div
                  key={asset.file}
                  className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-3 text-center"
                >
                  <img
                    src={`/namma-assets/backgrounds/${asset.file}`}
                    alt={`Namma AI screen asset ${asset.label}`}
                    referrerPolicy="no-referrer"
                    className="mx-auto h-44 w-auto rounded-lg border border-[#DCE7DF] object-cover"
                  />
                  <div className="mt-2 text-xs font-semibold text-[#0F5132]">{asset.label}</div>
                </div>
              ))}
            </div>
          </div>

          <div className="mt-6 grid grid-cols-1 gap-4 md:grid-cols-2">
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Android APK Build Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Release APK Pending
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                Debug APK (<span className="font-mono">namma-ai-debug.apk</span>, 228 MB) is built
                locally in the Flutter workspace. Signed Release APK distribution is pending upload
                to GitHub Releases or Firebase App Distribution (binaries &gt;100 MB exceed static
                repo limits).
              </p>
            </div>
            <div className="rounded-xl border border-[#DCE7DF] bg-[#F7FAF5] p-5">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-sm font-bold text-[#122318]">
                  Product Demo Video Status
                </h3>
                <span className="rounded-md bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-bold text-[#B45309]">
                  Pending Recording
                </span>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-[#3F5347]">
                No Namma AI demo video file is present in the repository yet. Live app screenshots
                and the compiled Screenshots PDF are available for immediate download above.
              </p>
            </div>
          </div>
        </section>
      </main>

      <footer className="border-t border-[#DCE7DF] bg-[#F7FAF5]">
        <div className="mx-auto flex max-w-[1280px] flex-col items-start justify-between gap-4 px-6 py-6 text-xs text-[#53695A] sm:flex-row sm:items-center">
          <div>
            Namma AI Documentation Suite · Package{' '}
            <span className="font-mono">{PROJECT_META.frontendPkg}</span> · FastAPI v
            {PROJECT_META.backendVersion}
          </div>
          <div className="flex items-center gap-4">
            <a
              href="/downloads/Namma_AI_Documentation_PDFs.zip"
              download="Namma_AI_Documentation_PDFs.zip"
              className="font-semibold text-[#0F5132] hover:underline"
            >
              PDF Bundle (ZIP)
            </a>
            <span aria-hidden="true">·</span>
            <a
              href="/downloads/Namma_AI_Complete_Handover_Kit.zip"
              download="Namma_AI_Complete_Handover_Kit.zip"
              className="font-semibold text-[#0F5132] hover:underline"
            >
              Full Kit (ZIP)
            </a>
          </div>
        </div>
      </footer>
    </div>
  );
}
