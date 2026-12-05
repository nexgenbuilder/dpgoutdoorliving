-- 0035_agent_private
create schema dpg_agent_private;
--> statement-breakpoint
revoke all on schema dpg_agent_private from public, anon, authenticated;
--> statement-breakpoint
create table dpg_agent_private.connections (
  id uuid primary key,
  employee_id uuid not null,
  provider text not null check (provider in ('muse','dots','claude','other')),
  label text not null check (char_length(label) between 1 and 100),
  scopes text[] not null check (cardinality(scopes) > 0),
  status text not null check (status in ('active','suspended','revoked')),
  revision integer not null default 1 check (revision > 0),
  expires_at timestamptz not null,
  created_at timestamptz not null default now(),
  check (expires_at > created_at),
  unique(id, employee_id)
);
--> statement-breakpoint
create index on dpg_agent_private.connections (employee_id);
--> statement-breakpoint
create table dpg_agent_private.credentials (
  id uuid primary key,
  connection_id uuid not null references dpg_agent_private.connections(id),
  digest text not null check (digest ~ '^[0-9a-f]{64}$'),
  expires_at timestamptz not null,
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  check (expires_at > created_at)
);
--> statement-breakpoint
create unique index one_unrevoked_credential_per_connection
  on dpg_agent_private.credentials(connection_id) where revoked_at is null;
--> statement-breakpoint
create table dpg_agent_private.execution_events (
  id bigint generated always as identity primary key,
  execution_id uuid not null,
  connection_id uuid not null references dpg_agent_private.connections(id),
  employee_id uuid not null,
  operation text not null,
  phase text not null check (phase in ('started','completed','failed')),
  created_at timestamptz not null default now(),
  unique(execution_id, phase),
  foreign key (connection_id, employee_id) references dpg_agent_private.connections(id, employee_id)
);
--> statement-breakpoint
create unique index one_terminal_event_per_execution
  on dpg_agent_private.execution_events(execution_id) where phase in ('completed','failed');
--> statement-breakpoint
create index execution_events_connection_time
  on dpg_agent_private.execution_events(connection_id, created_at desc);
--> statement-breakpoint
create table dpg_agent_private.request_buckets (
  connection_id uuid not null references dpg_agent_private.connections(id),
  bucket_start timestamptz not null,
  request_count integer not null check (request_count between 1 and 60),
  primary key(connection_id, bucket_start)
);
--> statement-breakpoint
create table dpg_agent_private.delegations (
  connection_id uuid primary key,
  employee_id uuid not null,
  session_id uuid not null,
  connection_revision integer not null check(connection_revision > 0),
  ciphertext text not null check(char_length(ciphertext) between 39 and 23000),
  expires_at timestamptz not null,
  updated_at timestamptz not null default now(),
  foreign key(connection_id, employee_id) references dpg_agent_private.connections(id, employee_id)
);
--> statement-breakpoint
create index delegation_expiry on dpg_agent_private.delegations(expires_at);
--> statement-breakpoint
alter table dpg_agent_private.delegations enable row level security;
--> statement-breakpoint
alter table dpg_agent_private.request_buckets enable row level security;
--> statement-breakpoint
alter table dpg_agent_private.connections enable row level security;
--> statement-breakpoint
alter table dpg_agent_private.credentials enable row level security;
--> statement-breakpoint
alter table dpg_agent_private.execution_events enable row level security;
--> statement-breakpoint
revoke all on all tables in schema dpg_agent_private from public, anon, authenticated;
--> statement-breakpoint
revoke all on all sequences in schema dpg_agent_private from public, anon, authenticated;
--> statement-breakpoint
create role dpg_agent_metadata nologin nosuperuser nocreatedb nocreaterole nobypassrls;
--> statement-breakpoint
grant usage on schema dpg_agent_private to dpg_agent_metadata;
--> statement-breakpoint
grant select, insert on dpg_agent_private.connections to dpg_agent_metadata;
--> statement-breakpoint
grant update(status, revision) on dpg_agent_private.connections to dpg_agent_metadata;
--> statement-breakpoint
grant select, insert on dpg_agent_private.credentials to dpg_agent_metadata;
--> statement-breakpoint
grant update(revoked_at) on dpg_agent_private.credentials to dpg_agent_metadata;
--> statement-breakpoint
grant select, insert on dpg_agent_private.execution_events to dpg_agent_metadata;
--> statement-breakpoint
grant usage, select on all sequences in schema dpg_agent_private to dpg_agent_metadata;
--> statement-breakpoint
grant select, insert on dpg_agent_private.request_buckets to dpg_agent_metadata;
--> statement-breakpoint
grant update(request_count) on dpg_agent_private.request_buckets to dpg_agent_metadata;
--> statement-breakpoint
grant select, insert, delete on dpg_agent_private.delegations to dpg_agent_metadata;
--> statement-breakpoint
grant update(session_id, connection_revision, ciphertext, expires_at, updated_at) on dpg_agent_private.delegations to dpg_agent_metadata;
--> statement-breakpoint
create policy metadata_delegations on dpg_agent_private.delegations
  for all to dpg_agent_metadata using (true) with check (true);
