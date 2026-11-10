# DPG OS — Product Architecture & Delivery Contract
Updated: 2026-10-11. Reference branch at planning time: main, commit cb82311bed55ae13f814df660b289c041ae3e451.

## Product position
DPG Outdoor Living is **tenant zero** for a reusable construction/outdoor-living operating platform. Build a configurable multi-company product, not an unmaintainable client-specific fork. The current repository is a **single-client application**, not a verified multi-tenant SaaS. Treat tenant isolation as a required, separately tested milestone before onboarding a second company. Do not assume adding a tenant_id column to a few tables is sufficient.

The platform has three reusable layers:
1. **DPG OS domain application**: CRM, leads, opportunities, estimating, proposals, projects, project materials, labor/subcontractors, change orders, invoices, payments, tasks, reports, media, roles.
2. **Intelligence gateway**: authorized business read/write tools, conversation state, text and realtime voice clients, tenant-scoped knowledge, action proposals/approval, provider adapter, metering.
3. **Automation gateway**: transactional domain events + outbox, signed webhook delivery, n8n workflow integration, retries, deduplication, policy/approval gates, execution history.

The tenant's provider account pays AI consumption (BYOK or appropriately segregated billing). Platform infrastructure, speech, email, storage, SMS, telephony, n8n hosting, and support have independent expenses; do not claim the AI key covers these. Never expose provider API keys in client JS, Supabase public tables, logs, PDFs, webhook payloads, or n8n workflow runs. Do not store secrets until a concrete encryption/key-management and rotation design is reviewed.

## Existing source to preserve
- TanStack Start/Router, React, TypeScript, Tailwind, Supabase, Drizzle/PGlite tests.
- `src/lib/estimating/{calc,proposal,data,integrity}.ts`: **pricing authority** and customer-safe proposal model.
- `src/routes/_authenticated/os.estimating.$id.tsx`: estimate editor and revision flow.
- `src/routes/_authenticated/os.proposal.$versionId.tsx`: existing customer-facing branded print view (browser print, **not** a server-stored PDF delivery engine).
- `src/components/os/{role-workspaces,os-shell,project-budget,project-materials,project-change-orders,proposal-branding-settings}.tsx`.
- `src/routes/_authenticated/os.{media,communications,ask,admin}.tsx`.
- `src/lib/os-permissions.ts`: server permission RPC; client navigation is not authorization.
- `drizzle/migrations/0000..0008`. Note `0008_apply_pending_0005_0007.sql` is a no-op marker. **Do not assume** 0005–0007 applied to live environment. Inspect the migration journal and DB first. `drizzle/schema.ts` intentionally blank. Never use schema push.
- `roadmap.md`: DPG University removed at client request. Do not reintroduce.

## Golden rules
- No destructive migration, direct production deployment, schema push, or unapproved change to customer financials.
- Protect accepted estimate baselines, saved unit rates, approved proposal version/branding snapshots, customer price whitelist and immutable change order approvals.
- AI proposes *structured* edits; existing deterministic backend code computes estimates and final proposal totals.
- Actions carrying legal, financial or external effect require explicit authenticated human review. Sending email and approving proposals require final confirmation.
- Enforce role permissions/RLS **server side**, not only through hidden buttons or model instructions. Tool execution must resolve tenant and actor from authenticated session, not user-supplied parameters.
- Pricing, financial visibility, materials, external file access, and usage analytics are tenant-scoped; never join records across tenants.
- Existing website and authenticated app must remain functional throughout iterations; use reviewable feature branches/PRs. Respect repository AGENTS.md: do not force push or rewrite connected Lovable history.
- Expose errors and retry safely; do not silently turn query failures into empty datasets.
- No production mock data, fake connected integrations, inert send buttons, or simulated success states.

