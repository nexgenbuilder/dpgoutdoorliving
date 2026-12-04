import { test } from "node:test";
import assert from "node:assert/strict";
import { extractionGatewayKey, type ExtractionPurpose } from "./extraction-policy.ts";

const all = { DPG_PAID_AI_ENABLED: "yes", DPG_RECEIPT_AI_ENABLED: "yes", DPG_TIMESHEET_AI_ENABLED: "yes", LOVABLE_API_KEY: "synthetic" };

test("legacy and unknown purposes remain denied even when all extraction flags are on", () => {
  for (const purpose of [undefined, "chat", "voice", "transcription", "agreement", "media", "material"] as const) {
    assert.throws(() => extractionGatewayKey(all, purpose as ExtractionPurpose | undefined), /Native conversational AI is retired/);
  }
});

test("each retained workflow needs the master switch and its own explicit opt-in", () => {
  for (const purpose of ["receipt", "timesheet"] as const) {
    for (const flag of [undefined, "no", "true", ""]) {
      assert.throws(() => extractionGatewayKey({ ...all, DPG_PAID_AI_ENABLED: flag }, purpose), /Paid AI is disabled/);
      const ownFlag = purpose === "receipt" ? "DPG_RECEIPT_AI_ENABLED" : "DPG_TIMESHEET_AI_ENABLED";
      assert.throws(() => extractionGatewayKey({ ...all, [ownFlag]: flag }, purpose), /Document recognition is disabled/);
    }
    assert.equal(extractionGatewayKey(all, purpose), "synthetic");
  }
});

test("one workflow's permission cannot authorize the other", () => {
  assert.equal(extractionGatewayKey({ ...all, DPG_TIMESHEET_AI_ENABLED: "no" }, "receipt"), "synthetic");
  assert.equal(extractionGatewayKey({ ...all, DPG_RECEIPT_AI_ENABLED: "no" }, "timesheet"), "synthetic");
});

test("no provider key is returned if it is missing", () => {
  assert.throws(() => extractionGatewayKey({ ...all, LOVABLE_API_KEY: undefined }, "receipt"), /provider key is missing/);
});