--> statement-breakpoint
create policy metadata_connections on dpg_agent_private.connections
  for all to dpg_agent_metadata using (true) with check (true);
--> statement-breakpoint
create policy metadata_credentials on dpg_agent_private.credentials
  for all to dpg_agent_metadata using (true) with check (true);
--> statement-breakpoint
create policy metadata_audit_read on dpg_agent_private.execution_events
  for select to dpg_agent_metadata using (true);
--> statement-breakpoint
create policy metadata_audit_insert on dpg_agent_private.execution_events
  for insert to dpg_agent_metadata with check (true);
--> statement-breakpoint
create policy metadata_request_buckets on dpg_agent_private.request_buckets
  for all to dpg_agent_metadata using (true) with check (true);

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('1d00ff7b89b61c55fe7deb8524b6a933e5122dfc4f3d16f7f64feb30c5541c8d', 1796342400023);

-- 0036_agent_session_grants
grant usage on schema auth to dpg_agent_metadata;
--> statement-breakpoint
grant select(id,deleted_at,is_anonymous,banned_until) on auth.users to dpg_agent_metadata;
--> statement-breakpoint
grant select(id,user_id,not_after,created_at) on auth.sessions to dpg_agent_metadata;
--> statement-breakpoint
grant usage on schema public to dpg_agent_metadata;
--> statement-breakpoint
grant select(user_id,role) on public.user_roles to dpg_agent_metadata;
--> statement-breakpoint
create policy dpg_agent_metadata_owner_lookup on public.user_roles
  for select to dpg_agent_metadata using (role::text='owner_admin');

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('5eebb310c1021167612bd383c17543f856c62900e3178eba73ab99485ccd9e00', 1796342400024);

-- 0037_agent_owner_visibility
-- Empty until the platform administrator authorizes one existing employee.
CREATE TABLE dpg_agent_private.pilot_owner (
  singleton boolean PRIMARY KEY DEFAULT true CHECK (singleton),
  employee_id uuid NOT NULL
);
--> statement-breakpoint
ALTER TABLE dpg_agent_private.pilot_owner ENABLE ROW LEVEL SECURITY;
--> statement-breakpoint
REVOKE ALL ON dpg_agent_private.pilot_owner FROM PUBLIC, anon, authenticated, dpg_agent_metadata;
--> statement-breakpoint
GRANT SELECT(employee_id) ON dpg_agent_private.pilot_owner TO dpg_agent_metadata;
--> statement-breakpoint
CREATE POLICY metadata_designated_owner ON dpg_agent_private.pilot_owner
  FOR SELECT TO dpg_agent_metadata USING (true);
--> statement-breakpoint
GRANT SELECT(id,is_active) ON public.profiles TO dpg_agent_metadata;
--> statement-breakpoint
CREATE POLICY metadata_owner_profile ON public.profiles FOR SELECT TO dpg_agent_metadata
  USING (is_active AND id IN (SELECT employee_id FROM dpg_agent_private.pilot_owner));
--> statement-breakpoint
ALTER POLICY dpg_agent_metadata_owner_lookup ON public.user_roles
  USING (role::text='owner_admin' AND user_id IN (SELECT employee_id FROM dpg_agent_private.pilot_owner));
--> statement-breakpoint
CREATE POLICY metadata_owner_identity ON auth.users FOR SELECT TO dpg_agent_metadata
  USING (id IN (SELECT employee_id FROM dpg_agent_private.pilot_owner));
