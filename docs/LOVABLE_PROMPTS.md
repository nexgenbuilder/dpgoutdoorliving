# DPG OS — Lovable Build Briefs (100-Credit Plan)
Date: 2026-10-11. Product: reusable construction/outdoor-living OS. DPG Outdoor Living = first customer/tenant zero.

## DO NOT SKIP: Instructions to prepend to EVERY Lovable prompt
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

## Budget sequence
All allocations are **credit ceilings**, NOT guaranteed costs:
1. Sales rep workspace: 12
2. Owner workspace: 10
3. Proposal Studio UI: 16
4. PM/field workspace: 9
5. Project Media Studio: 11
6. Communications composer: 7
7. Mobile/reliability pass: 9
8. AI chat and voice UI shell: 6
Reserve: 20.
Start with #1, inspect diff, then #2; do not spend the rest until accepted. Lovable credit charging is variable. **Keep 20 unused** for repairs. Estimator/accounting screens may be incorporated into phase 2 or reviewed separately later.

---

## LOVABLE PROMPT 01 — Sales Representative Command Center (ceiling 12 credits)
**Goal:** Make the sales rep's daily experience action-oriented and mobile-ready. Minimize clicks from lead discovery to next customer engagement.
**Inspect:** `src/components/os/role-workspaces.tsx`, `src/routes/_authenticated/os.index.tsx`, `src/routes/_authenticated/os.leads.index.tsx`, `src/routes/_authenticated/os.leads.$id.tsx`, `src/routes/_authenticated/os.opportunities.index.tsx`, `src/routes/_authenticated/os.tasks.tsx`, `src/lib/os-nav.ts`, `src/components/os/os-ui.tsx`, `src/lib/os-session.ts`.
**UX/layout:** Desktop: greeting + contextual one-line priority summary; first viewport shows concise action queue and KPI strip, not an enormous hero image. Left primary column "Next actions" and "My leads"; secondary right column upcoming tasks and recently touched opportunities. Mobile: single-column with sticky useful filters, tap-to-call/tap-to-email (only when valid data), no horizontally truncated records. "My leads", "Unassigned" (permission permitting), "Awaiting my follow-up", "Proposal needs attention", "Upcoming appointments" logical filter chips. Each item displays customer, project/location if available, age/status, assigned owner, due date and one labeled primary action. Opportunity cards show stage, amount if authorized, last activity and related estimate/proposal when available.
**Visual requirements:** Sophisticated spacing and hierarchy, compact tables with card fallback on mobile, honest KPI definitions: assigned new leads, due follow-ups, overdue tasks, current open opportunities. Use existing status colors and orange sparingly to signify actionable priority, not every card. A clean activity timeline on detail pages where existing data supports it.
**Interaction:** Navigate to lead detail, edit allowed lead fields using existing supported mutations, open customer phone/email, open task or opportunity, new task using existing app pathway, retry failed reads. Avoid fake "Book meeting", "Send email", "Generate AI" buttons until backend exists; unconnected features labeled Coming soon or disabled. Enforce role-specific displays (sales_rep/business_development) and preserve owner/PM routes.
**Data:** Derive "due" from persisted due_at, not guessed; avoid sorting that hides overdue leads; distinguish unavailable last-contact data from "never". Do not display projected margin or vendor rates to sales roles.
**Deliverables:** Applied targeted UI changes; concise files list; every visible action verified; screenshots at desktop ~1440, tablet ~768, mobile ~390 if preview permits; no financial logic changes.
**Acceptance:** Rep can find and contact top overdue lead in <=2 navigation steps, can find his lead list and current opportunity list without confusion, real empty/error states work, no horizontal scrolling of primary actions on phone.

---

