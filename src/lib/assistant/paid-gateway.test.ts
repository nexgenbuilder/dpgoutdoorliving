import { afterEach, expect, it, vi } from "vitest";
import { lovableApiKey } from "./gateway.server";

afterEach(() => vi.unstubAllEnvs());

it("requires explicit workflow-specific release and never re-enables conversational AI", () => {
  vi.stubEnv("LOVABLE_API_KEY", "synthetic-provider-key");
  vi.stubEnv("DPG_RECEIPT_AI_ENABLED", "yes");
  vi.stubEnv("DPG_TIMESHEET_AI_ENABLED", "yes");
  for (const flag of ["", "no", "true"]) {
    vi.stubEnv("DPG_PAID_AI_ENABLED", flag);
    expect(() => lovableApiKey("receipt")).toThrow("Paid AI is disabled");
    expect(() => lovableApiKey("timesheet")).toThrow("Paid AI is disabled");
  }
  vi.stubEnv("DPG_PAID_AI_ENABLED", "yes");
  expect(() => lovableApiKey()).toThrow("Native conversational AI is retired");
  expect(lovableApiKey("receipt")).toBe("synthetic-provider-key");
  expect(lovableApiKey("timesheet")).toBe("synthetic-provider-key");
  vi.stubEnv("DPG_TIMESHEET_AI_ENABLED", "no");
  expect(() => lovableApiKey("timesheet")).toThrow("Document recognition is disabled");
  expect(lovableApiKey("receipt")).toBe("synthetic-provider-key");
});
