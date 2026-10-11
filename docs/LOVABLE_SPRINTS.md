# DPG OS — THREE COMPLETE LOVABLE SPRINT PROMPTS
Updated: 2026-10-11. This **replaces all prior eight-prompt/credit-allocation plans**. Use **exactly three high-quality Lovable sprint instructions**. Credits consumed are determined by Lovable; **do not assume or impose any per-feature budget**. With the currently available 100 credits, complete as much of each sprint as possible in order and make accurate checkpoint reports.

DPG is tenant zero for reusable contractor SaaS. Codex operates from the **single** `docs/CODEX_MASTER_BUILD.md` package on separate backend branches. Lovable owns the customer-facing UI for these three sprints. Avoid simultaneous edits to the same files and never alter published Lovable Git history.

**Copy/paste one entire sprint section at a time into Lovable.** Every sprint below repeats shared requirements and can be used independently. Each includes internal work packages rather than requiring separate prompts. A single sprint can reasonably require multiple Lovable edits; follow progress and current credit count rather than predicting consumption.

---

## SPRINT 1 — COMMAND CENTERS, CRM & STAFF WORKSPACES
**LOVABLE INSTRUCTION: implement this comprehensive sprint against the EXISTING connected repository.**

### Shared requirements — apply throughout this sprint
You are editing the EXISTING `nexgenbuilder/dpgoutdoorliving` React 19/TypeScript/TanStack Router/TanStack Query/Tailwind/Supabase app, not building a new site. Inspect repository architecture and relevant modules first. Respect `AGENTS.md`, `roadmap.md`, `docs/DPG_PRODUCT_ARCHITECTURE.md`, existing route conventions, component styling, database contracts and role permissions.
- White/charcoal/black/orange DPG design language, premium outdoor-living presentation; never produce generic SaaS template UI, unnecessary clutter, decorative fake graphs, mock backend, placeholders labeled working, or unreachable actions.
- Existing estimate math, captured rates, margins, revision snapshots, project original budgets/change orders, DB migrations/RLS/permissions and branded proposal customer-safe whitelist are **protected**. Do not edit these or `src/lib/estimating/*` without explicit engineering approval. Do not alter `drizzle/migrations`, `supabase/migrations`, `src/integrations/supabase`, `src/lib/os-permissions.ts` or authorization calls. Existing source of truth always wins.
- Reuse real Supabase data via current hooks and TanStack Query. Do not invent data/columns/relationships/RPCs. When missing, design a typed UI integration seam and an honest disabled/unconfigured state; report what backend contract is needed. Ask no confirmations except when genuinely blocked; use reasonable UI defaults.
- Responsive mobile/tablet/desktop; accessible keyboard navigation, labels/focus, loading/empty/error/retry states, usable long forms, status banners and role-restricted actions. No icon-only ambiguous actions.
- Change **only** the specified pages/components and necessary new presentation-only components. List changed files, any unresolved backend dependencies, test/build results, screenshots or responsive test details. Avoid changing shared navigation or global CSS unless indispensable.
- Work incrementally, preserving customer data, existing websites, journal, logos, service pages and routes. No DPG University: client removed it.
- Do not add real network side-effects or make financial actions via client-only simulations. All external sending and approval execution will be provided by server-side engineering with explicit confirmations.
- Before finishing: run available typecheck/build/tests or say what wasn't run, verify links/actions and mobile/desktop. Do not claim success without verification.
- Lovable is working on the connected repo; developer/Codex work is on independent branches. Avoid history rewrites and unnecessary conflicts.
- This is **resellable software**: prefer reusable, company-theme-driven components, no product labels hardcoded as architectural names, while showing DPG branding for tenant zero.



### Scope and execution
Follow this exact work order, inspecting existing functionality and implementing incrementally with working checkpoints. Do not recreate the application. Continue through all assigned packages while safe and credits remain; stop with accurate partial completion instead of faking features.

