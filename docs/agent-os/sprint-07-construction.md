# Sprint 7.1 — construction briefing
Independent branch from integrated main 5482e45; Sprint 6.2 remains draft PR #9. Reconcile shared registry, prompt and test counts on eventual integration.
- Named project and live portfolio briefings use counted pagination of current tasks, milestones, material allocations and change orders. Material needs uses current ledger only, not the legacy requirements table. Missing schema fails explicitly.
- Pacific date-based exceptions, prioritized work, allocation gaps by responsibility, pending changes, missing approved change costs. No combined quantities across units, invented delivery status or schedule forecast. Portfolio totals complete up to the 500-project cap; detail limited to 30.
- Existing project overview and new Construction briefing card use same logic. No additional mutation, migration, external allowlist change, deployment or hosted changes.
- Regression source added, full build/typecheck/tests/browser checks not executed. Future work: shared schedule editing with approval, verified subcontractor assignments, change-order recommendation previews and construction progress handoffs.

- Portfolio command center added to the existing Projects index. Shows live project counts, recorded target exceptions, overdue work, DPG allocation gaps and ranked project exceptions. Counted pagination fixture covers page two and missing-table errors. Existing financial totals elsewhere on project pages are unchanged by this increment.

## Sprint 7.2 — planning recommendations
Three additional internal reads: proposed completion-date review against open work, saved pending change-order budget scenario, and subcontractor directory review with recorded compliance expirations. Date preview uses Pacific calendar dates, rejects past or impossible dates and closed projects; no schedules are changed. Budget preview runs the existing project calculation engine, retains unknown approved costs and does not approve the order. Trade candidates are neither confirmed available nor independently verified. The existing human project editing and change-order approval flows remain authoritative. No external allowlist expansion, migrations or hosted changes. Added deterministic regression source; execution remains pending.

Timeline now contains a project-manager planning card for schedule and trade reviews. Change Orders includes Preview impact on pending requests. Both use the exact same employee-scoped loaders as Ask DPG; no new mutation controls, auto-shift, assignment or approval bypass. UI checks remain pending.