## LOVABLE PROMPT 02 — Owner Executive Command Center (ceiling 10)
**Goal:** A premium operational dashboard emphasizing alerts, actionable decisions and verifiable metrics, not a wall of charts.
**Inspect:** `src/routes/_authenticated/os.index.tsx`, `src/components/os/role-workspaces.tsx`, `src/routes/_authenticated/os.reports.tsx`, `src/routes/_authenticated/os.financials.tsx`, `src/components/os/project-budget.tsx`, `src/lib/change-orders.ts`, `src/lib/os-session.ts`.
**UX:** Top "Needs your attention" ranked list: overdue proposals, old/unassigned leads, overdue tasks, high-risk projects, unpaid/overdue invoices, pending change-order approvals using EXISTING data. Show date range and timestamp for metrics where available. KPI cards: active pipeline, won/awarded contracts, active projects, receivables, and approved-project forecast margin only from allowed deterministic helpers. Pipeline stage and lead source graphs are secondary below action area. Include "Team/Rep activity" only where persisted data supports it; don't fabricate conversion rates. Project portfolio table: job, stage, original/current contract, budget exception, owner, last update; don't invent duration.
**Design:** Executive-grade white/charcoal/black with warm orange action emphasis; responsive; spacious but dense enough for daily work. Clear terms "Collected", "Invoiced", "Outstanding" with verified definitions and date scope. No double-counting invoice payments or mixing project lifetime values with selected-period revenue.
**Interactions:** All metric/detail cards deep-link to corresponding existing route; filter panels by supported values; optimistic UI only for safe existing actions; clear refresh/errors.
**Constraints:** Do NOT touch financial calculation helpers, invoices/payment logic, database, budgets or source tables. If analytics math is questionable, flag it for backend instead of changing formulas in dashboard components.
**Deliverables:** Focused owner presentation refresh, unchanged rep/estimator flows, usable mobile layout.
**Acceptance:** Every KPI traceable to real current data; clicking a risk opens relevant record, true zero vs query failure visibly different, unauthorized users never see executive values.

---

## LOVABLE PROMPT 03 — Proposal Studio Interface (ceiling 16)
**Goal:** A beautifully usable proposal workspace which can eventually be driven through AI chat/voice. **Only visual editing and existing authorized persistence**; backend PDF/email/AI integration are separate Codex work.
**Inspect:** `src/routes/_authenticated/os.estimating.$id.tsx` (large; avoid indiscriminate refactor), `src/routes/_authenticated/os.proposal.$versionId.tsx`, `src/components/os/estimate-version-history.tsx`, `src/components/os/proposal-branding-settings.tsx`, `src/lib/estimating/{data,proposal,types}.ts`, `src/components/os/os-form.tsx`.
**Layout:** Desktop split panels: (left) structured scope/line-items/options/assumptions editor or links to existing Bid Development components; (right) customer-safe document preview with realistic pagination and DPG image header. Top band shows customer, property, estimate code, selected version, version status, workflow stage. Narrow screens stack editor then preview with switcher. Sticky action bar: Save draft (where existing action supported), Review missing fields, Preview, Print (current functionality), "Generate PDF" and "Email proposal" visibly **Unavailable until backend connected**, not fake active actions.
**Details:** Tabs for Scope & Work, Packages / Add-ons, Materials (client-safe), Project timeline (only known values), Payment terms, Exclusions, Media, Branding. Existing source fields only; for unsupported section customization show honest design shell with integration dependency. Proposal preview uses only `buildProposal` output and existing branding snapshot, including logo, correct customer name/address, selected options, allowances and terms. Absolutely no internal labor rates, purchase cost, projected margin, markups, vendors, factors in customer view. Add compact internal review-only financial sidebar only if role authorization and existing inputs allow; never serialize those values into public proposal preview.
**Voice readiness:** A visible small "Draft with AI" entry point, disabled and labeled integration pending; reserved area for transcript and structured proposed edits with before/after, accept/reject, never treat AI transcript as actual approved changes.
**History:** Locked approval states not editable; guide user to create revision through existing RPC. Old versions remain accessible.
**Branding:** DPG logo, orange rule, white typography, editorial project photo only when approved media exists; do not insert external stock pictures into a customer's proposal as evidence of their project.
**Deliverables:** Premium editor/presentation UX; avoid changes to calc or proposal whitelist modules; identify missing versioned document, send API, media mapping.
**Acceptance:** Existing draft scope edits and versions still work; approved versions can't be silently modified; preview doesn't leak costs; all unconnected final actions honestly disabled; mobile editor usable.