### Package 1.1 — Sales Representative Command Center
**Goal:** Make the sales rep's daily experience action-oriented and mobile-ready. Minimize clicks from lead discovery to next customer engagement.
**Inspect:** `src/components/os/role-workspaces.tsx`, `src/routes/_authenticated/os.index.tsx`, `src/routes/_authenticated/os.leads.index.tsx`, `src/routes/_authenticated/os.leads.$id.tsx`, `src/routes/_authenticated/os.opportunities.index.tsx`, `src/routes/_authenticated/os.tasks.tsx`, `src/lib/os-nav.ts`, `src/components/os/os-ui.tsx`, `src/lib/os-session.ts`.
**UX/layout:** Desktop: greeting + contextual one-line priority summary; first viewport shows concise action queue and KPI strip, not an enormous hero image. Left primary column "Next actions" and "My leads"; secondary right column upcoming tasks and recently touched opportunities. Mobile: single-column with sticky useful filters, tap-to-call/tap-to-email (only when valid data), no horizontally truncated records. "My leads", "Unassigned" (permission permitting), "Awaiting my follow-up", "Proposal needs attention", "Upcoming appointments" logical filter chips. Each item displays customer, project/location if available, age/status, assigned owner, due date and one labeled primary action. Opportunity cards show stage, amount if authorized, last activity and related estimate/proposal when available.
**Visual requirements:** Sophisticated spacing and hierarchy, compact tables with card fallback on mobile, honest KPI definitions: assigned new leads, due follow-ups, overdue tasks, current open opportunities. Use existing status colors and orange sparingly to signify actionable priority, not every card. A clean activity timeline on detail pages where existing data supports it.
**Interaction:** Navigate to lead detail, edit allowed lead fields using existing supported mutations, open customer phone/email, open task or opportunity, new task using existing app pathway, retry failed reads. Avoid fake "Book meeting", "Send email", "Generate AI" buttons until backend exists; unconnected features labeled Coming soon or disabled. Enforce role-specific displays (sales_rep/business_development) and preserve owner/PM routes.
**Data:** Derive "due" from persisted due_at, not guessed; avoid sorting that hides overdue leads; distinguish unavailable last-contact data from "never". Do not display projected margin or vendor rates to sales roles.
**Deliverables:** Applied targeted UI changes; concise files list; every visible action verified; screenshots at desktop ~1440, tablet ~768, mobile ~390 if preview permits; no financial logic changes.
**Acceptance:** Rep can find and contact top overdue lead in <=2 navigation steps, can find his lead list and current opportunity list without confusion, real empty/error states work, no horizontal scrolling of primary actions on phone.

### Package 1.2 — Owner Executive Command Center
**Goal:** A premium operational dashboard emphasizing alerts, actionable decisions and verifiable metrics, not a wall of charts.
**Inspect:** `src/routes/_authenticated/os.index.tsx`, `src/components/os/role-workspaces.tsx`, `src/routes/_authenticated/os.reports.tsx`, `src/routes/_authenticated/os.financials.tsx`, `src/components/os/project-budget.tsx`, `src/lib/change-orders.ts`, `src/lib/os-session.ts`.
**UX:** Top "Needs your attention" ranked list: overdue proposals, old/unassigned leads, overdue tasks, high-risk projects, unpaid/overdue invoices, pending change-order approvals using EXISTING data. Show date range and timestamp for metrics where available. KPI cards: active pipeline, won/awarded contracts, active projects, receivables, and approved-project forecast margin only from allowed deterministic helpers. Pipeline stage and lead source graphs are secondary below action area. Include "Team/Rep activity" only where persisted data supports it; don't fabricate conversion rates. Project portfolio table: job, stage, original/current contract, budget exception, owner, last update; don't invent duration.
**Design:** Executive-grade white/charcoal/black with warm orange action emphasis; responsive; spacious but dense enough for daily work. Clear terms "Collected", "Invoiced", "Outstanding" with verified definitions and date scope. No double-counting invoice payments or mixing project lifetime values with selected-period revenue.
**Interactions:** All metric/detail cards deep-link to corresponding existing route; filter panels by supported values; optimistic UI only for safe existing actions; clear refresh/errors.
**Constraints:** Do NOT touch financial calculation helpers, invoices/payment logic, database, budgets or source tables. If analytics math is questionable, flag it for backend instead of changing formulas in dashboard components.
**Deliverables:** Focused owner presentation refresh, unchanged rep/estimator flows, usable mobile layout.
**Acceptance:** Every KPI traceable to real current data; clicking a risk opens relevant record, true zero vs query failure visibly different, unauthorized users never see executive values.

