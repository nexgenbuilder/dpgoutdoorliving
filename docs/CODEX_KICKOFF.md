# Codex Kickoff — DPG OS Product V1, AI Foundation, and Engineering Ownership
Date: October 11, 2026
Repository: `nexgenbuilder/dpgoutdoorliving`
Design spec: `docs/DPG_PRODUCT_ARCHITECTURE.md`
Lovable scope: `docs/LOVABLE_PROMPTS.md`
Current planning baseline: `main` at `cb82311bed55ae13f814df660b289c041ae3e451`. Recheck HEAD before coding.

## Codex project instruction (paste as first task)
You are the lead full-stack engineer for DPG OS, a planned multi-tenant SaaS for contractors. DPG Outdoor Living is the first production deployment. You have the existing `nexgenbuilder/dpgoutdoorliving` app: TanStack Start/Router, React 19, TypeScript, Tailwind, Supabase, Drizzle/PGlite tests. Your immediate objective is to assess and stabilize the actual V1 path, establish secure reusable backend contracts, and implement production-ready vertical slices without changing existing project/estimate financial invariants. Read `AGENTS.md`, `roadmap.md`, `docs/DPG_PRODUCT_ARCHITECTURE.md`, `docs/LOVABLE_PROMPTS.md`, and all relevant checkpoint notes.

**Treat production data as real. Never run unapproved production mutations, destructive SQL, schema push, or silent data migration. The existing app is not yet proven multi-tenant. Design tenant boundaries, but do not retrofit an untested tenant_id migration without a complete RLS/RPC/storage plan. Keep Lovable's connected git history intact (no force push/rebase).**

Use one narrowly scoped branch + PR per engineering vertical slice, preserve old routes, write regression tests and a changelog of touched behavior. When lacking credentials or running into external-access constraints, implement local testable code and exact deployment instructions rather than inventing success. Report what's done vs unverified. Codex changes must avoid Lovable-owned UI components while Lovable is active.

## FIRST EXECUTION: Task C0 — Baseline and Critical Path Audit
Start immediately with C0, not open-ended redesign.

### A. Inventory and dependency map
Inspect exact source:
- `package.json`, `AGENTS.md`, `roadmap.md`, `docs/*checkpoint*.md`
- `src/routes/_authenticated/os.*` (especially leads, opportunities, estimating, proposal, projects, communications, media, admin, ask)
- `src/lib/estimating/*`, `src/lib/change-orders.ts`, `src/lib/project-materials.ts`, `src/lib/project-schema.ts`
- `src/integrations/supabase/*`, `src/lib/os-permissions.ts`, `src/lib/os-session.ts`
- `drizzle/migrations/*`, `supabase/migrations/*`, seed/test setup and API handlers
- `src/routes/api/public/media.$id.ts` including storage privacy policy.
Map how real website inquiries become leads, leads/opportunities convert to estimates, estimates approved->proposal->project award/budget, materials/change-orders, financials and communications. Identify broken links, dead UI actions, data-policy exposure, missing server endpoints. Do not assume code presence means deployed.

### B. Reproduce locally
Run (capture exact commands, versions and outputs):
```bash
npm ci
npm run typecheck
npm test
npm run build
npm run lint
```
If any fails: report categorized failures and fix narrowly in own PR(s); don't refactor unrelated components to satisfy lint. Verify build environment variables are publishable vs confidential; `.env` is tracked but appears to contain project URLs/IDs and Supabase publishable keys. Do not echo secrets or leak new secret values into source or logs.

### C. Database migration integrity
`drizzle/schema.ts` intentionally empty; do not use `drizzle-kit push`. Inspect journal/meta, migrations 0000–0008 and dependencies; check `0008_apply_pending_0005_0007.sql` (no-op marker) and whether applying an empty migration file masks unapplied prior SQL. Use PGlite or local disposable DB first. Build a **read-only** migration report/check script if useful; do not automatically apply production migrations. Record how staging DB migration journal is checked and safe sequencing. Verify actual environments only when authorized credentials exist.