---

## LOVABLE PROMPT 04 — Project Manager / Field Workspace (ceiling 9)
**Goal:** Jobsite-first project command screen with excellent phone UX.
**Inspect:** `src/components/os/role-workspaces.tsx`, `src/routes/_authenticated/os.projects.$id.tsx`, `src/routes/_authenticated/os.projects.index.tsx`, `src/components/os/{project-budget,project-materials,project-change-orders,project-status,project-reconciliation}.tsx`, `src/routes/_authenticated/os.tasks.tsx`.
**UX:** "My jobs" by urgency, on-hold/missing materials flags, due tasks, project progress/status, updates/activity. Project detail segmented sections: Overview, Scope/Budget (authorized), Materials, Tasks, Change Orders, Site Media (integration shell only), Activity. Tappable quick actions: existing permitted status update, material progress, task open/close, change-order view. Save drafts and errors clearly. Field-only users cannot access estimating margins or owner financials.
**Mobile:** 390px good: readable progress chips, collapsible content, large touch targets, no unscrollable dialogs, offline/unavailable state clear (do NOT promise offline sync).
**Integrity:** Current/original project budget never edited from generic UI; existing approval and audit flows retained. Never calculate actual expense from material allocation.
**Acceptance:** PM finds project's latest status and outstanding materials rapidly; change order approval still requires evidence and permissions; no deprecated inventory menu reintroduced.

---

## LOVABLE PROMPT 05 — Project Media Studio UI (ceiling 11)
**Goal:** Transform website-media manager into a cross-project, reuse-oriented media studio without disturbing current public website placements.
**Inspect:** `src/routes/_authenticated/os.media.tsx`, `src/components/os/media-picker.tsx`, `src/lib/media-upload.ts`, `src/lib/site-media-definitions.ts`, `src/routes/_authenticated/os.blog.$id.tsx`, `src/routes/_authenticated/os.projects.$id.tsx`.
**UX:** Library/Projects/Website/Used in Content views with responsive grid/list, per-project collections, search, visual thumbnails, type filters, file details, tags, alt text, caption, captured-on date if available, usage locations. Multi-select design for future bulk operations; drag-drop UI only where existing upload can actually support file handling. Reusable asset picker panel for proposals, website and blog; prevent unsupported associations without backend.
**Critical current issue:** Existing archive implementation marks media archived and physically deletes its storage object. Do NOT reuse this behavior for project-shared media. Replace "Archive" action with a clearly disabled state for shared use until Codex delivers safe deletion/reference semantics; DO NOT independently introduce destructive deletes or change public media paths. Preserve current website placement functionality.
**Data contracts:** Don't add fictitious media.project_id columns or tables. Build presentational components with explicit proposed contracts for assets, media_project_links, media_usage_links, tags, thumbnails, private urls/signed download. Maintain website public media separately from private customer project photos.
**Visuals:** Large thumbnails and usable preview, metadata side panel, image/video icons, file-level activity, Empty states guiding first upload. Show real image dimensions/size only when metadata exists.
**Acceptance:** Existing website/blog library still operational and image placement unchanged; no data-loss actions; project views show integration-pending state where association service is missing.

---

## LOVABLE PROMPT 06 — Communications and Proposal Email Composer (ceiling 7)
**Goal:** Make email sending feel native to the CRM, ready for the secure server-side provider implementation.
**Inspect:** `src/routes/_authenticated/os.communications.tsx`, `src/routes/_authenticated/os.proposal.$versionId.tsx`, `src/routes/_authenticated/os.contacts.$id.tsx`, `src/routes/_authenticated/os.opportunities.$id.tsx`, `src/routes/_authenticated/os.admin.tsx`.
**UX:** CRM communication timeline with email/call/SMS/notes tabs, clear direction/status/date, related record link when available. Proposal email composer: To (from linked contact when verified), optional CC, subject, body, attached approved-version PDF preview, sender identity and Send review summary. Draft template choices and editable text. Separate "Save note" from "Send email". Show explicit email provider connection state. If server API isn't ready, "Send" disabled with visible explanation, not fake logged "sent" event.
**Delivery:** Once Codex supplies a typed send endpoint, use mutation with disabled duplicate clicks, in-flight spinner, provider status, error/retry, recorded message ID, confirmation; no direct SMTP/client secrets.
**Privacy:** Render customer addresses to permitted roles only, no unapproved marketing automation, no made-up opened/read statuses. Prefer keyboard accessible form with email input validation.
**Acceptance:** Logging note still works, prior communication history intact, draft template works, sending remains unavailable until real provider configured.