### Package 1.3 — Project Manager / Field Workspace
**Goal:** Jobsite-first project command screen with excellent phone UX.
**Inspect:** `src/components/os/role-workspaces.tsx`, `src/routes/_authenticated/os.projects.$id.tsx`, `src/routes/_authenticated/os.projects.index.tsx`, `src/components/os/{project-budget,project-materials,project-change-orders,project-status,project-reconciliation}.tsx`, `src/routes/_authenticated/os.tasks.tsx`.
**UX:** "My jobs" by urgency, on-hold/missing materials flags, due tasks, project progress/status, updates/activity. Project detail segmented sections: Overview, Scope/Budget (authorized), Materials, Tasks, Change Orders, Site Media (integration shell only), Activity. Tappable quick actions: existing permitted status update, material progress, task open/close, change-order view. Save drafts and errors clearly. Field-only users cannot access estimating margins or owner financials.
**Mobile:** 390px good: readable progress chips, collapsible content, large touch targets, no unscrollable dialogs, offline/unavailable state clear (do NOT promise offline sync).
**Integrity:** Current/original project budget never edited from generic UI; existing approval and audit flows retained. Never calculate actual expense from material allocation.
**Acceptance:** PM finds project's latest status and outstanding materials rapidly; change order approval still requires evidence and permissions; no deprecated inventory menu reintroduced.

### Work package 1D — Estimator and accounting workspaces (additional required scope)
**Inspect:** `src/components/os/role-workspaces.tsx`, `src/routes/_authenticated/os.estimating.index.tsx`, `os.estimating.$id.tsx`, `os.financials.tsx`, `os.reports.tsx`, `src/lib/os-nav.ts`.
**Estimator:** A clear estimating work queue with draft, in-review, approved and sent versions where statuses exist; estimate search, property/customer, missing-cost-input warnings using supported data, assigned tasks, approval and revision history, direct link to actual proposal preview. Make the long bid workspace understandable using clearer sections and labels, but do not rewrite calculations or version locks.
**Accounting:** Outstanding/overdue invoices, payments, expenses, attention items, record links, accounting tasks and ledger exceptions from available persisted data. Surface date windows clearly and maintain canonical financial helper calculations. Do not fabricate statements or cash balances. When metrics unavailable, show reliable empty/error states or a backend requirement.
**Acceptance:** Staff with estimator/accounting roles see relevant records and allowed actions only. Sales and field cannot obtain restricted costs by navigating directly to internal routes.

### Sprint 1 internal execution order and stop condition
1. Sales representative daily workspace and lead/pipeline usability.
2. Owner executive dashboard and action queues.
3. Estimator + accounting workspaces.
4. PM/field mobile project workflows.
5. Shared navigation/CRM consistency and responsive fixes needed by the above.
After each step inspect the diff and preserve a passing build. **Stop with an exact checkpoint rather than building fake placeholders if credits/context run out.** Do not begin Sprint 2 automatically.


### Required wrap-up for this sprint
Report (1) what actually works end-to-end, (2) exact files touched, (3) reused real backend services, (4) missing backend contracts for Codex, (5) screenshots or viewport test outcomes (mobile/tablet/desktop), (6) typecheck, tests, build and lint results, (7) permission/financial/history regressions checked, (8) actual credit usage if visible and what's left unfinished. If incomplete, provide exact next instruction within THIS sprint, not a claim the entire sprint was done.

---

## SPRINT 2 — PREMIUM PROPOSALS, EMAIL & MEDIA STUDIO
**LOVABLE INSTRUCTION: implement this comprehensive sprint against the EXISTING connected repository.**

