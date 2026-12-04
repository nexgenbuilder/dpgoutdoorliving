# Sprint 7.1 — construction briefing
Independent branch from integrated main 5482e45; Sprint 6.2 remains draft PR #9. Reconcile shared registry, prompt and test counts on eventual integration.
- Named project and live portfolio briefings use counted pagination of current tasks, milestones, material allocations and change orders. Material needs uses current ledger only, not the legacy requirements table. Missing schema fails explicitly.
- Pacific date-based exceptions, prioritized work, allocation gaps by responsibility, pending changes, missing approved change costs. No combined quantities across units, invented delivery status or schedule forecast. Portfolio totals complete up to the 500-project cap; detail limited to 30.
- Existing project overview and new Construction briefing card use same logic. No additional mutation, migration, external allowlist change, deployment or hosted changes.
- Regression source added, full build/typecheck/tests/browser checks not executed. Future work: shared schedule editing with approval, verified subcontractor assignments, change-order recommendation previews and construction progress handoffs.

- Portfolio command center added to the existing Projects index. Shows live project counts, recorded target exceptions, overdue work, DPG allocation gaps and ranked project exceptions. Counted pagination fixture covers page two and missing-table errors. Existing financial totals elsewhere on project pages are unchanged by this increment.