--> statement-breakpoint
CREATE POLICY metadata_owner_session ON auth.sessions FOR SELECT TO dpg_agent_metadata
  USING (user_id IN (SELECT employee_id FROM dpg_agent_private.pilot_owner)
     AND created_at BETWEEN now()-interval '15 minutes' AND now()
     AND (not_after IS NULL OR not_after>now()));

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('67bdaf51cbda24cf1053eb7027aaa8f335c7e8010a4ab6e6e563e8612ccb6b01', 1796342400025);

-- 0038_profile_activation_guard
-- RLS's original self-update policy allows profile edits, not self-reactivation.
-- Preserve normal profile edits and the Auth signup trigger (which runs as its owner).
CREATE OR REPLACE FUNCTION public.guard_profile_activation() RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE actor uuid := auth.uid();
BEGIN
  IF current_user = 'authenticated' THEN
    IF TG_OP='UPDATE' THEN
      IF NEW.id IS DISTINCT FROM OLD.id THEN RAISE EXCEPTION 'Profile identity cannot change.'; END IF;
      IF NEW.is_active IS NOT DISTINCT FROM OLD.is_active THEN RETURN NEW; END IF;
      IF OLD.id=actor THEN RAISE EXCEPTION 'An employee cannot change their own activation state.'; END IF;
    ELSIF TG_OP='INSERT' THEN
      IF NEW.id=actor THEN RAISE EXCEPTION 'An employee cannot recreate their own profile.'; END IF;
    ELSE
      IF OLD.id=actor THEN RAISE EXCEPTION 'An employee cannot delete their own profile.'; END IF;
    END IF;
    IF actor IS NULL OR NOT COALESCE(public.is_admin(),false) OR
      NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=actor AND is_active) THEN
      RAISE EXCEPTION 'An active administrator must manage employee activation.';
    END IF;
  END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; END IF;
  RETURN NEW;
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION public.guard_profile_activation() FROM PUBLIC, anon;
--> statement-breakpoint
CREATE TRIGGER guard_profile_activation BEFORE INSERT OR UPDATE OR DELETE ON public.profiles
FOR EACH ROW EXECUTE FUNCTION public.guard_profile_activation();

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('2bee89db16b12a99a9c08a94da46649e964a10c71bdd6b94251d428a55258371', 1796342400026);

-- 0039_reviewed_catalog_rate
-- Preserve the existing human estimating permission model. Never expose this RPC as an agent tool.
-- Every child write already serializes on the estimate version (migration 0003).
CREATE OR REPLACE FUNCTION public.apply_reviewed_catalog_rate(
  _version_id uuid, _scope_id uuid, _line_id uuid,
  _version_revision timestamptz, _scope_revision timestamptz, _line_revision timestamptz,
  _quote jsonb, _review_state jsonb
) RETURNS uuid LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  actor uuid := auth.uid();
  v public.estimate_versions%ROWTYPE;
  s public.estimate_scopes%ROWTYPE;
  l public.estimate_cost_lines%ROWTYPE;
  actual jsonb;
  scope_revisions jsonb;
  line_revisions jsonb;
  factor_state jsonb;
  today date := (now() AT TIME ZONE 'UTC')::date;
  kind text := _quote->>'kind';
  rate_id uuid := (_quote->>'id')::uuid;