### Shared requirements — apply throughout this sprint
You are editing the EXISTING `nexgenbuilder/dpgoutdoorliving` React 19/TypeScript/TanStack Router/TanStack Query/Tailwind/Supabase app, not building a new site. Inspect repository architecture and relevant modules first. Respect `AGENTS.md`, `roadmap.md`, `docs/DPG_PRODUCT_ARCHITECTURE.md`, existing route conventions, component styling, database contracts and role permissions.
- White/charcoal/black/orange DPG design language, premium outdoor-living presentation; never produce generic SaaS template UI, unnecessary clutter, decorative fake graphs, mock backend, placeholders labeled working, or unreachable actions.
- Existing estimate math, captured rates, margins, revision snapshots, project original budgets/change orders, DB migrations/RLS/permissions and branded proposal customer-safe whitelist are **protected**. Do not edit these or `src/lib/estimating/*` without explicit engineering approval. Do not alter `drizzle/migrations`, `supabase/migrations`, `src/integrations/supabase`, `src/lib/os-permissions.ts` or authorization calls. Existing source of truth always wins.
- Reuse real Supabase data via current hooks and TanStack Query. Do not invent data/columns/relationships/RPCs. When missing, design a typed UI integration seam and an honest disabled/unconfigured state; report what backend contract is needed. Ask no confirmations except when genuinely blocked; use reasonable UI defaults.
- Responsive mobile/tablet/desktop; accessible keyboard navigation, labels/focus, loading/empty/error/retry states, usable long forms, status banners and role-restricted actions. No icon-only ambiguous actions.
- Change **only** the specified pages/components and necessary new presentation-only components. List changed files, any unresolved backend dependencies, test/build results, screenshots or responsive test details. Avoid changing shared navigation or global CSS unless indispensable.
- Work incrementally, preserving customer data, existing websites, journal, logos, service pages and routes. No DPG University: client removed it.
- Do not add real network side-effects or make financial actions via client-only simulations. All external sending and approval execution will be provided by server-side engineering with explicit confirmations.
- Before finishing: run available typecheck/build/tests or say what wasn't run, verify links/actions and mobile/desktop. Do not claim success without verification.
- Lovable is working on the connected repo; developer/Codex work is on independent branches. Avoid history rewrites and unnecessary conflicts.
- This is **resellable software**: prefer reusable, company-theme-driven components, no product labels hardcoded as architectural names, while showing DPG branding for tenant zero.



### Scope and execution
Follow this exact work order, inspecting existing functionality and implementing incrementally with working checkpoints. Do not recreate the application. Continue through all assigned packages while safe and credits remain; stop with accurate partial completion instead of faking features.

### Package 2.1 — Proposal Studio Interface
**Goal:** A beautifully usable proposal workspace which can eventually be driven through AI chat/voice. **Only visual editing and existing authorized persistence**; backend PDF/email/AI integration are separate Codex work.
**Inspect:** `src/routes/_authenticated/os.estimating.$id.tsx` (large; avoid indiscriminate refactor), `src/routes/_authenticated/os.proposal.$versionId.tsx`, `src/components/os/estimate-version-history.tsx`, `src/components/os/proposal-branding-settings.tsx`, `src/lib/estimating/{data,proposal,types}.ts`, `src/components/os/os-form.tsx`.
**Layout:** Desktop split panels: (left) structured scope/line-items/options/assumptions editor or links to existing Bid Development components; (right) customer-safe document preview with realistic pagination and DPG image header. Top band shows customer, property, estimate code, selected version, version status, workflow stage. Narrow screens stack editor then preview with switcher. Sticky action bar: Save draft (where existing action supported), Review missing fields, Preview, Print (current functionality), "Generate PDF" and "Email proposal" visibly **Unavailable until backend connected**, not fake active actions.
**Details:** Tabs for Scope & Work, Packages / Add-ons, Materials (client-safe), Project timeline (only known values), Payment terms, Exclusions, Media, Branding. Existing source fields only; for unsupported section customization show honest design shell with integration dependency. Proposal preview uses only `buildProposal` output and existing branding snapshot, including logo, correct customer name/address, selected options, allowances and terms. Absolutely no internal labor rates, purchase cost, projected margin, markups, vendors, factors in customer view. Add compact internal review-only financial sidebar only if role authorization and existing inputs allow; never serialize those values into public proposal preview.
**Voice readiness:** A visible small "Draft with AI" entry point, disabled and labeled integration pending; reserved area for transcript and structured proposed edits with before/after, accept/reject, never treat AI transcript as actual approved changes.
**History:** Locked approval states not editable; guide user to create revision through existing RPC. Old versions remain accessible.
**Branding:** DPG logo, orange rule, white typography, editorial project photo only when approved media exists; do not insert external stock pictures into a customer's proposal as evidence of their project.
**Deliverables:** Premium editor/presentation UX; avoid changes to calc or proposal whitelist modules; identify missing versioned document, send API, media mapping.
**Acceptance:** Existing draft scope edits and versions still work; approved versions can't be silently modified; preview doesn't leak costs; all unconnected final actions honestly disabled; mobile editor usable.

