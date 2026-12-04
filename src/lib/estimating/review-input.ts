import type { BusinessOperationContext } from "../agent-core/context.server";
import { readCompleteRows } from "../agent-core/complete-rows";
import { buildEstimateInput } from "./input";
import type { EstimateCostLineRow } from "./data";

/** Complete employee-visible inputs, shared by estimate simulations. */
export async function loadReviewInput(db: BusinessOperationContext["supabase"], versionId: string) {
  const v = await db.from("estimate_versions").select("id,estimate_id,status,selling_price,updated_at").eq("id",versionId).maybeSingle();
  if (v.error) throw new Error("Unable to read estimate version.");
  if (!v.data) return null;
  const [scopes, lines, factors] = await Promise.all([
    readCompleteRows((from,to)=>db.from("estimate_scopes").select("*",{count:"exact"}).eq("version_id",versionId).order("id").range(from,to)),
    readCompleteRows((from,to)=>db.from("estimate_cost_lines").select("*,estimate_scopes!inner(version_id)",{count:"exact"}).eq("estimate_scopes.version_id",versionId).order("id").range(from,to)),
    readCompleteRows((from,to)=>db.from("estimate_factor_applications").select("*",{count:"exact"}).eq("version_id",versionId).order("sort_order").order("id").range(from,to)),
  ]);
  if (lines.some(l=>!scopes.some(s=>s.id===l.scope_id))) throw new Error("Estimate changed during review; retry.");
  return { version:v.data, scopes, lines, input:buildEstimateInput(scopes, lines.map(l=>({...l,rate_snapshot: (l.rate_snapshot ?? {}) as EstimateCostLineRow["rate_snapshot"]})), factors, Number(v.data.selling_price)) };
}
