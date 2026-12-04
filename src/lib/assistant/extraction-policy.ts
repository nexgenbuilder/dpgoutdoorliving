/** Native model access is restricted to reviewed document extraction workflows.
 * External agents use the business-operation gateway, not this provider key. */
export type ExtractionPurpose = "receipt" | "timesheet";

export function extractionGatewayKey(
  env: Readonly<Record<string, string | undefined>>,
  purpose?: ExtractionPurpose,
): string {
  if (purpose !== "receipt" && purpose !== "timesheet") {
    throw new Error("Native conversational AI is retired. Use Agent Center and your external assistant.");
  }
  if (env["DPG_PAID_AI_ENABLED"] !== "yes") throw new Error("Paid AI is disabled.");
  const feature = purpose === "receipt" ? "DPG_RECEIPT_AI_ENABLED" : "DPG_TIMESHEET_AI_ENABLED";
  if (env[feature] !== "yes") throw new Error("Document recognition is disabled for this workflow.");
  const key = env["LOVABLE_API_KEY"];
  if (!key) throw new Error("Document recognition provider key is missing on the server.");
  return key;
}