### Package 2.2 — Communications and Proposal Email Composer
**Goal:** Make email sending feel native to the CRM, ready for the secure server-side provider implementation.
**Inspect:** `src/routes/_authenticated/os.communications.tsx`, `src/routes/_authenticated/os.proposal.$versionId.tsx`, `src/routes/_authenticated/os.contacts.$id.tsx`, `src/routes/_authenticated/os.opportunities.$id.tsx`, `src/routes/_authenticated/os.admin.tsx`.
**UX:** CRM communication timeline with email/call/SMS/notes tabs, clear direction/status/date, related record link when available. Proposal email composer: To (from linked contact when verified), optional CC, subject, body, attached approved-version PDF preview, sender identity and Send review summary. Draft template choices and editable text. Separate "Save note" from "Send email". Show explicit email provider connection state. If server API isn't ready, "Send" disabled with visible explanation, not fake logged "sent" event.
**Delivery:** Once Codex supplies a typed send endpoint, use mutation with disabled duplicate clicks, in-flight spinner, provider status, error/retry, recorded message ID, confirmation; no direct SMTP/client secrets.
**Privacy:** Render customer addresses to permitted roles only, no unapproved marketing automation, no made-up opened/read statuses. Prefer keyboard accessible form with email input validation.
**Acceptance:** Logging note still works, prior communication history intact, draft template works, sending remains unavailable until real provider configured.

### Package 2.3 — Project Media Studio UI
**Goal:** Transform website-media manager into a cross-project, reuse-oriented media studio without disturbing current public website placements.
**Inspect:** `src/routes/_authenticated/os.media.tsx`, `src/components/os/media-picker.tsx`, `src/lib/media-upload.ts`, `src/lib/site-media-definitions.ts`, `src/routes/_authenticated/os.blog.$id.tsx`, `src/routes/_authenticated/os.projects.$id.tsx`.
**UX:** Library/Projects/Website/Used in Content views with responsive grid/list, per-project collections, search, visual thumbnails, type filters, file details, tags, alt text, caption, captured-on date if available, usage locations. Multi-select design for future bulk operations; drag-drop UI only where existing upload can actually support file handling. Reusable asset picker panel for proposals, website and blog; prevent unsupported associations without backend.
**Critical current issue:** Existing archive implementation marks media archived and physically deletes its storage object. Do NOT reuse this behavior for project-shared media. Replace "Archive" action with a clearly disabled state for shared use until Codex delivers safe deletion/reference semantics; DO NOT independently introduce destructive deletes or change public media paths. Preserve current website placement functionality.
**Data contracts:** Don't add fictitious media.project_id columns or tables. Build presentational components with explicit proposed contracts for assets, media_project_links, media_usage_links, tags, thumbnails, private urls/signed download. Maintain website public media separately from private customer project photos.
**Visuals:** Large thumbnails and usable preview, metadata side panel, image/video icons, file-level activity, Empty states guiding first upload. Show real image dimensions/size only when metadata exists.
**Acceptance:** Existing website/blog library still operational and image placement unchanged; no data-loss actions; project views show integration-pending state where association service is missing.

### Sprint 2 internal execution order and stop condition
1. Proposal Studio editor, customer-safe branded preview, version navigation and approval state UX.
2. Email composer and communications timeline, with honest send integration availability.
3. Media Studio and project-facing asset selector, retaining existing website media placements.
4. Wire only Codex APIs that are actually present and tested; document precise DTOs/disabled features for those that aren't.
Preserve the existing `window.print` option until the server-side canonical PDF service is connected. **Do not claim PDF persistence or email delivery until provider-backed integration works.** Do not begin Sprint 3 automatically.


### Required wrap-up for this sprint
Report (1) what actually works end-to-end, (2) exact files touched, (3) reused real backend services, (4) missing backend contracts for Codex, (5) screenshots or viewport test outcomes (mobile/tablet/desktop), (6) typecheck, tests, build and lint results, (7) permission/financial/history regressions checked, (8) actual credit usage if visible and what's left unfinished. If incomplete, provide exact next instruction within THIS sprint, not a claim the entire sprint was done.

---

## SPRINT 3 — DPG INTELLIGENCE, VOICE, AUTOMATIONS & RELEASE POLISH
**LOVABLE INSTRUCTION: implement this comprehensive sprint against the EXISTING connected repository.**