## Tenancy plan (requires separate ADR before SQL)
Investigate ownership and foreign keys for **all** existing tables/RPCs/views/storage policies/functions, including profiles, roles, estimate/version/line objects, media, customer data, audit logs and public-site placements. Choose an isolation strategy with measurable tests (tenant_id + RLS + enforcement on joins/storage; separate database per tenant; or hybrid). Tenant-aware product configuration covers logo/domain, document templates, service catalog, roles/permissions, automations, channel connections, provider selection and usage policy. Preserve tenant zero data in any migration. Enforce negative tests for cross-tenant read, write, joins, storage, AI tool calls, public routes, queued jobs, webhook callbacks and scheduled tasks. No second tenant signup until every gate passes.

## BYOK AI provider
Tenant admin explicitly configures an AI provider and independently funds its API account. Secure admin flow checks connectivity without exposing a key. Encryption at rest through server-controlled KMS/envelope encryption or a dedicated managed secrets service; rotation/revocation; no broad service_role key passed to the model. Server creates short-lived voice session credentials; permanent API keys never reach browsers/mobile or call providers directly from client UI. Log model, request ID, token/audio usage, estimated cost, tenant, actor, feature, outcome; enforce per-tenant quotas/rate limits and optional role budgets. Store only necessary conversation history, set retention policies, and protect project/customer confidential material. Confirm up-to-date API model/session capabilities and pricing before coding.

## Domain action API
Define typed, versioned, tenant-authenticated server commands:
- read: search_leads, get_lead, get_opportunity, get_estimate, get_project, get_material_plan, list_follow_ups, calculate_estimate_scenarios, search_authorized_documents;
- draft: create_followup_draft, create_estimate_draft, draft_scope_lines, propose_estimate_modifications, draft_client_email, draft_project_update;
- approved side effects: create_followup, assign_lead, save_draft_estimate_changes, approve_version, generate_locked_pdf, send_proposal_email, award_estimate_project, issue_change_order (each governed by domain permission rules).
Model returns a typed action proposal with entity IDs, expected revision, before/after diff, explicit assumptions, idempotency key and approval requirement. Backend validates ownership, roles, records, revisions, calculations and write constraints before execution; store immutable outcome + audit trail. No arbitrary SQL, unsandboxed code execution, or model access to raw database credentials. Read-only tools first.

## Voice
A shared conversation ID and authorized context works across chat, realtime web voice, and future channel adapters. Web voice must support start/stop/mute, interruption, transcript visibility, connection state, accessibility, and fallback to text. Channel adapters may have differing trust levels. Phone caller ID/WhatsApp sender numbers do **not** prove identity; verify per-session before exposing non-public data/actions. Device audio and transcripts require explicit permissions and retention rules.

## Proposal pipeline
1. Sales/estimator opens opportunity/estimate, describes scope by typed or spoken instructions.
2. Extract structured scopes, dimensions, materials, labor, alternate/optional items and assumptions; ask for missing critical details.
3. Deterministic estimate/catalog calculates cost, factors, selling price. Preserve existing version locks, revisions and snapshots.
4. Editable document presentation: introductory vision, itemized customer-safe scope, packages, allowance/exclusions, schedule assumptions, terms, payment milestones, approved imagery, brand design, legal fields.
5. Human approves version; server generates canonical PDF (not only window.print), stores immutable artifact/checksum, source version, branding snapshot, author, timestamp.
6. Human reviews email draft, recipient/attachments and confirms send. Server-side provider sends through configured sender and writes message ID/status and communication link to estimate/lead/opportunity/contact; no false 'sent' before provider acknowledgement. Follow-up automation consumes a durable event.
7. A revised proposal creates new version/document record; old sent PDF remains available.
Cannot expose internal cost/rates/markup/margin in customer document or public delivery.

