# DPG OS — MASTER CODEX BUILD PACKAGE
**Single-task engineering brief | October 11, 2026**
**Repository:** https://github.com/nexgenbuilder/dpgoutdoorliving
**Working base:** latest \`main\` (recheck HEAD before implementation); product specification lives on \`planning/dpg-os-product-kickoff\` and draft PR #5.
**Human product owner:** Ricardo; **first client / tenant zero:** Dave Garcia, DPG Outdoor Living.
**Execution environment:** Codex with the user's selected highest available reasoning/effort setting. Do not assume a model name confers extra tools or permanent execution rights.

## MISSION: ONE CODING TASK — BUILD AS MUCH AS POSSIBLE, END TO END
You are the **principal engineer, technical architect, security reviewer, QA lead, and integration engineer** for DPG OS: a commercially resellable SaaS for contractor/outdoor-living businesses, initially deployed for DPG Outdoor Living.

**This is one master assignment**, not six prompts that require Ricardo to repeatedly say "Continue." Plan internally, then inspect, implement, test, and document the full feasible scope in one coding session. Work through each dependent subsystem in sequence, self-review and run tests as you go; **do not stop after an audit or architectural essay when code can be implemented safely.** Maximize verified working functionality, not line count. Keep a visible checklist in the final report with BUILT / VERIFIED / BLOCKED / NEEDS HUMAN AUTHORIZATION. If environment limits prevent completion, leave a fully reproducible state, passing branches when possible, and an exact remaining-work queue. Do not promise background continuation.

**Golden product outcomes:**
1. Dave receives a polished, dependable website + CRM + proposals + projects workflow and can deliver an actual approved, branded PDF by email from inside DPG OS.
2. Dave can talk naturally to **DPG Intelligence** with a ChatGPT-style text/voice experience, ask about authorized live records, build or revise proposal **drafts** verbally, and request actions with explicit approvals.
3. Team members get excellent role-aware experiences through Lovable-designed screens backed by reliable services.
4. DPG's media assets can be organized per project and reused safely across website, proposals, content, marketing.
5. n8n powers reliable customer and operational automations and connects future email/SMS/WhatsApp/telephone channels to the *same* secured business tool layer.
6. The product supports future resale via robust organization isolation, tenant-specific branding, providers, roles, configurations, auditing, usage metering, and feature controls. DPG is tenant zero; do not claim multi-tenancy is safe until isolation tests pass.

## AUTHORITATIVE CONTEXT (READ FIRST)
1. \`AGENTS.md\` — Lovable connected Git history; **no force-push/rebase of published commits**.
2. \`roadmap.md\` — existing sprints and explicit removal of DPG University at client request.
3. \`docs/DPG_PRODUCT_ARCHITECTURE.md\`, \`docs/LOVABLE_SPRINTS.md\`, and existing checkpoints (\`docs/crm-ui-clarity-checkpoint.md\`, \`docs/project-change-orders-checkpoint.md\`, \`docs/project-materials-checkpoint.md\`, \`docs/sprint-15-checkpoint.md\`).
4. Actual code: \`package.json\`, \`src/lib/estimating/*\`, \`src/routes/_authenticated/os.*\`, \`src/components/os/*\`, \`src/lib/os-permissions.ts\`, \`src/lib/os-session.ts\`, \`src/integrations/supabase/*\`, \`src/routes/api/*\`, \`drizzle/migrations/*\`, \`supabase/migrations/*\`, tests and schema types.
5. Connected repo baseline at planning time: React 19, TanStack Start/Router, TanStack Query, Tailwind, Supabase, Drizzle/PGlite, Vitest. Re-evaluate actual HEAD first.

### Existing implementation: preserve, don't rebuild
- Public site: service pages, portfolio, journal, CMS, website media/placements.
- CRM: leads, opportunities, contacts, companies, properties, tasks, activities.
- Estimating: cost lines, material/labor catalog, factors, accurate deterministic \`calcEstimate\`, revisions, branded customer-safe \`buildProposal\`; \`os.estimating.$id.tsx\` and \`os.proposal.$versionId.tsx\`.
- Projects: award project/original budget, material progress/reconciliation, change order budget and immutable approval/history.
- Role-aware workspaces: \`role-workspaces.tsx\`, owner \`os.index.tsx\`, admin, communications log, reports and financials.
- \`os.ask.tsx\` currently disabled AI placeholder. \`os.communications.tsx\` logs activity and offers static templates, **does not send live email**. \`os.proposal.$versionId.tsx\` uses browser \`window.print()\`, **not stored canonical PDF generation**. \`os.media.tsx\` archive removes storage bytes — dangerous once assets are shared.
- \`drizzle/schema.ts\` intentionally empty. \`drizzle/migrations/0008_apply_pending_0005_0007.sql\` is a no-op marker; do not assume 0005–0007 executed on the target DB.

## NON-NEGOTIABLE SECURITY, DATA AND RELEASE RULES
- **No production deployment, customer-record modification, destructive SQL, RLS weakening, or migration application without explicit approval.** You may add reversible/testable migrations and test locally/staging when authorized. A successful local test ≠ production acceptance.
- **No new model or workflow bypasses business logic.** Price, markup/margin, direct costs, factors, approved estimate snapshot, material baseline, change-order totals and project profitability derive from the existing tested deterministic engine/domain RPCs. AI returns structured *proposals*; backend validates and computes.
- **No data exposure:** customer PDFs, client emails, public portfolio media and sales-rep/field read results must exclude internal vendor rates, project costs, private financials and unauthorized customer data. Audit read RLS as well as write restrictions; navigation hiding ≠ permission.
- **No cross-company leaks** through queries, joins, RPCs, storage, public routes, AI tools, queues, automation workflows or reports. Tenant context and actor derived from authenticated server identity, not arbitrary client-supplied tenant/user IDs.
- **No production API keys in client JS, tracked \`.env\`, logs or chat messages.** Current \`.env\` has Supabase publishable keys/URLs; check but do not print values. AI BYOK/admin secrets are stored encrypted with server-controlled secrets management, never ordinary publicly readable settings.
- **Side effects require confirmation:** sending email/SMS, approving versions/change orders, awarding jobs, changing budgets, deleting media, material purchases, external posting, and any financial/legal operation. Send only after user sees actual recipient/content/version.
- **No fake functionality:** don't show sent status before provider acknowledgement, make up dashboard metrics, invent available models, silently discard query errors or mark acceptance passed without checks.
- **Do not rewrite Lovable-owned UI while Lovable is implementing the three UI sprints.** Coordinate by service contracts and non-overlapping files, then integrate after branches are reconciled.

## ENGINEERING APPROACH — DO NOT ASK THE USER TO SPLIT THIS INTO SIX TASKS
You may make sequential small PRs/commits inside this one task for safe review; an internal workstream boundary is not a request for a new user prompt. Implement in dependency order while continuing to the next safe slice. First reserve time for baseline, then deliver the most impactful functioning vertical slice. Avoid half-built all-at-once changes that break the app. Use feature flags/disabled UI on unconfigured services and make branches buildable.

### WORKSTREAM 0 — REPRODUCE, AUDIT, STABILIZE (START IMMEDIATELY)
**Run and record:**
\`\`\`bash
npm ci
npm run typecheck
npm test
npm run build
npm run lint
\`\`\`
If package manager differs on actual HEAD, adapt and document. Fix confirmed P0 defects with focused tests before feature changes. Capture repo revision and tool versions.

Audit the workflow website form → lead → contact → assignment → opportunity → estimate/scopes/catalog/rates → approval → customer-safe proposal → project award/original budget → materials, expenses, change orders, reporting. Mark each stage IMPLEMENTED / VERIFIED LOCAL / NOT VERIFIED IN DB / BLOCKED. Read all existing migration journals and tests; verify 0000–0008 ordering and real SQL effect. Use disposable PGlite/local DB and read-only remote checks when available; never run \`drizzle-kit push\`. Explicitly confirm the empty 0008 marker doesn't substitute for applying 0005–0007. Investigate prior notes warning that authenticated read policy for financial/estimating tables may be broad. Add denial tests per roles and customer documents. Audit storage public routes, media content types, SSR/server validation, auth, provider error paths.

**Produce:** \`docs/audits/V1_BASELINE.md\`, \`docs/audits/MIGRATION_AND_RLS_REVIEW.md\`, \`docs/audits/RELEASE_ACCEPTANCE.md\`, actionable severity register. Then **continue coding**.

### WORKSTREAM 1 — REUSABLE COMPANY BOUNDARIES AND SECURE DOMAIN SERVICES
Design an ADR grounded in **all** current tables, views, RPCs, auth links, storage buckets, public-site data paths and webhook/cron surfaces. Decide shared-DB organization-scoped RLS vs dedicated DB-per-company (or hybrid) with evidence and deployment tradeoffs. Build only a safe incremental path maintaining tenant-zero compatibility.

Design/implement \`organizations\`, memberships and role/group models if supported by complete migration and negative tests; map existing DPG rows to an explicit tenant-zero organization without breaking old records. Preserve site domains, logos, colors, numbering, service catalog, PDF templates, feature flags, AI/email/channel provider config per company. Implement strong server-side tenant context derivation and strict tests for cross-tenant SELECT/INSERT/UPDATE, mixed-tenant FK references, storage paths/signed URLs, RPCs, AI lookups, and queue consumption. Seed **two synthetic organizations** in disposable test DB and attempt adversarial cross-organization operations. Do not enable second-company onboarding or claim reusable SaaS live until all surface tests pass.

If complete isolation cannot be safely implemented in one pass, **ship the ADR + non-invasive interface abstractions with honest UNSAFE FOR SECOND TENANT status**, rather than a half-applied schema retrofit. Feature work for tenant zero can proceed behind that explicit gate.

Implement central server-side typed domain services for leads, tasks, opportunities, estimates, proposals, projects, media and communications. Prefer existing RPCs/domain functions instead of duplicating business rules in new APIs. Add role/context tests and typed validation using available Zod. Expose stable contracts for Lovable.

### WORKSTREAM 2 — PROPOSAL STUDIO BACKEND, PREMIUM PDF ENGINE AND LIVE EMAIL
**Highest priority revenue vertical slice.** Keep existing quote/estimate engine and approved-version immutability; reuse \`buildProposal\` customer-safe whitelist.

1. Map current proposal fields and missing legally/operationally relevant presentation fields: project vision, scope narratives, optional upgrades/alternates, allowances, exclusions, warranty/terms, validity, approved photos, construction schedule **as estimates only**, and milestone payments. Propose additive, versioned tables/DTOs where not yet backed, with admin-controlled defaults and correct customer-safe validation.
2. Server-side PDF renderer (evaluate compatible reliable HTML-to-PDF or library; document choice): DPG logo, typographic layout, multi-page flow and page breaks, branded cover or approved project photograph, company/license/contact, customer/property, detailed scope, pricing, options/exclusions, acceptance and terms; selectable Compact / Detailed / Luxury templates. Rendering must deterministically use frozen approved version, branding snapshot and approved content; prevent HTML/script injection and remote asset abuse. No browser \`window.print\` as canonical artifact (keep existing fallback if useful).
3. Persist immutable approved/generated PDFs as PRIVATE artifacts, version ID/document ID, checksum, created actor/time, branding snapshot and storage ref. Restrict retrieval to approved company roles; customer sharing via expiring, purpose-specific links if implemented. Original sent snapshots must survive later revisions.
4. **Real email provider** behind server-side adapter (compare Resend/Postmark/approved provider; select practical integration). Verified sending domain, sender identity, valid recipient/CC, approved PDF attachment, preview and confirmation, idempotent send request, rate limit, provider response/error, message ID, status and CRM relationship log. Distinguish queued/delivered/bounced if provider supports it. No fake delivered/read/open metrics. Provider disconnected = explicit unavailable state.
5. Provide typed API contract for Lovable Proposal Studio and communications composer, including quote status, PDF generation status, allowed actions, links, send payload/error codes and customer-safe preview model. Add provider sandbox tests, PDF snapshot tests, malicious/unauthorized/duplicate-send test cases.
6. Show acceptance of one actual (test fixture) lead→estimate→approved version→branded PDF→sandbox email→CRM activity→new revision retaining old artifact. Explain unavoidable provider-domain setup actions as human dependencies, not reason to abandon safe code.

### WORKSTREAM 3 — AI INTELLIGENCE PLATFORM, TENANT BYOK AND ACTION GATEWAY
**Goal:** Dave pays for his own AI provider account; DPG OS becomes provider-independent, metered and secure.
- Build server-only \`AIProviderAdapter\` with provider config, model selection, tested connectivity, timeout/retry limits, supported modalities, rate/usage budget limits and tenant isolation.
- Owner/admin-only BYOK key connection/rotation/revocation with explicit secure encryption/key management and audit; API keys NEVER returned back to browser. Account for speech tokens/minutes, text tokens, context storage and cost estimates. Provider errors/limit exhaustion show actionable status.
- Persist tenant/actor-scoped conversation threads/messages with retention rules, authorized record context and cancellation. Streaming chat with sources pointing to real existing records, distinguish absent evidence from zero.
- Create a versioned \`ToolRegistry\` with \`ToolContext\` (verified actor/tenant/roles), Zod schemas, \`READ\`, \`DRAFT\`, \`APPROVAL_REQUIRED\` capabilities, action/event audit and explicit timeouts/limits. No unconstrained SQL, filesystem shell, untrusted network, raw DB/secret access.
- Implement **real initial tools**: find leads/opportunities/projects, summarize a specific authorized project/customer, list overdue tasks, retrieve authorized estimate and version, analyze deterministic quote pricing, search approved company knowledge; create task draft, assign lead proposal and client-email draft with required confirmation.
- **VOICE PROPOSAL DRAFTING:** transcribed natural-language requests like "add 2,400 sq ft paver driveway with demolition, drainage and border; alternate lighting" become a typed draft scope/action proposal. Detect missing material selection, measurement, units, cost rates and ambiguous client identity; ask follow-ups. Only existing deterministic estimating functions/RPCs price changes. Preview before/after and expected version; apply to **unlocked draft** only after authenticated confirmation; approved versions require explicit new revision. No hallucinated numbers as confirmed facts. Support terms and description drafting separately from price changes.
- Implement signed expiring approvals with before/after, record revision and idempotency keys; backend re-authorizes at execution time; reject stale or cross-company actions, keep immutable log. Sending proposal requires separate final explicit approval. Test prompt injection in stored customer notes/docs, tool argument tampering, forgery, unauthorized reads/writes, race/expiry, duplicate execution and provider downtime.
- Provide endpoints/contracts for Lovable AI chat shell, "Ask about this record" and admin settings. Feature flag voice and any unconfigured model option honestly.

### WORKSTREAM 4 — CHATGPT-STYLE LIVE TWO-WAY VOICE AND FUTURE CHANNEL ADAPTERS
- Research/verify current official realtime speech APIs and supported audio transport before implementation, not outdated assumptions. Build safe short-lived scoped session setup or secure media relay: never send tenant's permanent BYOK key to browser.
- Web/mobile UI contract supports start, mute, stop, interrupt/barge-in, live transcripts, typing fallback, selected voice, loading, error/reconnect, timeouts and consent. Maintain one authorized thread/context with text.
- Tool invocations go through *identical* secure ToolRegistry and human approvals as text. Voice confirmation alone is insufficient for high-risk side effects unless an explicit authenticated confirmation protocol is carefully implemented; default to on-screen review.
- Architecture adapters for email, SMS, WhatsApp, future telephone inbound/outbound and voice notes. Verified channel account binding and user reauthentication; phone number/caller ID/chat handle is not proof of identity. Distinguish user-assistant operation messages from customer-service channels. Respect messaging opt-in and rules.
- Implement working UI/server touchpoints supported by credentials and real APIs; otherwise supply typed interfaces, safe connect screens, tests, and explicit remaining provider setup, without fabricating connected status.

### WORKSTREAM 5 — PROJECT MEDIA STUDIO BACKEND + ASSET REUSE
- Existing \`media\`/website placement/Journals must remain functional. Evolve into a reusable project asset system: multiple projects or album association, bulk upload, image/video info, tags, alt text, project and content usage, search/filter, preview/thumbnail pipeline, asset picker for website/blog/proposals/marketing; approved public placement separate from private project photos. Define minimal tenant-scoped \`media_project_links\`, \`media_usage_links\` or better vetted schema.
- Default private for site/customer photos with permission-aware signed retrieval and allowed media types/sizes. Avoid thumbnails leaking private media.
- **Fix existing destructive "archive then remove from storage" behavior before asset sharing**. Safe soft-delete/trash policy and reference/usage checks; irreversible delete only through explicit privileged workflow after preventing broken links. Retain existing public site URL compatibility.
- Tests for reuse, archive, private vs public, cross-company links, media usage from approved PDF, missing asset, duplicate file upload and failed storage transaction. Provide clean contracts for Lovable Media Studio.

### WORKSTREAM 6 — N8N AND DURABLE AUTOMATION FRAMEWORK
n8n is a worker/integration executor, not the financial or authorization source of truth. Build:
- Transactionally durable outbox (events emitted with domain writes), versioned event envelope (ID, tenant, actor if appropriate, type, entity/revision, timestamp, trace ID), dispatcher, signed authenticated webhook, retries/backoff, idempotency, dead-letter/failed execution diagnostics, secrets masking and test workflow fixtures.
- Inbound callbacks must authenticate as bounded service integrations with explicit company+action grants, resolve state from DB, and use the same tested domain service/RPC; no service-role cross-company bypass, arbitrary REST mutation or user impersonation.
- Event catalog: \`lead.created\`, \`lead.assigned\`, \`lead.uncontacted\`, \`task.overdue\`, \`estimate.version_approved\`, \`proposal.sent\`, \`proposal.delivery_failed\`, \`project.awarded\`, \`change_order.approved\`, \`media.uploaded\`, \`project.milestone_completed\`.
- Deployable n8n workflow exports/templates where feasible: (1) lead intake/routing/duplicate check and rep notification, (2) lead-response SLA/reminder/escalation, (3) proposal sent→wait/re-check current status→draft follow-up→approval, (4) site appointment confirmations, (5) project update draft using approved photos, (6) material procurement checklist, (7) budget exceptions, (8) owner daily briefing, (9) new media metadata/preview job, (10) completed project review request with opt-in. Safely disable external actions when required provider unavailable.
- Automation Center backend contract: per-company workflow name/enabled state, trigger, owner, last run, history, pending approvals, provider status, errors, retry status, usage budget. Lovable UI is separate.
- Explain n8n cloud vs self-host, credentials/privacy/hosting maintenance, workflow monitoring, environment isolation and actual provider charges. Test webhook signature, replay, duplicate event, retries, unauthorized tenant and partial provider outage.

### WORKSTREAM 7 — CROSS-MODULE RELEASE HARDENING AND INTEGRATION
Reconcile Lovable's three UI sprints (Owner/Rep/Estimator/PM/Accounting, Proposal/Communications/Media, AI/Voice/Automation). Respect file ownership; **coordinate merges rather than cherry-pick conflicting UI changes blindly**. Hook up real backend endpoints after they exist. Avoid modifying existing routes/visuals unnecessarily while Lovable branch is active.

Implement actual authenticated integration tests and browser/mobile walkthrough if environment allows:
- Real site lead generated, assigned and followed up; opportunity→estimate→revision→approved branded PDF→sandbox email; customer safe document exactly reflects approved selling price, no internal costs; project award with immutable original budget; material allocation/status and change order approval history.
- Owner vs Sales vs Estimator vs PM/Field vs Accounting role and financial read/write boundaries; explicit unauthorized access denies data, not merely hides menu.
- Mobile ~390px, tablet 768px, desktop ~1440px workflow checks, keyboard/accessibility basics, screenshots if browser available.
- AI chat reads correct live authorized project data with citations/deep links; draft + approvals act once even on retry; voice controls/interruption supported if provider configured.
- n8n lead/proposal events fire exactly once and fail safely; email error shows real failure.
- Two-company adversarial tests before marking multi-tenancy launchable.
- Commands: \`npm run typecheck\`, \`npm test\`, \`npm run build\`, focused lint and migration tests. Do not treat checkpoint document test counts as current test results.

### WORKSTREAM 8 — OPERATIONAL READINESS, DOCUMENTATION AND HANDOFF
- \`docs/audits/V1_BASELINE.md\`, \`docs/audits/MIGRATION_AND_RLS_REVIEW.md\`, \`docs/audits/RELEASE_ACCEPTANCE.md\`
- \`docs/architecture/TENANCY_ADR.md\`, \`docs/architecture/AI_BYOK_AND_SECURITY.md\`, \`docs/architecture/EVENTS_N8N.md\`
- \`docs/contracts/LOVABLE_INTEGRATION.md\` with exact typed endpoint request/response, auth scope, status enums, errors, permission matrix.
- \`docs/runbooks/PROVIDER_SETUP.md\`: how tenant admin securely configures AI account, email verified domain, optional SMS/voice, n8n URL/secret (avoid pasting key into repo).
- \`docs/runbooks/DEPLOYMENT_AND_MIGRATIONS.md\`: environment secrets, migration order/checks, staging and rollback, backup/restore and smoke checklist.
- \`docs/runbooks/PRIVACY_USAGE.md\`: customer photo privacy, AI conversation retention, data export/deletion, usage/cost logs, channel opt-in.
- \`docs/PRODUCT_RELEASE_STATUS.md\`: exact feature-by-feature status [verified live / verified local / implemented unverified / blocked / not implemented], blockers, remaining costs/provider prerequisites, V1 handoff scenario and next tasks.

## ACCEPTANCE MATRIX: PASS ONLY WITH EVIDENCE
**Core V1 (must prioritize):**
- [ ] Authenticated roles/records actually load; no overbroad financial read.
- [ ] Lead → assigned rep → opportunity → deterministic estimate → approved version path works.
- [ ] Accurate branded customer-safe PDF generated and retrieved from private immutable storage.
- [ ] Actual sandbox email send with provider response and CRM log (if configured), safe failure otherwise.
- [ ] Award creates project and protected original budget; materials/change orders maintain invariants.
- [ ] Public site/website media/Journals unaffected, mobile baseline usable.
- [ ] All applicable migrations tested in disposable/staging environment before deployment.
**AI/voice:**
- [ ] Tenant admin can connect/disable funded API key securely when authorized.
- [ ] Text questions use real permission-scoped records, sources and errors.
- [ ] Voice sessions operate with no permanent API key leaked to client.
- [ ] Natural-language proposal edits create typed preview; user confirms before protected write.
- [ ] No unauthorized, unconfirmed or duplicate side effects.
**Automation/media:**
- [ ] Lead/proposal events signed/idempotent, workflows state-check and retry safely.
- [ ] Media reuse doesn't physically destroy still-linked assets.
- [ ] Private customer assets not accessible publicly or cross-company.
**Product resale:**
- [ ] Complete role/RLS/RPC/storage/tool/queue isolation tests across two test companies.
- [ ] Company branding/settings and usage billing boundaries isolated.
- [ ] If isolation incomplete, plainly mark MULTI-TENANCY NOT READY; don't ship second tenant.

## EXPECTED FINAL CODEX RESPONSE
Write a concise but complete delivery summary with:
1. Branch(es), commit IDs, pull request URLs, implementation map and diff overview.
2. A table of each module: BUILT, VERIFIED LOCAL, VERIFIED STAGING, BLOCKED, DEFERRED; include evidence.
3. Actual \`typecheck/test/build/lint\` outputs and test counts, including failures.
4. Database migrations/RLS changes and exactly **what has NOT been applied to production**.
5. Provider credentials/domain/DNS/n8n infrastructure needed from Dave/Ricardo, without exposing secrets.
6. Lovable integration contracts, expected UI features and reconciliation notes.
7. Remaining highest-impact tasks and clear release/no-release decision.
8. No ungrounded statement that production integration, provider connectivity, or payment/email delivery succeeded.

**START NOW in the same Codex task: inspect the repo and checkpoints, run the baseline commands, then implement the V1 highest-value vertical slice before proceeding through secure AI, voice, n8n, media and SaaS isolation. Keep working through all safe feasible work; do not stop after producing a plan.**