### Shared requirements — apply throughout this sprint
You are editing the EXISTING `nexgenbuilder/dpgoutdoorliving` React 19/TypeScript/TanStack Router/TanStack Query/Tailwind/Supabase app, not building a new site. Inspect repository architecture and relevant modules first. Respect `AGENTS.md`, `roadmap.md`, `docs/DPG_PRODUCT_ARCHITECTURE.md`, existing route conventions, component styling, database contracts and role permissions.
- White/charcoal/black/orange DPG design language, premium outdoor-living presentation; never produce generic SaaS template UI, unnecessary clutter, decorative fake graphs, mock backend, placeholders labeled working, or unreachable actions.
- Existing estimate math, captured rates, margins, revision snapshots, project original budgets/change orders, DB migrations/RLS/permissions and branded proposal customer-safe whitelist are **protected**. Do not edit these or `src/lib/estimating/*` without explicit engineering approval. Do not alter `drizzle/migrations`, `supabase/migrations`, `src/integrations/supabase`, `src/lib/os-permissions.ts` or authorization calls. Existing source of truth always wins.
- Reuse real Supabase data via current hooks and TanStack Query. Do not invent data/columns/relationships/RPCs. When missing, design a typed UI integration seam and an honest disabled/unconfigured state; report what backend contract is needed. Ask no confirmations except when genuinely blocked; use reasonable UI defaults.
- Responsive mobile/tablet/desktop; accessible keyboard navigation, labels/focus, loading/empty/error/retry states, usable long forms, status banners and role-restricted actions. No icon-only ambiguous actions.
- Change **only** the specified pages/components and necessary new presentation-only components. List changed files, any unresolved backend dependencies, test/build results, screenshots or responsive test details. Avoid changing shared navigation or global CSS unless indispensable.
- Work incrementally, preserving customer data, existing websites, journal, logos, service pages and routes. No DPG University: client removed it.
- Do not add real network side-effects or make financial actions via client-only simulations. All external sending and approval execution will be provided by server-side engineering with explicit confirmations.
- Before finishing: run available typecheck/build/tests or say what wasn't run, verify links/actions and mobile/desktop. Do not claim success without verification.
- Lovable is working on the connected repo; developer/Codex work is on independent branches. Avoid history rewrites and unnecessary conflicts.
- This is **resellable software**: prefer reusable, company-theme-driven components, no product labels hardcoded as architectural names, while showing DPG branding for tenant zero.



### Scope and execution
Follow this exact work order, inspecting existing functionality and implementing incrementally with working checkpoints. Do not recreate the application. Continue through all assigned packages while safe and credits remain; stop with accurate partial completion instead of faking features.

### Package 3.1 — DPG Intelligence Chat + Voice UI Shell
**Goal:** Premium ChatGPT-like interaction surface ready for secure AI backend; no model calls or secrets in browser.
**Inspect:** `src/routes/_authenticated/os.ask.tsx`, `src/components/os/os-shell.tsx`, `src/lib/os-nav.ts`, `src/routes/_authenticated/os.admin.tsx`.
**UI:** Conversation list with timestamps when persisted, new conversation, main chat pane with user/assistant/system messages, text composer, contextual record chip (lead/project/estimate) and explicit role visibility; compact desktop sidebar and mobile drawer. A microphone entry point, clear disconnected/permission states, space for streaming transcript, speaking/muted/connecting badges, interrupt control and audio permission error UI. No fake live waveform or fake answers presented as successful.
**Tool approval cards:** Proposed read results include source-record link. Proposed writes show exact before/after changes and action name with Approve/Reject, but do not execute without actual server contract. Provide status/error states for expired approval, permission denied, stale revision and provider disconnected.
**Tenant configuration:** Provider connection status read-only initially; configuration remains admin-only and server-backed later.
**Constraints:** No direct calls to AI vendor from client, no client-side API keys, no arbitrary SQL, no persistence pretending to be secure. If server contracts unavailable, UI must continue honestly in demo/unconfigured state with disabled submit and explanation.
**Acceptance:** Accessible text/chat layout, voice controls safely disabled until handshake exists, no fake success, works on mobile, no unapproved data writes.