BEGIN
  IF actor IS NULL OR NOT COALESCE(public.can_write('estimating'),false) OR
      NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=actor AND is_active) THEN
    RAISE EXCEPTION 'Active estimating permission is required.';
  END IF;
  SELECT * INTO v FROM public.estimate_versions WHERE id=_version_id FOR UPDATE;
  IF NOT FOUND OR v.status NOT IN ('DRAFT','IN_REVIEW') OR v.updated_at IS DISTINCT FROM _version_revision THEN
    RAISE EXCEPTION 'Estimate version changed or is locked; review again.';
  END IF;
  SELECT * INTO s FROM public.estimate_scopes WHERE id=_scope_id AND version_id=_version_id FOR UPDATE;
  IF NOT FOUND OR s.commercial_class='EXCLUDED' OR s.updated_at IS DISTINCT FROM _scope_revision THEN
    RAISE EXCEPTION 'Scope changed or is excluded; review again.';
  END IF;
  SELECT * INTO l FROM public.estimate_cost_lines WHERE id=_line_id AND scope_id=_scope_id FOR UPDATE;
  IF NOT FOUND OR l.updated_at IS DISTINCT FROM _line_revision OR l.line_type IS DISTINCT FROM kind OR l.responsibility<>'DPG' THEN
    RAISE EXCEPTION 'Cost line changed; review again.';
  END IF;

  -- Compare the complete saved calculation inputs while the parent is locked.
  SELECT COALESCE(jsonb_object_agg(id::text,updated_at),'{}'::jsonb) INTO scope_revisions
    FROM public.estimate_scopes WHERE version_id=_version_id;
  SELECT COALESCE(jsonb_object_agg(cl.id::text,cl.updated_at),'{}'::jsonb) INTO line_revisions
    FROM public.estimate_cost_lines cl JOIN public.estimate_scopes sc ON sc.id=cl.scope_id WHERE sc.version_id=_version_id;
  SELECT COALESCE(jsonb_object_agg(id::text,jsonb_build_array(scope_id,cost_line_id,name,factor_type,value,calculation_mode,applies_to,sort_order)),'{}'::jsonb)
    INTO factor_state FROM public.estimate_factor_applications WHERE version_id=_version_id;
  IF jsonb_typeof(_review_state->'scopes') IS DISTINCT FROM 'object' OR
     jsonb_typeof(_review_state->'lines') IS DISTINCT FROM 'object' OR
     jsonb_typeof(_review_state->'factors') IS DISTINCT FROM 'object' THEN
    RAISE EXCEPTION 'Complete preview required.';
  END IF;
  IF scope_revisions IS DISTINCT FROM (SELECT COALESCE(jsonb_object_agg(key,value::timestamptz),'{}'::jsonb) FROM jsonb_each_text(_review_state->'scopes')) OR
     line_revisions IS DISTINCT FROM (SELECT COALESCE(jsonb_object_agg(key,value::timestamptz),'{}'::jsonb) FROM jsonb_each_text(_review_state->'lines')) OR
     factor_state IS DISTINCT FROM (_review_state->'factors') THEN
    RAISE EXCEPTION 'Estimate calculation inputs changed; review again.';
  END IF;

  -- Lock and re-read the catalog record and its active parent(s). JSON equality
  -- binds the chosen rate, unit, provenance, effective dates and burden to the preview.
  IF kind='MATERIAL' THEN
    SELECT jsonb_build_object('id',r.id,'kind',kind,'entityId',r.material_id,'vendorId',r.vendor_id,'unit',r.unit_code,
      'rate',r.cost_per_unit,'burden',0,'effective',r.effective_date,'expires',r.expiration_date,
      'current',r.is_current,'active',m.is_active AND ve.is_active,'method',NULL)
      INTO actual FROM public.vendor_material_rates r JOIN public.materials m ON m.id=r.material_id
      JOIN public.vendors ve ON ve.id=r.vendor_id WHERE r.id=rate_id FOR SHARE OF r,m,ve;
    IF l.material_id IS NOT NULL AND l.material_id IS DISTINCT FROM (actual->>'entityId')::uuid THEN RAISE EXCEPTION 'Material mismatch.'; END IF;
  ELSIF kind='LABOR' THEN
    SELECT jsonb_build_object('id',r.id,'kind',kind,'entityId',r.labor_class_id,'vendorId',NULL,'unit',r.unit_code,
      'rate',r.rate,'burden',r.burden_factor,'effective',r.effective_date,'expires',r.expiration_date,
      'current',r.is_current,'active',c.is_active,'method',r.cost_method)
      INTO actual FROM public.labor_rates r JOIN public.labor_classes c ON c.id=r.labor_class_id
      WHERE r.id=rate_id FOR SHARE OF r,c;
    IF l.labor_class_id IS NOT NULL AND l.labor_class_id IS DISTINCT FROM (actual->>'entityId')::uuid THEN RAISE EXCEPTION 'Labor class mismatch.'; END IF;
    IF actual->>'method' IS DISTINCT FROM 'HOURLY' OR l.crew_size<=0 OR l.duration<=0 THEN RAISE EXCEPTION 'Hourly labor and positive crew duration required.'; END IF;
  ELSIF kind='SUBCONTRACT' THEN
    SELECT jsonb_build_object('id',r.id,'kind',kind,'entityId',r.subcontractor_id,'vendorId',NULL,'unit',r.unit_code,
      'rate',r.rate,'burden',0,'effective',r.effective_date,'expires',NULL,
      'current',r.is_current,'active',sc.status='ACTIVE','method',NULL)
      INTO actual FROM public.subcontractor_rates r JOIN public.subcontractors sc ON sc.id=r.subcontractor_id
      WHERE r.id=rate_id FOR SHARE OF r,sc;
    IF l.subcontractor_id IS NOT NULL AND l.subcontractor_id IS DISTINCT FROM (actual->>'entityId')::uuid THEN RAISE EXCEPTION 'Subcontractor mismatch.'; END IF;
  ELSE RAISE EXCEPTION 'Unsupported rate type.';
  END IF;
  IF actual IS NULL OR actual IS DISTINCT FROM _quote OR NOT COALESCE((actual->>'current')::boolean,false)
    OR NOT COALESCE((actual->>'active')::boolean,false) OR actual->>'unit' IS DISTINCT FROM l.unit_code
    OR (actual->>'effective')::date>today OR ((actual->>'expires') IS NOT NULL AND (actual->>'expires')::date<today)
    OR (actual->>'rate')::numeric<=0 OR (actual->>'rate') IN ('NaN','Infinity','-Infinity')
    OR (actual->>'burden')::numeric<0 OR (actual->>'burden') IN ('NaN','Infinity','-Infinity')
    OR (kind<>'LABOR' AND l.quantity<=0) THEN RAISE EXCEPTION 'Rate changed, expired or no longer matches; review again.'; END IF;

  IF l.rate_snapshot @> actual AND l.unit_cost=(actual->>'rate')::numeric AND (kind<>'LABOR' OR l.burden_factor=(actual->>'burden')::numeric) THEN RAISE EXCEPTION 'This rate is already applied.'; END IF;

  UPDATE public.estimate_cost_lines SET
    unit_cost=(actual->>'rate')::numeric,
    burden_factor=CASE WHEN kind='LABOR' THEN (actual->>'burden')::numeric ELSE l.burden_factor END,
    material_id=CASE WHEN kind='MATERIAL' THEN (actual->>'entityId')::uuid ELSE l.material_id END,
    vendor_id=CASE WHEN kind='MATERIAL' THEN (actual->>'vendorId')::uuid ELSE l.vendor_id END,
    labor_class_id=CASE WHEN kind='LABOR' THEN (actual->>'entityId')::uuid ELSE l.labor_class_id END,
    subcontractor_id=CASE WHEN kind='SUBCONTRACT' THEN (actual->>'entityId')::uuid ELSE l.subcontractor_id END,
    basis='VERIFIED', basis_source_ref='Catalog rate '||rate_id::text,
    rate_snapshot=actual||jsonb_build_object('captured_at',now(),'is_current',true,'expiration_date',actual->'expires',
      CASE kind WHEN 'MATERIAL' THEN 'vendor_rate_id' WHEN 'LABOR' THEN 'labor_rate_id' ELSE 'subcontractor_rate_id' END,rate_id)
    WHERE id=_line_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'Rate application failed.'; END IF;
  -- Existing append-only audit surface. Failure rolls back the pricing change too.
  INSERT INTO public.audit_events(actor_id,action,record_type,record_id,record_label,previous_value,new_value)
    VALUES(actor,'APPLY_REVIEWED_CATALOG_RATE','estimate_cost_line',l.id,l.description,
      jsonb_build_object('rate',l.unit_cost,'burden',l.burden_factor,'revision',l.updated_at)::text,
      jsonb_build_object('version_id',v.id,'scope_id',s.id,'quote',actual,'version_revision',v.updated_at,'line_revision',l.updated_at)::text);
  RETURN l.id;
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION public.apply_reviewed_catalog_rate(uuid,uuid,uuid,timestamptz,timestamptz,timestamptz,jsonb,jsonb) FROM PUBLIC, anon;
--> statement-breakpoint
GRANT EXECUTE ON FUNCTION public.apply_reviewed_catalog_rate(uuid,uuid,uuid,timestamptz,timestamptz,timestamptz,jsonb,jsonb) TO authenticated;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('aa4d6d14e5358286cef5e204bdb88a4f70051ad876fb911380e3a6ce6951f08e', 1796342400027);

