import { createFileRoute, Outlet, redirect } from "@tanstack/react-router";

// Old bookmarks and contextual Ask DPG links go to the external Agent Center.
// Stored conversations remain intact; no historical data is deleted.
export const Route = createFileRoute("/_authenticated/os/ask")({
  staticData: { sitemap: false },
  beforeLoad: () => {
    throw redirect({ to: "/os/agents" });
  },
  component: Outlet,
});
