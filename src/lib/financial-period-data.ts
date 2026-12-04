import type {BusinessOperationContext} from "./agent-core/context.server";
import {readCompleteRows} from "./agent-core/complete-rows";
import {buildPeriodReport,validatePeriod,type Period} from "./financial-period";
type Db=BusinessOperationContext["supabase"];
export async function loadFinancialPeriod(db:Db,period:Period,now=new Date()){
 validatePeriod(period,now);
 const user=await db.auth.getUser();
 if(user.error||!user.data.user)throw Error("Sign in again.");
 const [profile,allowed]=await Promise.all([db.from("profiles").select("is_active").eq("id",user.data.user.id).maybeSingle(),db.rpc("can_write",{_module:"finance"})]);
 if(profile.error||allowed.error||profile.data?.is_active!==true||allowed.data!==true)throw Error("Active finance management permission required.");
 const [projects,invoices,payments,expenses,changes]=await Promise.all([
 readCompleteRows((from,to)=>db.from("projects").select("id,name,project_code,status,contract_value,estimated_cost",{count:"exact"}).order("id").range(from,to)),
 readCompleteRows((from,to)=>db.from("invoices").select("id,invoice_number,project_id,total,status,due_date,issue_date",{count:"exact"}).order("id").range(from,to)),
 readCompleteRows((from,to)=>db.from("payments").select("id,invoice_id,project_id,amount,payment_date",{count:"exact"}).order("id").range(from,to)),
 readCompleteRows((from,to)=>db.from("expenses").select("id,project_id,category,expense_date,amount,receipt_url",{count:"exact"}).order("id").range(from,to)),
 readCompleteRows((from,to)=>db.from("change_orders").select("id,project_id,status,amount,cost_impact",{count:"exact"}).order("id").range(from,to))]);
 return buildPeriodReport({projects,invoices,payments,expenses,changes},period,now);
}