-- 0040_bind_approval_arguments
-- Original approved arguments remain immutable; also bind conversation and deny expired claims.
CREATE OR REPLACE FUNCTION public.guard_ai_action_request() RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  IF TG_OP='INSERT' THEN
    NEW.requested_at:=now();
    NEW.expires_at:=now()+interval '15 minutes';
    RETURN NEW;
  END IF;
  IF OLD.used_at IS NOT NULL THEN RAISE EXCEPTION 'Approval already used'; END IF;
  IF NEW.requested_at IS DISTINCT FROM OLD.requested_at OR NEW.expires_at IS DISTINCT FROM OLD.expires_at
    OR NEW.tool_call_id IS DISTINCT FROM OLD.tool_call_id OR NEW.tool IS DISTINCT FROM OLD.tool
    OR NEW.user_id IS DISTINCT FROM OLD.user_id OR NEW.conversation_id IS DISTINCT FROM OLD.conversation_id
    OR NEW.args IS DISTINCT FROM OLD.args OR NEW.source IS DISTINCT FROM OLD.source THEN
    RAISE EXCEPTION 'Approval requests are fixed once created';
  END IF;
  IF NEW.used_at IS NOT NULL AND NEW.outcome='approved' AND (OLD.expires_at<=now() OR OLD.args IS NULL) THEN
    RAISE EXCEPTION 'Approval expired or lacks bound arguments';
  END IF;
  RETURN NEW;