### D. Authorization and privacy test plan
Audit policy/role/ownership for all CRM, estimate, financial, media/public site, message and admin data. Add regression tests around any confirmed server-side leak. Pay attention to navigation-only checks and broad authenticated SELECT policies in prior estimating checkpoint; `os-permissions.ts` calls `can_write` but this is **not** sufficient to guarantee read secrecy. Record security blocker severity and affected roles. Verify tests deny inappropriate financial visibility for sales/field. No premature cross-tenant claims.

### E. Release walkthrough specification
Define realistic anonymized fixtures for customer inquiry → lead → rep assignment → opportunity → estimate scopes/rates → approval → proposal version → browser print/PDF baseline → award project/original budget → materials/change order. Add test matrix for owner, sales, estimator, PM, field and accounting. Distinguish service-level automated tests from authenticated browser acceptance requiring deployed preview.

### Required C0 outputs
- `docs/audits/V1_BASELINE.md`: repo and environment scope, dependency graph, passing/failing commands, evidence for findings, severity-ranked P0/P1/P2 blockers, what is already done.
- `docs/audits/MIGRATION_AND_RLS_REVIEW.md`: database rollout and security assessment, explicit safe migration command sequence and policy gaps, no secrets.
- `docs/audits/RELEASE_ACCEPTANCE.md`: test walkthrough checklist + acceptance criteria and honest verification status.
- PR limited to docs/tests/focused fixes. No unrelated giant refactor.

## SECOND EXECUTION: Task C1 — Proposal PDF and email delivery
Only after baseline/permission blockers are understood. Separate branch and PR; confirm schema/data contracts before introducing migrations.
- Preserve existing `src/lib/estimating/proposal.ts` customer-safe model and `src/routes/_authenticated/os.proposal.$versionId.tsx` brand snapshot behavior.
- Implement server-side canonical PDF from frozen, approved estimate/version snapshot and correct DPG branding/logo. Include version, customer/address, scope, allowances, alternates/options, exclusions, terms, validity, commercial totals, project image where approved. NEVER display vendor rates, internal costs, profits/margins/markups. PDF structure must tolerate large proposals, page breaks, missing data/asset errors and mobile preview.
- Store bytes in **private, versioned** storage with immutable record/checksum, tenant/company identity (initially tenant zero in explicit scope), revision/version IDs, timestamp, owner and safe retrieval policy. Signed links should expire; no public unrestricted enumeration.
- Integrate authenticated email provider (recommended evaluate Resend, Postmark or existing approved provider; assess availability, verified sender/domain, sandbox/testing and vendor cost). Store provider credentials server side; explicit send confirmation, rate limiting, duplicate-send idempotency, sender/recipient/CC, attachments/signed links, provider message ID, status/error and corresponding CRM communication. Make sent snapshots immutable. Do not claim open/read tracking if unsupported.
- Test PDF's customer-safe field allowlist, recipient validation, retries/idempotency, permission checks, unavailable provider, version status, snapshot retrieval, multi-page layout.
- Define typed service/API contract for Lovable proposal studio and email UI; communicate exact props/status/response errors.

## THIRD EXECUTION: Task C2 — Secure AI backend and BYOK
Separate branch and PR with no client-side key.
- Produce ADR choosing tenant-specific key encryption or a managed secrets store, rotation, revocation, provider connectivity tests, service-run access, breach blast radius. Provide an implementation and migration strategy that doesn't assume full multi-tenancy until approved.
- Introduce `AIProviderAdapter` interface and tenant-owner/admin configuration, provider status, quota/rate limits, usage accounting. Dave's separate paid API key funds calls; company billing and infrastructure charges are separately tracked. Do not use browser-exposed long-lived key or global service-role credentials in model tools.
- Define `ToolContext` derived from verified session (tenant/company, actor, roles); `ToolRegistry` with Zod input/output validation, capability levels READ/DRAFT/APPROVAL_REQUIRED; `ActionProposal` with serialized entity revisions, before/after diff, expiry, nonce/idempotency key, audit trail.
- First tool slices: read lead, read opportunity, read project, list due tasks, read estimate/proposal; then create follow-up draft and propose safe lead assignment with user approval. Model cannot execute arbitrary SQL or overwrite approved estimates.
- Conversation thread/message persistence with retention controls, record context authorization and error/permission visibility. No cross-tenant leakage in vector search/retrieval.
- Tests: forged actor_id or tenant_id, unauthorized financial reads, malicious model payloads, expired/stale approval, retry duplication, disconnected provider, quotas and PII logging.

