import {useState} from "react";
import {useQuery,useMutation} from "@tanstack/react-query";
import {useServerFn} from "@tanstack/react-start";
import {supabase} from "@/integrations/supabase/client";
import {useCanWrite} from "@/lib/os-permissions";
import {useOsSession} from "@/lib/os-session";
import {extractReceiptFn} from "@/lib/receipts/receipt-intake.functions";
import {emptyReceiptItem,reviewReceipt,type ReceiptDraft,type ReceiptItem} from "@/lib/receipts/receipt-review";
import {loadExpenseProjects} from "@/lib/expense-attribution";
import {OsCard,OsSectionTitle,OsField,money} from "./os-ui";
import {OsButton,OsInput,OsSelect} from "./os-form";
const blank=():ReceiptDraft=>({vendor:null,date:null,receiptNumber:null,currency:null,items:[emptyReceiptItem()],subtotal:null,tax:null,discount:null,otherCharges:null,total:null,warnings:[]});
function encode(file:File):Promise<string>{return new Promise((resolve,reject)=>{const reader=new FileReader();reader.onerror=()=>reject(Error("Unable to read image."));reader.onload=()=>{const data=String(reader.result).split(",")[1];if(!data)reject(Error("Image is empty."));else resolve(data);};reader.readAsDataURL(file);});}
export function ReceiptIntake(){
 const {data:session}=useOsSession(),permission=useCanWrite("finance"),extract=useServerFn(extractReceiptFn);
 const projects=useQuery({queryKey:["expense-projects",session?.userId],enabled:permission.data===true&&!!session?.userId,queryFn:()=>loadExpenseProjects(supabase)});
 const [file,setFile]=useState<File|null>(null),[draft,setDraft]=useState<ReceiptDraft>(blank),[project,setProject]=useState(""),[category,setCategory]=useState("");
 const review=reviewReceipt(draft);
 const scan=useMutation({mutationFn:async()=>{
   if(!file||file.size>4*1024*1024||!["image/jpeg","image/png","image/webp"].includes(file.type))throw Error("Choose a JPEG, PNG or WebP image up to 4 MB.");
   const {data}=await supabase.auth.getSession();if(!data.session)throw Error("Sign in again.");
   return extract({data:{mime:file.type as "image/jpeg"|"image/png"|"image/webp",base64:await encode(file)},headers:{Authorization:"Bearer "+data.session.access_token}});
 },onSuccess:setDraft});
 const updateItem=(index:number,key:keyof ReceiptItem,value:string)=>setDraft(d=>({...d,items:d.items.map((i,n)=>n===index?{...i,[key]:key==="description"?value:value||null}:i)}));
 const set=(key:"vendor"|"date"|"receiptNumber"|"currency"|"subtotal"|"tax"|"discount"|"otherCharges"|"total",value:string)=>setDraft(d=>({...d,[key]:value||null}));
 if(permission.data!==true)return null;
 return <OsCard className="mb-5 space-y-4">
 <OsSectionTitle>Itemized receipt intake — review draft</OsSectionTitle>
 <p className="text-sm text-muted-foreground">Scan a receipt photo or enter every purchase line manually. AI output is editable and must be checked against the original. This review does not post an expense or retain the original file.</p>
 <div className="flex flex-wrap items-end gap-3"><OsInput label="Receipt image" type="file" accept="image/jpeg,image/png,image/webp" disabled={scan.isPending} onChange={e=>{setFile(e.target.files?.[0]??null);scan.reset();}}/><OsButton disabled={!file||scan.isPending} onClick={()=>scan.mutate()}>{scan.isPending?"Reading receipt…":"Extract itemized receipt"}</OsButton></div>
 {scan.error&&<p role="alert" className="text-sm text-destructive">{scan.error.message}</p>}
 {draft.warnings.length>0&&<div className="text-sm text-accent">{draft.warnings.map((w,i)=><p key={i}>{w}</p>)}</div>}
 <fieldset disabled={scan.isPending} className="space-y-4">
 <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
 <OsInput label="Vendor" value={draft.vendor??""} onChange={e=>set("vendor",e.target.value)}/>
 <OsInput label="Receipt date" type="date" value={draft.date??""} onChange={e=>set("date",e.target.value)}/>
 <OsInput label="Receipt / invoice number" value={draft.receiptNumber??""} onChange={e=>set("receiptNumber",e.target.value)}/>
 <OsInput label="Currency (USD)" value={draft.currency??""} maxLength={3} onChange={e=>set("currency",e.target.value.toUpperCase())}/>
 </div>
 <div className="space-y-2">{draft.items.map((i,n)=><div key={n} className="grid gap-2 rounded-lg border p-3 sm:grid-cols-2 lg:grid-cols-4">
 <OsInput label={"Item "+(n+1)+" description"} value={i.description} onChange={e=>updateItem(n,"description",e.target.value)}/>
 <OsInput label="SKU / item code" value={i.sku??""} onChange={e=>updateItem(n,"sku",e.target.value)}/>
 <OsInput label="Quantity" inputMode="decimal" value={i.quantity??""} onChange={e=>updateItem(n,"quantity",e.target.value)}/>
 <OsInput label="Unit" value={i.unit??""} onChange={e=>updateItem(n,"unit",e.target.value)}/>
 <OsInput label="Unit price" inputMode="decimal" value={i.unitPrice??""} onChange={e=>updateItem(n,"unitPrice",e.target.value)}/>
 <OsInput label="Printed line total" inputMode="decimal" value={i.lineTotal??""} onChange={e=>updateItem(n,"lineTotal",e.target.value)}/>
 <OsButton variant="ghost" onClick={()=>setDraft(d=>({...d,items:d.items.filter((_,j)=>j!==n)}))}>Remove line</OsButton></div>)}</div>
 <OsButton variant="ghost" disabled={draft.items.length>=200} onClick={()=>setDraft(d=>({...d,items:[...d.items,emptyReceiptItem()]}))}>Add purchase line</OsButton>
 <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-5">{(["subtotal","tax","discount","otherCharges","total"] as const).map(k=><OsInput key={k} label={({subtotal:"Printed subtotal",tax:"Tax",discount:"Receipt-level discount",otherCharges:"Other charges",total:"Printed total"})[k]} inputMode="decimal" value={draft[k]??""} onChange={e=>set(k,e.target.value)}/>)}</div>
 <div className="grid gap-3 sm:grid-cols-2"><OsSelect label="Proposed expense attribution" value={project} onChange={e=>setProject(e.target.value)} disabled={projects.isLoading||!!projects.error}><option value="">Choose attribution</option><option value="company">Company expense (no project)</option>{projects.data?.map(p=><option key={p.id} value={p.id}>{p.project_code} · {p.name} ({p.status})</option>)}</OsSelect><OsInput label="Proposed expense category" value={category} onChange={e=>setCategory(e.target.value)}/></div>
 </fieldset>
 {projects.error&&<p role="alert" className="text-sm text-destructive">Unable to load project choices.</p>}
 <div className="grid gap-3 sm:grid-cols-3"><OsField label="Item subtotal" value={review.itemSubtotal===null?"Needs review":money(review.itemSubtotal)}/><OsField label="Calculated total" value={review.expectedTotal===null?"Needs review":money(review.expectedTotal)}/><OsField label="Difference" value={review.difference===null?"Unknown":money(review.difference)}/></div>
 {review.issues.map(issue=><p key={issue} className="text-sm text-muted-foreground">{issue}</p>)}
 <p className="text-sm font-medium">{review.valid&&project&&category.trim()?"Amounts reconcile; proposed attribution selected. Review against original before posting in the future intake workflow.":"Draft needs review and attribution."}</p>
 <p className="text-xs text-muted-foreground">No expense is saved from this draft. Private receipt retention and transactional line-item posting are the next increment. Selecting another tab discards this local draft.</p>
 </OsCard>;
}