---

## LOVABLE PROMPT 07 — Mobile / UX Release Pass (ceiling 9)
**Goal:** Production-level usability and consistency across ALL released authenticated OS workflows after preceding PRs merge.
**Inspect:** `src/components/os/{os-shell,os-ui,os-form}.tsx`, role workspaces, leads/opportunities, estimate/detail, proposal, projects, financials, media, tasks, admin.
**Audit targets:** Mobile 360/390/430 widths; tablet 768; desktop 1280/1440. Full navigation, scroll/overflow, dialogs, tables, forms, autofocus/keyboard/focus states, sticky headers, long customer/property names, date/time and financial number formatting, loading/error/empty feedback.
**Action:** Fix cross-page user experience issues only; preserve service/business logic, authenticated routes, financial calculations, role restrictions and SEO/public pages. If a shared component fix touches >3 feature areas, document expected impacts.
**Check:** Keyboard tab focus, screen reader labels on controls, button names, text contrast, touch targets, forms on software keyboard, print CSS for proposals. Avoid broad prettier reformat or theme resets.
**Acceptance:** No unusable edit dialog on phone, menus usable, primary tasks completable within normal mobile viewport, release flow smoke tests pass or noted blockers.

---

## LOVABLE PROMPT 08 — DPG Intelligence Chat + Voice UI Shell (ceiling 6)
**Goal:** Premium ChatGPT-like interaction surface ready for secure AI backend; no model calls or secrets in browser.
**Inspect:** `src/routes/_authenticated/os.ask.tsx`, `src/components/os/os-shell.tsx`, `src/lib/os-nav.ts`, `src/routes/_authenticated/os.admin.tsx`.
**UI:** Conversation list with timestamps when persisted, new conversation, main chat pane with user/assistant/system messages, text composer, contextual record chip (lead/project/estimate) and explicit role visibility; compact desktop sidebar and mobile drawer. A microphone entry point, clear disconnected/permission states, space for streaming transcript, speaking/muted/connecting badges, interrupt control and audio permission error UI. No fake live waveform or fake answers presented as successful.
**Tool approval cards:** Proposed read results include source-record link. Proposed writes show exact before/after changes and action name with Approve/Reject, but do not execute without actual server contract. Provide status/error states for expired approval, permission denied, stale revision and provider disconnected.
**Tenant configuration:** Provider connection status read-only initially; configuration remains admin-only and server-backed later.
**Constraints:** No direct calls to AI vendor from client, no client-side API keys, no arbitrary SQL, no persistence pretending to be secure. If server contracts unavailable, UI must continue honestly in demo/unconfigured state with disabled submit and explanation.
**Acceptance:** Accessible text/chat layout, voice controls safely disabled until handshake exists, no fake success, works on mobile, no unapproved data writes.

---

## Standard Lovable response format (require after every prompt)
1. What you actually changed (screens/components, behavior, exact files).
2. Which existing services and fields were reused.
3. Which features work end to end and how verified.
4. Which UI parts are pending Codex backend contracts and deliberately disabled.
5. Which tests/build/lint/preview checks ran and results; what could not be tested.
6. Any permissions/financial/brand risks and blockers.
7. Browser screenshots or manual responsive review at 390, 768, 1440 where possible.
8. Approximate credit usage vs ceiling; recommend whether to proceed.

## Branch discipline
Lovable may be synchronized to main; do not mix simultaneous manual edits to its exact file paths. Integrate one bounded change, verify CI, then start the next. Codex owns backend/services/migrations in its own branches; reconcile before updating shared screens. Do not force push connected history.