## Media Studio
Evolve existing website-focused media system. Add project-level library with bulk upload, asset kind/type, project association, tags, usage links (website/blog/proposals/marketing), folders/albums/views, search/filter, thumbnail/preview, captions/alt text, uploads from site, permission-aware private storage, retention/trash, versions and reuse without physical duplication. Current `os.media.tsx` archive deletes storage bytes; replace with safe lifecycle/ref counting before allowing assets to be reused. Customer job-site images may contain people/property addresses; private by default with signed delivery for intended uses. Only approved images may become public or proposal assets.

## Role dashboards
- Owner: urgent actions, pipeline, quoted/awarded revenue, forecast costs, invoice/receivables, underperforming projects, stalled proposals, staff workload, exceptions and audit links.
- Sales rep: my assigned leads, calls/follow-ups due, appointments, pipeline, drafted/sent proposals, quick activity logging and AI prep. Avoid unauthorized financials.
- Estimator: bid queue, pricing completeness, cost catalog, versions, alternatives, approval state, branded proposal preview.
- PM/field: project health, phases, material needs, daily updates, change orders, site photos, task lists; mobile first.
- Accounting: invoice/payment reconciliation, due/overdue, expenses and exceptions.
Use genuine server data/definitions. Dates/timezones consistent, loading/errors/zero states explicit, drill-down to source record.

## n8n integration
n8n is an automation and connector runner, not the authority for record mutations. Use signed outbound events from a transactional outbox, stable event IDs/versions, bounded retries + dead-lettering, and inbound authenticated callbacks mapped to allowed domain actions. n8n must not store tenant BYOK secrets in workflows or logs. Initial automation library: lead intake/routing, overdue lead SLA, proposal sent/follow-up, appointments, project updates, procurement tasks, budget alerts, daily summary, media derivatives. Disable workflows gracefully when channel provider unconfigured. Automation Center later displays status, execution logs, approvals and errors.

## Release gates
**V1**: site inquiry -> lead -> assignment -> contact/follow-up -> opportunity -> complete estimate -> approved proposal -> accurate branded PDF -> email send + log -> project award/original budget -> materials/change orders, roles, reports, mobile. All source tests/typecheck/build, relevant deployed migrations, seeded role smoke tests, authenticated browser walkthrough, provider sandbox email, snapshot/archive verification.
**AI alpha**: authorized chat read tools, draft-only actions, approvals, meter/BYOK, no hallucinated results.
**Voice alpha**: realtime conversations, reliable turn taking and safe tool calls, mobile browser.
**Product multi-tenancy**: all cross-tenant negative tests and secret isolation gates pass before second customer.

## Work split: three Lovable sprints + one Codex master task
Lovable has no fixed per-feature credit allocation. The available 100 credits are consumed based on actual Lovable actions; complete each of the **three** detailed sprints in `docs/LOVABLE_SPRINTS.md` sequentially, reviewing real usage and code quality after each. Sprint 1 covers role dashboards/CRM, Sprint 2 proposal/email/media interfaces, Sprint 3 AI/voice/automation/admin UI and final UX quality.
Codex executes the **single** `docs/CODEX_MASTER_BUILD.md` engineering assignment and owns audit/build/migration/RLS, domain services, tenant isolation, server-generated PDF and email, AI BYOK gateway, realtime voice, n8n events, media storage safety, tests and deployment runbooks. One overarching task can use internally staged commits/PRs to keep changes reviewable.
Lovable owns UX and existing approved data-service consumption; no new schema, business math rewrites, secrets, RLS changes or fake APIs without reviewed backend contracts. Avoid simultaneous overlapping edits.

## Review and merge process
One bounded feature per branch/PR, explicit changed-file ownership. Before integration, run `npm run typecheck`, `npm test`, `npm run build`, focused lint and authenticated role/browser acceptance where feasible. Record failures honestly. Review Lovable diffs for changes to protected files/migrations and unauthorized direct Supabase writes. Never merge to main or deploy without review.

## Starting work
Codex task 0: `docs/CODEX_KICKOFF.md`. Lovable tasks: `docs/LOVABLE_PROMPTS.md`. These are engineering specifications, not claims that features are implemented.
