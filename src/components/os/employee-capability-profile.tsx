import {useQuery} from "@tanstack/react-query";
import {supabase} from "@/integrations/supabase/client";
import {useOsSession} from "@/lib/os-session";
import {EMPLOYEE_PACKS,EMPLOYEE_ROLES,recognizedRoles,allowedEmployeeOperations} from "@/lib/agent-core/employee-packs";
import {OPERATION_METADATA} from "@/lib/agent-core/metadata";
import {OsCard,OsSectionTitle} from "./os-ui";
import {OsButton} from "./os-form";
export function useEmployeeCapabilityPreview(){
 const {data:session}=useOsSession();
 return useQuery({queryKey:["employee-capability-preview",session?.userId],enabled:!!session?.userId,retry:false,staleTime:0,queryFn:async()=>{
  const auth=await supabase.auth.getUser();
  if(auth.error||!auth.data.user||auth.data.user.id!==session?.userId)throw Error("Sign in again.");
  const id=auth.data.user.id;
  const [profile,roles]=await Promise.all([supabase.from("profiles").select("is_active").eq("id",id).maybeSingle(),supabase.from("user_roles").select("role").eq("user_id",id)]);
  if(profile.error||roles.error||profile.data?.is_active!==true)throw Error("Active employee permissions unavailable.");
  const packs=recognizedRoles((roles.data??[]).map(r=>String(r.role)));
  return {packs,operations:allowedEmployeeOperations(packs),examples:[...new Set(packs.flatMap(r=>EMPLOYEE_PACKS[r].examples))]};
 }});
}
export function EmployeeCapabilityProfile({onExample}:{onExample:(text:string)=>void}){
 const q=useEmployeeCapabilityPreview();
 const r=q.data;
 return <OsCard className="space-y-3"><OsSectionTitle>Your agent capability profile</OsSectionTitle>
 {q.error?<p role="alert" className="text-sm text-destructive">{q.error.message}</p>:!r?<p className="text-sm text-muted-foreground">Employee capabilities not yet verified.</p>:r.packs.length===0?<p className="text-sm text-muted-foreground">No approved role pack is assigned. Ask your administrator to review your account.</p>:<>
 <div className="grid gap-2 sm:grid-cols-2">{r.packs.map(role=><div key={role} className="rounded-lg border p-3"><p className="font-medium">{EMPLOYEE_PACKS[role].title}</p><p className="text-xs text-muted-foreground">{EMPLOYEE_PACKS[role].focus}</p></div>)}</div>
 <p className="text-xs text-muted-foreground">{r.operations.length} registered operation capabilities. Actual execution rechecks active profile, role and existing database permissions.</p>
 <div className="flex flex-wrap gap-2">{r.examples.slice(0,6).map(v=><OsButton key={v} variant="ghost" onClick={()=>onExample(v)}>{v}</OsButton>)}</div>
 <details><summary className="cursor-pointer text-sm font-medium">View operation capabilities</summary><div className="mt-2 grid gap-2 sm:grid-cols-2">{r.operations.map(n=><div key={n} className="rounded border p-2 text-xs"><strong>{n.replaceAll("_"," ")}</strong><p className="text-muted-foreground">{OPERATION_METADATA[n as keyof typeof OPERATION_METADATA].risk==="approval"?"Existing approval required":"Read only"}</p></div>)}</div></details>
 </>}
 <OsButton variant="ghost" disabled={q.isFetching} onClick={()=>void q.refetch()}>Refresh capability profile</OsButton>
 <p className="text-xs text-muted-foreground">Internal Ask DPG only. External employee agent connections are not enabled by this profile.</p></OsCard>;
}
export function EmployeePackCatalog(){
 return <OsCard className="space-y-3"><OsSectionTitle>Employee capability packs</OsSectionTitle>
 <p className="text-sm text-muted-foreground">Reference policy for internal Ask DPG. This catalog does not assign roles or issue credentials. External connections remain limited to the designated owner pilot.</p>
 <div className="grid gap-3 lg:grid-cols-2">{EMPLOYEE_ROLES.map(role=>{
 const pack=EMPLOYEE_PACKS[role],operations=allowedEmployeeOperations([role]),writes=operations.filter(n=>OPERATION_METADATA[n as keyof typeof OPERATION_METADATA].risk==="approval");
 return <details key={role} className="rounded-lg border p-3"><summary className="cursor-pointer"><strong>{pack.title}</strong><p className="mt-1 text-xs text-muted-foreground">{operations.length-writes.length} reads · {writes.length} approval-gated actions</p></summary><p className="mt-2 text-sm">{pack.focus}</p><p className="mt-2 text-xs">{operations.map(n=>n.replaceAll("_"," ")).join(" · ")}</p></details>;
 })}</div>
 <p className="text-xs text-muted-foreground">Roles are existing authenticated account roles, not job-title guesses. Office-manager and executive-assistant responsibilities need individual least-privilege review before onboarding.</p>
 </OsCard>;
}