## FOURTH EXECUTION: Task C3 — Realtime voice gateway
- A short-lived authorized voice session or media relay; support realtime two-way audio, barge-in/interruptions, transcripts, disconnect/reconnect state, voice permissions, cancel and privacy/retention.
- Same ToolRegistry as text, same approvals and server permissions.
- Separate product's voice adapter from provider API model IDs; inspect current Realtime docs before using endpoint assumptions.
- Dedicated service routes with type-safe client DTOs for Lovable voice shell; never hand the permanent tenant API key to browser.
- Tests for disconnections, session expiry, unauthorized data, mixed text/voice context, proposed action needing final confirmation.

## FIFTH EXECUTION: Task C4 — Domain event bus and n8n integration
- Implement transaction-safe event outbox and background dispatcher; idempotent event IDs, versioned schemas, signatures, retry/backoff/dead letter/diagnostics. Supabase DB/RPC ownership and event emissions must respect existing transactional business write paths.
- Events: `lead.created`, `lead.assigned`, `task.overdue`, `estimate.version_approved`, `proposal.sent`, `proposal.delivery_failed`, `project.awarded`, `change_order.approved`, `media.uploaded`.
- Signed n8n webhook dispatch; customer-specific workflow configuration; authenticated inbound callback to same domain command API, not direct database update. Secret redaction in workflow logs, event allowlist, tenant quotas.
- Build two first workflows: new lead acknowledgement/assignment + missed-lead SLA; and proposal follow-up after explicit send with state recheck and draft-only outbound reply. No automated unsolicited bulk messaging.
- Document self-host vs cloud operational choices, webhook authentication, test environment and provider fees. Basic admin monitoring later.

## SIXTH EXECUTION: Task C5 — Tenancy productization ADR + safe migration plan
- Inventory ALL tables, joins, storage buckets/policies, RPCs and external resources; measure complexity of shared-database RLS vs separate-company database. Recommend staged tenant-zero compatibility with reversible migrations and known data ownership.
- Introduce `organizations`/membership/organization roles only after ADR + adversarial tests. Ensure foreign keys and RPCs cannot cross tenants, and all public website/domain/media/request routing resolves tenant safely.
- Begin company-driven document branding, service catalogs, AI/email provider config, optional features and billing/usage budgets.
- No second company onboarded until complete enforcement tests pass.

## Work sequencing and UI collision rules
Lovable owns `src/components/os/role-workspaces.tsx`, owner dashboard, proposal workspace presentation, media page, communications and AI chat UI while those tasks are in progress. Codex should implement supporting services/tests/API contracts and avoid editing those files until a sync/merge checkpoint. Engineering PRs are narrow and merges require review. Source tests and tenant isolation outrank visual polish.

## Code review checklist for every Codex PR
- [ ] Explain behavior changed and risk.
- [ ] List data tables/RPCs/storage permissions touched.
- [ ] Identify actor/company ownership derivation.
- [ ] Show user approval for sensitive side effects.
- [ ] No secrets, insecure CORS, public sensitive assets or cross-tenant access.
- [ ] No customer-facing internal cost exposure or modified financial formula.
- [ ] Tests for successful, failed, unauthorized and stale/retry paths.
- [ ] Typecheck/tests/build pass or precise failures disclosed.
- [ ] Migration rollback/forward safety, staging vs production state disclosed.
- [ ] Exact Lovable UI contracts described.
- [ ] No production deploy/merge without review.

## What to do NOW
1. Begin **C0** immediately in a fresh Codex task against the linked GitHub repo.
2. Publish baseline audit and release risks as a PR; no deployment.
3. Coordinate with Lovable Prompt 01 while Codex owns only audit/docs/tests/security.
4. When C0 identifies viable server routes/provider architecture, start C1 Proposal PDF and email in a second PR.
5. Keep tenant zero operational; build tenant-safe abstractions and migration plans rather than promising completed multi-tenancy.