END $$;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('38e0930ee270e2133cc403681c4f2766038774a856d3d8cfbd4fa6f38c44fa76', 1796342400028);

-- 0041_receipt_intake
-- Candidate migration 0029: integrate after Sprint 6.2 migrations 0026–0028.
-- Provision the private expense-receipts bucket through the Storage API/dashboard
-- (4 MB limit, JPEG/PNG/WebP only); do not manipulate storage object rows directly.
CREATE TABLE public.expense_receipts (
 expense_id uuid PRIMARY KEY REFERENCES public.expenses(id) ON DELETE RESTRICT,
 storage_path text NOT NULL UNIQUE CHECK (char_length(storage_path) BETWEEN 1 AND 250),
 sha256 text NOT NULL UNIQUE CHECK (sha256 ~ '^[0-9a-f]{64}$'),
 reviewed jsonb NOT NULL CHECK (jsonb_typeof(reviewed)='object'),
 duplicate_acknowledged boolean NOT NULL DEFAULT false,
 created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
 created_at timestamptz NOT NULL DEFAULT now()
);
--> statement-breakpoint
CREATE UNIQUE INDEX expense_receipt_vendor_number_unique ON public.expense_receipts
 (lower(regexp_replace(btrim(reviewed->>'vendor'),'[[:space:]]+',' ','g')),lower(btrim(reviewed->>'receiptNumber')))
 WHERE nullif(btrim(reviewed->>'receiptNumber'),'') IS NOT NULL;