### Package 3.2 — Mobile / UX Release Pass
**Goal:** Production-level usability and consistency across ALL released authenticated OS workflows after preceding PRs merge.
**Inspect:** `src/components/os/{os-shell,os-ui,os-form}.tsx`, role workspaces, leads/opportunities, estimate/detail, proposal, projects, financials, media, tasks, admin.
**Audit targets:** Mobile 360/390/430 widths; tablet 768; desktop 1280/1440. Full navigation, scroll/overflow, dialogs, tables, forms, autofocus/keyboard/focus states, sticky headers, long customer/property names, date/time and financial number formatting, loading/error/empty feedback.
**Action:** Fix cross-page user experience issues only; preserve service/business logic, authenticated routes, financial calculations, role restrictions and SEO/public pages. If a shared component fix touches >3 feature areas, document expected impacts.
**Check:** Keyboard tab focus, screen reader labels on controls, button names, text contrast, touch targets, forms on software keyboard, print CSS for proposals. Avoid broad prettier reformat or theme resets.
**Acceptance:** No unusable edit dialog on phone, menus usable, primary tasks completable within normal mobile viewport, release flow smoke tests pass or noted blockers.

### Work package 3C — Automation Center + integration administration (additional required scope)
**Inspect:** `src/routes/_authenticated/os.admin.tsx`, `os.notifications.tsx`, `os.communications.tsx`, `src/lib/os-nav.ts` and the latest Codex contract `docs/contracts/LOVABLE_INTEGRATION.md`.
**Experience:** Add a polished admin-only Automation Center entry only if safe to route, listing workflow name, business purpose, enabled/disabled, connected provider, trigger, last run, last outcome, next scheduled check if genuinely known, pending approval count, failed runs and error details. Use real Codex/n8n backend statuses once available. If absent, a transparent empty "Automation service not configured" state and documented integration boundary—no fake runs.
**Per-company integrations:** Admin connections for AI provider BYOK (configured/unconfigured/health, supported model selection supplied by server), transactional email, SMS/WhatsApp and future telephone, calendar and n8n. Do not collect raw API keys in client-side local storage, log or Supabase public tables. Provide status and secure handoff to a server-backed setup flow only when one exists. Show what each integration enables; prevent activating a workflow with missing permissions/provider.
**Approvals/visibility:** Pending agent action review queue with before/after diff, actor/record, approve or reject only through verified backend action endpoints; workflow error/retry logs, failed event and reason; no client-authored success state.
**Roles:** Owner/admin can manage integrations; sales/PM view only relevant execution results/actions if authorized. No direct database writes that bypass server authorization.
**Acceptance:** In disconnected state everything is truthful; after real Codex backend is connected, status reflects actual integrations and past executions, admin-only controls obey server authorization; no permanent API key exposed.

### Sprint 3 internal execution order and stop condition
1. ChatGPT-style text chat and contextual record assistant with appropriate permissions.
2. Two-way realtime voice controls and draft approval review **only once Codex API contracts are ready**.
3. Automation Center and integration settings connected to actual server-backed status.
4. Cross-workspace mobile, responsiveness, accessibility and release smoke pass.
If backend is absent, create the most useful production-safe UI and type contracts; clearly disable unavailable functions. **Stop at a verified checkpoint**; no fabricated voice session or automation execution.


### Required wrap-up for this sprint
Report (1) what actually works end-to-end, (2) exact files touched, (3) reused real backend services, (4) missing backend contracts for Codex, (5) screenshots or viewport test outcomes (mobile/tablet/desktop), (6) typecheck, tests, build and lint results, (7) permission/financial/history regressions checked, (8) actual credit usage if visible and what's left unfinished. If incomplete, provide exact next instruction within THIS sprint, not a claim the entire sprint was done.

---

## Standard Lovable response format (require after every prompt)
1. What you actually changed (screens/components, behavior, exact files).
2. Which existing services and fields were reused.
3. Which features work end to end and how verified.
4. Which UI parts are pending Codex backend contracts and deliberately disabled.
5. Which tests/build/lint/preview checks ran and results; what could not be tested.
6. Any permissions/financial/brand risks and blockers.
7. Browser screenshots or manual responsive review at 390, 768, 1440 where possible.
8. Actual credits used if the platform reports them, and whether the sprint was stopped because credits ran out.

## Branch discipline
Lovable may be synchronized to main; do not mix simultaneous manual edits to its exact file paths. Integrate one bounded change, verify CI, then start the next. Codex owns backend/services/migrations in its own branches; reconcile before updating shared screens. Do not force push connected history.