--> statement-breakpoint
ALTER TABLE public.expense_receipts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.expense_receipts FROM PUBLIC,anon,authenticated;
GRANT SELECT,INSERT ON public.expense_receipts TO authenticated;
CREATE POLICY expense_receipts_read ON public.expense_receipts FOR SELECT TO authenticated
 USING(public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY expense_receipts_insert ON public.expense_receipts FOR INSERT TO authenticated
 WITH CHECK(created_by=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
CREATE POLICY expense_receipt_files_read ON storage.objects FOR SELECT TO authenticated
 USING(bucket_id='expense-receipts' AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY expense_receipt_files_insert ON storage.objects FOR INSERT TO authenticated
 WITH CHECK(bucket_id='expense-receipts' AND (storage.foldername(name))[1]=auth.uid()::text
 AND name ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}/[0-9a-f]{64}[.](jpg|png|webp)$'
 AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
CREATE FUNCTION public.validate_expense_receipt() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE
 d jsonb:=NEW.reviewed;
 item jsonb;
 line_sum numeric:=0;
 e public.expenses%ROWTYPE;
 money_pattern text:='^-?[0-9]{1,9}([.][0-9]{1,2})?$';
 k text;
BEGIN
 IF auth.uid() IS NULL OR NEW.created_by IS DISTINCT FROM auth.uid() OR NOT COALESCE(public.can_write('finance'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active) THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 IF NEW.storage_path NOT IN (NEW.created_by::text||'/'||NEW.expense_id::text||'/'||NEW.sha256||'.jpg',NEW.created_by::text||'/'||NEW.expense_id::text||'/'||NEW.sha256||'.png',NEW.created_by::text||'/'||NEW.expense_id::text||'/'||NEW.sha256||'.webp') THEN RAISE EXCEPTION 'Invalid receipt path'; END IF;
 IF NOT EXISTS(SELECT 1 FROM storage.objects WHERE bucket_id='expense-receipts' AND name=NEW.storage_path) THEN RAISE EXCEPTION 'Original receipt unavailable'; END IF;
 IF d->>'currency' IS DISTINCT FROM 'USD' OR coalesce(length(btrim(d->>'vendor')),0) NOT BETWEEN 1 AND 500
 OR coalesce(d->>'date','') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
 OR (d->>'date')::date > (now() AT TIME ZONE 'America/Los_Angeles')::date
 OR length(coalesce(d->>'receiptNumber',''))>500 OR jsonb_typeof(d->'items') IS DISTINCT FROM 'array'
 OR octet_length(d::text)>300000 THEN RAISE EXCEPTION 'Invalid reviewed receipt'; END IF;
 IF jsonb_array_length(d->'items') NOT BETWEEN 1 AND 200 THEN RAISE EXCEPTION 'Review every receipt line'; END IF;
 FOREACH k IN ARRAY ARRAY['tax','discount','otherCharges','total'] LOOP
   IF coalesce(d->>k,'') !~ money_pattern THEN RAISE EXCEPTION 'Confirm receipt totals'; END IF;
 END LOOP;
 IF (d->>'total')::numeric<=0 OR (d->>'discount')::numeric<0 THEN RAISE EXCEPTION 'Invalid total or discount'; END IF;
 FOR item IN SELECT value FROM jsonb_array_elements(d->'items') LOOP
   IF jsonb_typeof(item) IS DISTINCT FROM 'object' OR coalesce(length(btrim(item->>'description')),0) NOT BETWEEN 1 AND 500
   OR coalesce(item->>'lineTotal','') !~ money_pattern
   OR length(coalesce(item->>'sku',''))>500 OR length(coalesce(item->>'unit',''))>500
   OR (item->>'quantity' IS NOT NULL AND (item->>'quantity') !~ '^[0-9]{1,9}([.][0-9]{1,6})?$')
   OR (item->>'unitPrice' IS NOT NULL AND (item->>'unitPrice') !~ money_pattern)
   THEN RAISE EXCEPTION 'Invalid receipt item'; END IF;
   line_sum:=line_sum+(item->>'lineTotal')::numeric;
 END LOOP;
 IF d->>'subtotal' IS NOT NULL AND ((d->>'subtotal') !~ money_pattern OR (d->>'subtotal')::numeric<>line_sum) THEN RAISE EXCEPTION 'Subtotal mismatch'; END IF;
 IF line_sum+(d->>'tax')::numeric-(d->>'discount')::numeric+(d->>'otherCharges')::numeric<>(d->>'total')::numeric THEN RAISE EXCEPTION 'Receipt total does not reconcile'; END IF;
 SELECT * INTO e FROM public.expenses WHERE id=NEW.expense_id;
 IF NOT FOUND OR e.vendor IS DISTINCT FROM btrim(d->>'vendor') OR e.expense_date IS DISTINCT FROM (d->>'date')::date
 OR e.amount IS DISTINCT FROM (d->>'total')::numeric OR e.entered_by IS DISTINCT FROM NEW.created_by
 OR e.receipt_url IS DISTINCT FROM 'receipt-private:'||NEW.storage_path THEN RAISE EXCEPTION 'Expense and reviewed receipt mismatch'; END IF;
 RETURN NEW;
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION public.validate_expense_receipt() FROM PUBLIC,anon;
CREATE TRIGGER validate_expense_receipt BEFORE INSERT ON public.expense_receipts FOR EACH ROW EXECUTE FUNCTION public.validate_expense_receipt();
--> statement-breakpoint
-- Core evidence fields on a posted receipt cannot drift from the immutable review.
-- Attribution may still be corrected using the existing expense permissions.
CREATE FUNCTION public.guard_posted_receipt_expense() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF OLD.receipt_url LIKE 'receipt-private:%' THEN
   IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Posted receipt expenses require an audited correction workflow'; END IF;
   IF NEW.id IS DISTINCT FROM OLD.id OR NEW.amount IS DISTINCT FROM OLD.amount OR NEW.vendor IS DISTINCT FROM OLD.vendor OR NEW.expense_date IS DISTINCT FROM OLD.expense_date OR NEW.receipt_url IS DISTINCT FROM OLD.receipt_url OR NEW.entered_by IS DISTINCT FROM OLD.entered_by THEN RAISE EXCEPTION 'Posted receipt evidence cannot be overwritten'; END IF;
 END IF;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF;
 RETURN NEW;
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION public.guard_posted_receipt_expense() FROM PUBLIC,anon;
CREATE TRIGGER guard_posted_receipt_expense BEFORE UPDATE OR DELETE ON public.expenses FOR EACH ROW EXECUTE FUNCTION public.guard_posted_receipt_expense();
--> statement-breakpoint
CREATE FUNCTION public.post_reviewed_expense(_id uuid,_path text,_sha256 text,_review jsonb,_project_id uuid,_category text,_duplicate_ack boolean)
RETURNS uuid LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE
 actor uuid:=auth.uid();
 existing public.expense_receipts%ROWTYPE;
 vendor_key text:=lower(regexp_replace(btrim(_review->>'vendor'),'[[:space:]]+',' ','g'));
 receipt_amount numeric:=(_review->>'total')::numeric;
 purchase_date date:=(_review->>'date')::date;
BEGIN
 IF actor IS NULL OR NOT COALESCE(public.can_write('finance'),false) OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=actor AND is_active) THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 IF coalesce(length(btrim(_category)),0) NOT BETWEEN 1 AND 100 OR _id IS NULL OR _duplicate_ack IS NULL THEN RAISE EXCEPTION 'Choose an expense category'; END IF;
 IF _project_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.projects WHERE id=_project_id) THEN RAISE EXCEPTION 'Selected project unavailable'; END IF;
 -- Serializes same purchase-key submissions through this RPC. Exact hashes and
 -- vendor receipt numbers also have unique constraints, independent of this lock.
 PERFORM pg_advisory_xact_lock(hashtextextended(coalesce(vendor_key,'')||'|'||purchase_date::text||'|'||receipt_amount::numeric(12,2)::text,0));
 SELECT * INTO existing FROM public.expense_receipts WHERE expense_id=_id;
 IF FOUND THEN
   IF existing.created_by=actor AND existing.sha256=_sha256 AND existing.storage_path=_path AND existing.reviewed=_review
     AND EXISTS(SELECT 1 FROM public.expenses WHERE id=_id AND project_id IS NOT DISTINCT FROM _project_id AND category=btrim(_category)) THEN RETURN _id; END IF;
   RAISE EXCEPTION 'Expense ID already used; open the saved record before retrying';
 END IF;
 IF EXISTS(SELECT 1 FROM public.expense_receipts WHERE sha256=_sha256) THEN RAISE EXCEPTION 'This original receipt is already posted'; END IF;
 IF NOT _duplicate_ack AND EXISTS(SELECT 1 FROM public.expenses WHERE lower(regexp_replace(btrim(vendor),'[[:space:]]+',' ','g'))=vendor_key AND expense_date=purchase_date AND expenses.amount=receipt_amount) THEN
   RAISE EXCEPTION 'A similar vendor/date/amount expense exists; review it before acknowledging a distinct purchase';
 END IF;
 INSERT INTO public.expenses(id,vendor,category,amount,expense_date,project_id,receipt_url,description,entered_by)
 VALUES(_id,btrim(_review->>'vendor'),btrim(_category),receipt_amount,purchase_date,_project_id,'receipt-private:'||_path,'Reviewed itemized receipt',actor);
 INSERT INTO public.expense_receipts(expense_id,storage_path,sha256,reviewed,duplicate_acknowledged,created_by)
 VALUES(_id,_path,_sha256,_review,_duplicate_ack,actor);
 INSERT INTO public.audit_events(actor_id,action,record_type,record_id,record_label,new_value)
 VALUES(actor,'POST_REVIEWED_EXPENSE','expense',_id,btrim(_review->>'vendor'),jsonb_build_object('amount',receipt_amount,'project_id',_project_id,'category',btrim(_category),'sha256',_sha256,'duplicate_acknowledged',_duplicate_ack)::text);
 RETURN _id;
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION public.post_reviewed_expense(uuid,text,text,jsonb,uuid,text,boolean) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.post_reviewed_expense(uuid,text,text,jsonb,uuid,text,boolean) TO authenticated;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('a9272e47a52a9c9893e6471f59d005812057c373bae04c0e7283e029267e2eab', 1796342400029);
