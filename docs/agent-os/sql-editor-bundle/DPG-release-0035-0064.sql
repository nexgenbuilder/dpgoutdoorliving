-- DPG production migration release 0035-0064
-- Source commit: e47e718407ebd42918efb39e1e1d74a7c99daa2a
-- Manual SQL-editor fallback, NOT the Lovable managed migration tool.
-- Run entire file in ONE submission. Never run the part files individually.
-- Verify restorable backup before running. Stop other migration jobs and use a maintenance window.
-- Default is a dry run: final ROLLBACK discards schema and journal changes.
-- DRY RUN ONLY until corrected migration 0049 is merged into main and synced to Lovable.
-- Do not commit this candidate against an old journal source.
BEGIN;
SET LOCAL lock_timeout = '15s';
LOCK TABLE drizzle.__drizzle_migrations IN ACCESS EXCLUSIVE MODE;
DO $dpg_release_guard$
BEGIN
  IF (SELECT count(*) FROM drizzle.__drizzle_migrations) <> 35
    OR EXISTS (
      (SELECT hash::text, created_at::bigint FROM drizzle.__drizzle_migrations
       EXCEPT ALL SELECT * FROM (VALUES
    ('b2ef0326c0e718df15f5bac13ddd3a51bd87967f7790e42c9323c5f2453574c5'::text, 1789804139926::bigint),
    ('dbd65cfa38ef87d7ec62106346a88e94dfc5e5452e8b45712c1cd27129ba6dc9'::text, 1789804209348::bigint),
    ('7e854750da242dc912b8888147cbf6f1ea44dffbf9eca33f4bcf226bf8b993a6'::text, 1789804339502::bigint),
    ('4fa962fe07aecae6d3a65ed11741e66d6c0480f89c4cc7a78bc44070bf47c803'::text, 1789860000000::bigint),
    ('07a4ad3ee87e108f536249d373a25c51a559a12c42df5cfba8ea8720d7aada67'::text, 1789895117341::bigint),
    ('3a7d02762cb4a82a1d13ddaed5d4dbf23f058ec613052ccf43bde58d803c2c33'::text, 1789946958314::bigint),
    ('04220e3bf58738ce0651f42322d1574a1f8b3c4f7be364b1105f668c9ef5ec4b'::text, 1789990404447::bigint),
    ('51d8773901b18b407c77d2b68a3c91763df484f6a92f140cc1e0fcd02cb3c04e'::text, 1790011868438::bigint),
    ('ae2c0473684a0fce6b2daa5f01d720f9d328f359ec7eb4e030e92e40a20fd664'::text, 1790132493650::bigint),
    ('78d77df1e8007555ed04149e6356ff7ce07d733417b2a663b6f8f177f8c78961'::text, 1791742736929::bigint),
    ('e17054a4235f805d38f7709d0ede7486b73e3b14c9400caf00348f46ea4dbeff'::text, 1791747180085::bigint),
    ('1d00fe958af706f57364565b3bfe7ed61acfa54be887f00f50a2c9355230d10d'::text, 1791752960572::bigint),
    ('21c92af5d986e3e957646b371ac41121594f4e481f1d4ea0e27c3ff7e7f3ed7f'::text, 1791755922332::bigint),
    ('680a99e1509e24274d2bd232d497005dc15e204ef6e094f70ed11e016573c1ae'::text, 1791756522348::bigint),
    ('0e3542fa0565853d1bb714943b6ba094a331cd4573a485a42cacf2302db1b941'::text, 1791756538447::bigint),
    ('b5076c7d2bda654ddec8ccbf0b2376a654ae6e7f0b00d0657d6beb268dbad7dd'::text, 1793086617944::bigint),
    ('3cad3721992887ea7224b7b7cbbab72b5c33ab679ed3d2f9708e1142893472a3'::text, 1793087493644::bigint),
    ('2d972de0fee1b3a50f384b7f58f6c2e635b467081e312c6a4a61cf7f8ccf1448'::text, 1793090831957::bigint),
    ('a62b12397d7c943487776b4d9d793714303b9804043730a557138ceea909834b'::text, 1793094442348::bigint),
    ('214169988be340942bc9b424bf298b243bd3c56f64da9a3904ba5cd5440c6b15'::text, 1793099239680::bigint),
    ('1c5b46b31b42a2950b15c05f3081644279ef3f23fcdad0bfd23e3c20f816d2b0'::text, 1793100655673::bigint),
    ('6c64b40f542ec1d545acd45d42bb02ad5cc09bf618affa36706658ed0d5f917f'::text, 1793102134118::bigint),
    ('67842ed0dd472ff3ada90e7716686508714f06f0c6c19e08a4a40f7467b5ba84'::text, 1793102745300::bigint),
    ('c9d45e4153cabb56eb783ed005fc1749002ba7ffb7df61e4cb76d7c941c78c93'::text, 1793105735029::bigint),
    ('d25a1cdcb76eb8267fa79368d746ee5c7c6dca0884e0146a07e1097d57db7b46'::text, 1793117791412::bigint),
    ('2defdee6d797ffebf1280617c8d391e674d15f795d35fc54dba505c467e8f501'::text, 1793120529791::bigint),
    ('9f15dad255bd3bcc231828022bbc8088f9b1619fcd9561270ec55d06fa132d43'::text, 1793120551259::bigint),
    ('e55ac817947698800c3feac3191f46214a508690210b7d7ce0e14efffe054135'::text, 1796140458757::bigint),
    ('9f9a189c6d77819c2cfb9d486385c0f3d708a1d7d17e7c94bc610caa8f3a0bd6'::text, 1796140481745::bigint),
    ('a9b35deb1bf232646296c75ca1d86743456f4a87b6a1ae5ed1598ac7427fc05a'::text, 1796142471021::bigint),
    ('e793f2c8109e34470eb47d0b99d19abc780b76a3c62063c77887cdac7ce721d0'::text, 1796142607880::bigint),
    ('2201e26c15822264756c5424cae6e15bb08cbce2724501c9ca9436eb4e78e028'::text, 1796142698958::bigint),
    ('7cff4c02238ed8e4a360caca6074e425a9da43cc8a486692749e961cc90f226a'::text, 1796148356581::bigint),
    ('57846a6c840dc22221d48a7af23a27462d9b7535a34f9f1999647c19ebf57788'::text, 1796148736977::bigint),
    ('4d683744d9d81fbe772fd791ecf05a57932cee8326ec637e520403986bd739c1'::text, 1796148851294::bigint)
       ) AS expected(hash,created_at))
    ) THEN RAISE EXCEPTION 'DPG preflight: migration history mismatch; stop'; END IF;
END;
$dpg_release_guard$;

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

-- 0042_communication_draft_reviews
-- Integration candidate only. Register after migrations 0026–0029.
-- Keep recipient snapshots restricted to the author and owner. Shared
-- communications still expose their existing subject/body under existing RLS.
CREATE TABLE public.communication_draft_reviews (
 communication_id uuid PRIMARY KEY REFERENCES public.communications(id) ON DELETE RESTRICT,
 author_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
 recipient_to text NOT NULL CHECK(length(recipient_to) BETWEEN 3 AND 254 AND recipient_to ~ '^[^[:space:]@,;<>]+@[^[:space:]@,;<>]+[.][^[:space:]@,;<>]+$'),
 recipient_cc text CHECK(recipient_cc IS NULL OR (length(recipient_cc) BETWEEN 3 AND 254 AND recipient_cc ~ '^[^[:space:]@,;<>]+@[^[:space:]@,;<>]+[.][^[:space:]@,;<>]+$' AND lower(recipient_cc)<>lower(recipient_to))),
 subject text NOT NULL CHECK(length(btrim(subject)) BETWEEN 1 AND 240 AND subject !~ '[\r\n]'),
 body text NOT NULL CHECK(length(btrim(body)) BETWEEN 1 AND 12000),
 related_type text NOT NULL CHECK(related_type IN ('contact','lead','opportunity','project','estimate')),
 related_id uuid NOT NULL,
 contact_id uuid,
 reviewed_at timestamptz NOT NULL DEFAULT now()
);
--> statement-breakpoint
ALTER TABLE public.communication_draft_reviews ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.communication_draft_reviews FROM PUBLIC,anon,authenticated;
GRANT SELECT,INSERT ON public.communication_draft_reviews TO authenticated;
CREATE POLICY draft_review_read ON public.communication_draft_reviews FOR SELECT TO authenticated
 USING ((author_id=auth.uid() OR public.is_admin()) AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY draft_review_insert ON public.communication_draft_reviews FOR INSERT TO authenticated
 WITH CHECK(author_id=auth.uid() AND public.can_write('work') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active)
 AND EXISTS(SELECT 1 FROM public.communications c WHERE c.id=communication_id AND c.actor_id=auth.uid()
 AND c.comm_type='EMAIL' AND c.direction='OUTBOUND' AND c.status='DRAFT_LOGGED'
 AND c.subject=communication_draft_reviews.subject AND c.body=communication_draft_reviews.body
 AND c.related_type=communication_draft_reviews.related_type AND c.related_id=communication_draft_reviews.related_id
 AND c.contact_id IS NOT DISTINCT FROM communication_draft_reviews.contact_id));
--> statement-breakpoint
CREATE FUNCTION public.save_reviewed_communication_draft(_id uuid,_type text,_record_id uuid,_contact_id uuid,_to text,_cc text,_subject text,_body text)
RETURNS uuid LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE
 actor uuid:=auth.uid();
 saved public.communication_draft_reviews%ROWTYPE;
 label text;
 linked_contact uuid;
BEGIN
 IF actor IS NULL OR NOT COALESCE(public.can_write('work'),false) OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=actor AND is_active) THEN RAISE EXCEPTION 'Active employee work permission required'; END IF;
 IF _id IS NULL OR _record_id IS NULL THEN RAISE EXCEPTION 'Choose a saved record'; END IF;
 CASE _type
 WHEN 'contact' THEN SELECT concat_ws(' ',first_name,last_name),id INTO label,linked_contact FROM public.contacts WHERE id=_record_id;
 WHEN 'lead' THEN SELECT concat_ws(' ',lead_code,first_name,last_name),relationship_contact_id INTO label,linked_contact FROM public.leads WHERE id=_record_id;
 WHEN 'opportunity' THEN SELECT name,contact_id INTO label,linked_contact FROM public.opportunities WHERE id=_record_id;
 WHEN 'project' THEN SELECT name,contact_id INTO label,linked_contact FROM public.projects WHERE id=_record_id;
 WHEN 'estimate' THEN SELECT name,contact_id INTO label,linked_contact FROM public.estimates WHERE id=_record_id;
 ELSE RAISE EXCEPTION 'Unsupported linked record';
 END CASE;
 IF label IS NULL OR linked_contact IS DISTINCT FROM _contact_id THEN RAISE EXCEPTION 'Record or contact changed; reopen the composer'; END IF;
 SELECT * INTO saved FROM public.communication_draft_reviews WHERE communication_id=_id;
 IF FOUND THEN
  IF saved.author_id=actor AND saved.related_type=_type AND saved.related_id=_record_id AND saved.contact_id IS NOT DISTINCT FROM _contact_id AND saved.recipient_to=_to AND saved.recipient_cc IS NOT DISTINCT FROM _cc AND saved.subject=_subject AND saved.body=_body THEN RETURN _id; END IF;
  RAISE EXCEPTION 'Draft ID already used; start a new review';
 END IF;
 INSERT INTO public.communications(id,comm_type,direction,status,subject,body,related_type,related_id,related_label,contact_id,actor_id)
 VALUES(_id,'EMAIL','OUTBOUND','DRAFT_LOGGED',_subject,_body,_type,_record_id,label,linked_contact,actor);
 INSERT INTO public.communication_draft_reviews(communication_id,author_id,recipient_to,recipient_cc,subject,body,related_type,related_id,contact_id)
 VALUES(_id,actor,_to,_cc,_subject,_body,_type,_record_id,linked_contact);
 RETURN _id;
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION public.save_reviewed_communication_draft(uuid,text,uuid,uuid,text,text,text,text) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.save_reviewed_communication_draft(uuid,text,uuid,uuid,text,text,text,text) TO authenticated;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('e86701d3d39c34f8ddb41eeac14c8f663a9fabbda14e4801eb6caaf2b30482b3', 1796342400030);

-- 0043_agent_employee_enrollment
-- Explicit team pilot enrollment, managed only by the trusted platform administrator.
-- Do not enroll employees by job title or give the runtime enrollment mutation rights.
CREATE TABLE dpg_agent_private.enrolled_employees (
 employee_id uuid PRIMARY KEY,
 enabled boolean NOT NULL DEFAULT false,
 enrolled_at timestamptz NOT NULL DEFAULT now()
);
--> statement-breakpoint
ALTER TABLE dpg_agent_private.enrolled_employees ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON dpg_agent_private.enrolled_employees FROM PUBLIC,anon,authenticated,dpg_agent_metadata;
GRANT SELECT(employee_id,enabled) ON dpg_agent_private.enrolled_employees TO dpg_agent_metadata;
CREATE POLICY metadata_enrolled_employee ON dpg_agent_private.enrolled_employees FOR SELECT TO dpg_agent_metadata USING(enabled);
--> statement-breakpoint
ALTER POLICY metadata_owner_profile ON public.profiles USING
 (is_active AND (id IN (SELECT employee_id FROM dpg_agent_private.pilot_owner) OR id IN (SELECT employee_id FROM dpg_agent_private.enrolled_employees WHERE enabled)));
--> statement-breakpoint
ALTER POLICY dpg_agent_metadata_owner_lookup ON public.user_roles USING
 ((role::text='owner_admin' AND user_id IN (SELECT employee_id FROM dpg_agent_private.pilot_owner))
 OR (role::text<>'owner_admin' AND user_id IN (SELECT employee_id FROM dpg_agent_private.enrolled_employees WHERE enabled)));
--> statement-breakpoint
ALTER POLICY metadata_owner_identity ON auth.users USING
 (id IN (SELECT employee_id FROM dpg_agent_private.pilot_owner) OR id IN (SELECT employee_id FROM dpg_agent_private.enrolled_employees WHERE enabled));
--> statement-breakpoint
ALTER POLICY metadata_owner_session ON auth.sessions USING
 ((user_id IN (SELECT employee_id FROM dpg_agent_private.pilot_owner) OR user_id IN (SELECT employee_id FROM dpg_agent_private.enrolled_employees WHERE enabled))
 AND created_at BETWEEN now()-interval '15 minutes' AND now() AND (not_after IS NULL OR not_after>now()));

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('2559e2a7157a5c217a3bcc1c1c9e728e4f321cd8667ee596703f85a2ee2b7133', 1796342400031);

-- 0044_external_task_requests
-- First external action workflow. Agents may request a self-assigned task;
-- only a separately authenticated employee may decide the immutable request.
CREATE TABLE public.agent_task_requests (
 id uuid PRIMARY KEY,
 employee_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
 connection_id uuid NOT NULL,
 connection_revision integer NOT NULL CHECK(connection_revision>0),
 title text NOT NULL CHECK(length(btrim(title)) BETWEEN 1 AND 200),
 description text NOT NULL CHECK(length(description)<=1000),
 priority public.priority_level NOT NULL,
 due_at timestamptz NOT NULL,
 status text NOT NULL DEFAULT 'PENDING' CHECK(status IN ('PENDING','APPROVED','REJECTED')),
 created_at timestamptz NOT NULL DEFAULT now(),
 expires_at timestamptz NOT NULL DEFAULT now()+interval '15 minutes',
 decided_at timestamptz,
 FOREIGN KEY(connection_id,employee_id) REFERENCES dpg_agent_private.connections(id,employee_id)
);
--> statement-breakpoint
ALTER TABLE public.agent_task_requests ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.agent_task_requests FROM PUBLIC,anon,authenticated;
GRANT SELECT,INSERT ON public.agent_task_requests TO authenticated;
GRANT UPDATE(status) ON public.agent_task_requests TO authenticated;
CREATE POLICY own_agent_task_read ON public.agent_task_requests FOR SELECT TO authenticated
 USING(employee_id=auth.uid() AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY own_agent_task_request ON public.agent_task_requests FOR INSERT TO authenticated
 WITH CHECK(employee_id=auth.uid() AND public.can_write('work') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY own_agent_task_decision ON public.agent_task_requests FOR UPDATE TO authenticated
 USING(employee_id=auth.uid() AND auth.jwt()->>'aal'='aal2' AND public.can_write('work') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active))
 WITH CHECK(employee_id=auth.uid() AND auth.jwt()->>'aal'='aal2' AND public.can_write('work') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
CREATE FUNCTION public.guard_agent_task_request() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF auth.uid() IS NULL OR NEW.employee_id IS DISTINCT FROM auth.uid() OR NOT COALESCE(public.can_write('work'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active) THEN RAISE EXCEPTION 'Active employee work permission required'; END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.due_at<=now() THEN RAISE EXCEPTION 'Choose a future deadline'; END IF;
  NEW.status:='PENDING';NEW.created_at:=now();NEW.expires_at:=now()+interval '15 minutes';NEW.decided_at:=NULL;
  RETURN NEW;
 END IF;
 IF auth.jwt()->>'aal' IS DISTINCT FROM 'aal2' THEN RAISE EXCEPTION 'Verified authenticator required'; END IF;
 IF OLD.status<>'PENDING' OR OLD.expires_at<=now() OR NEW.status NOT IN ('APPROVED','REJECTED') THEN RAISE EXCEPTION 'Request is no longer pending'; END IF;
 IF NEW.id IS DISTINCT FROM OLD.id OR NEW.employee_id IS DISTINCT FROM OLD.employee_id OR NEW.connection_id IS DISTINCT FROM OLD.connection_id
 OR NEW.connection_revision IS DISTINCT FROM OLD.connection_revision OR NEW.title IS DISTINCT FROM OLD.title OR NEW.description IS DISTINCT FROM OLD.description
 OR NEW.priority IS DISTINCT FROM OLD.priority OR NEW.due_at IS DISTINCT FROM OLD.due_at OR NEW.created_at IS DISTINCT FROM OLD.created_at OR NEW.expires_at IS DISTINCT FROM OLD.expires_at THEN RAISE EXCEPTION 'Request arguments cannot be changed'; END IF;
 NEW.decided_at:=now();
 IF NEW.status='APPROVED' THEN
  IF OLD.due_at<=now() THEN RAISE EXCEPTION 'Task deadline has passed'; END IF;
  INSERT INTO public.tasks(id,title,description,priority,due_at,task_type,status,assigned_to,created_by)
   VALUES(OLD.id,OLD.title,NULLIF(OLD.description,''),OLD.priority,OLD.due_at,'FOLLOW_UP','OPEN',OLD.employee_id,OLD.employee_id);
 END IF;
 INSERT INTO public.audit_events(actor_id,action,record_type,record_id,record_label,new_value)
 VALUES(OLD.employee_id,'AGENT_TASK_'||NEW.status,'agent_task_request',OLD.id,OLD.title,
  jsonb_build_object('connection_id',OLD.connection_id,'connection_revision',OLD.connection_revision,'priority',OLD.priority,'due_at',OLD.due_at,'status',NEW.status)::text);
 RETURN NEW;
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION public.guard_agent_task_request() FROM PUBLIC,anon;
CREATE TRIGGER guard_agent_task_request BEFORE INSERT OR UPDATE ON public.agent_task_requests FOR EACH ROW EXECUTE FUNCTION public.guard_agent_task_request();

--> statement-breakpoint
-- Keep private metadata private. This trigger can only validate and lock an
-- existing connection; the invoker trigger above still performs all business
-- writes under employee RLS. A connection row lock serializes the check with
-- the runtime's rotation/revocation transactions.
CREATE FUNCTION dpg_agent_private.lock_agent_task_connection()
 RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE
  request_employee uuid;
  request_connection uuid;
  request_revision integer;
  locked_id uuid;
  connection_expiry timestamptz;
BEGIN
 IF TG_OP='INSERT' THEN
  request_employee:=NEW.employee_id;
  request_connection:=NEW.connection_id;
  request_revision:=NEW.connection_revision;
 ELSE
  request_employee:=OLD.employee_id;
  request_connection:=OLD.connection_id;
  request_revision:=OLD.connection_revision;
 END IF;
 IF auth.uid() IS NULL OR request_employee IS DISTINCT FROM auth.uid() THEN
  RAISE EXCEPTION 'Task request connection unavailable';
 END IF;
 SELECT c.id,c.expires_at INTO locked_id,connection_expiry
 FROM dpg_agent_private.connections c
 WHERE c.id=request_connection AND c.employee_id=request_employee
 AND c.revision=request_revision AND c.status='active'
 AND 'work.propose'=ANY(c.scopes)
 FOR SHARE OF c;
 IF NOT FOUND OR connection_expiry<=clock_timestamp() OR NOT EXISTS(
  SELECT 1 FROM dpg_agent_private.credentials k
  WHERE k.connection_id=locked_id AND k.revoked_at IS NULL
  AND k.expires_at>clock_timestamp()
 ) THEN
  RAISE EXCEPTION 'Task request connection unavailable';
 END IF;
 RETURN NEW;
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION dpg_agent_private.lock_agent_task_connection() FROM PUBLIC,anon,authenticated,dpg_agent_metadata;
-- Alphabetical order places the metadata guard before the invoker write guard.
CREATE TRIGGER a_agent_task_connection_guard BEFORE INSERT OR UPDATE ON public.agent_task_requests
 FOR EACH ROW EXECUTE FUNCTION dpg_agent_private.lock_agent_task_connection();

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('25e1053b070e2d387e88f299dbe6ef1ac755fc0451ab6427a400ca1b918f7e69', 1796342400032);

-- 0045_agent_connection_contacts
-- Verified credential contact, separate from authorization and activity.
CREATE TABLE dpg_agent_private.connection_contacts (
 connection_id uuid PRIMARY KEY,
 employee_id uuid NOT NULL,
 connection_revision integer NOT NULL CHECK(connection_revision>0),
 first_seen_at timestamptz NOT NULL,
 last_seen_at timestamptz NOT NULL CHECK(last_seen_at>=first_seen_at),
 FOREIGN KEY(connection_id,employee_id) REFERENCES dpg_agent_private.connections(id,employee_id)
);
--> statement-breakpoint
ALTER TABLE dpg_agent_private.connection_contacts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON dpg_agent_private.connection_contacts FROM PUBLIC,anon,authenticated,dpg_agent_metadata;
GRANT SELECT,INSERT ON dpg_agent_private.connection_contacts TO dpg_agent_metadata;
GRANT UPDATE(connection_revision,first_seen_at,last_seen_at) ON dpg_agent_private.connection_contacts TO dpg_agent_metadata;
CREATE POLICY metadata_connection_contacts ON dpg_agent_private.connection_contacts
 FOR ALL TO dpg_agent_metadata USING(true) WITH CHECK(true);

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('b733eb859abe47f43d925e3750ccc424b9c34fd0ee0830f0460f80a28653e96e', 1796342400033);

-- 0046_agent_company_admin
-- Append-only administrative disconnect history, separate from agent executions.
CREATE TABLE dpg_agent_private.connection_admin_events (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 actor_id uuid NOT NULL,
 employee_id uuid NOT NULL,
 connection_id uuid NOT NULL,
 previous_revision integer NOT NULL CHECK(previous_revision>0),
 action text NOT NULL CHECK(action='disconnect'),
 reason text NOT NULL CHECK(length(btrim(reason)) BETWEEN 1 AND 300),
 created_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(connection_id,employee_id) REFERENCES dpg_agent_private.connections(id,employee_id),
 UNIQUE(connection_id,previous_revision,action)
);
--> statement-breakpoint
ALTER TABLE dpg_agent_private.connection_admin_events ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON dpg_agent_private.connection_admin_events FROM PUBLIC,anon,authenticated,dpg_agent_metadata;
GRANT SELECT,INSERT ON dpg_agent_private.connection_admin_events TO dpg_agent_metadata;
GRANT USAGE,SELECT ON SEQUENCE dpg_agent_private.connection_admin_events_id_seq TO dpg_agent_metadata;
CREATE POLICY metadata_admin_events_read ON dpg_agent_private.connection_admin_events FOR SELECT TO dpg_agent_metadata USING(true);
CREATE POLICY metadata_admin_events_insert ON dpg_agent_private.connection_admin_events FOR INSERT TO dpg_agent_metadata WITH CHECK(true);

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('5591c28c2b892ac3e58abac2b86230cc0d0d61002424dbd15de4445ab171c134', 1796342400034);

-- 0047_agent_durable_consent
-- Durable consent contains no secrets and does not itself grant data access.
-- Historical grants remain attributable to the exact security revision.
CREATE TABLE dpg_agent_private.durable_consents (
 connection_id uuid NOT NULL,
 employee_id uuid NOT NULL,
 security_revision integer NOT NULL CHECK(security_revision>0),
 scopes text[] NOT NULL CHECK(cardinality(scopes)>0),
 granted_at timestamptz NOT NULL DEFAULT statement_timestamp(),
 revoked_at timestamptz,
 PRIMARY KEY(connection_id,security_revision),
 FOREIGN KEY(connection_id,employee_id) REFERENCES dpg_agent_private.connections(id,employee_id),
 CHECK(revoked_at IS NULL OR revoked_at>=granted_at)
);
--> statement-breakpoint
ALTER TABLE dpg_agent_private.durable_consents ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON dpg_agent_private.durable_consents FROM PUBLIC,anon,authenticated,dpg_agent_metadata;
GRANT SELECT,INSERT ON dpg_agent_private.durable_consents TO dpg_agent_metadata;
GRANT UPDATE(revoked_at) ON dpg_agent_private.durable_consents TO dpg_agent_metadata;
CREATE POLICY metadata_durable_consent_read ON dpg_agent_private.durable_consents FOR SELECT TO dpg_agent_metadata USING(true);
CREATE POLICY metadata_durable_consent_insert ON dpg_agent_private.durable_consents FOR INSERT TO dpg_agent_metadata WITH CHECK(revoked_at IS NULL);
CREATE POLICY metadata_durable_consent_revoke ON dpg_agent_private.durable_consents FOR UPDATE TO dpg_agent_metadata
 USING(revoked_at IS NULL) WITH CHECK(revoked_at IS NOT NULL);
--> statement-breakpoint
-- All existing disconnect and manual rotation paths update the connection
-- first. The invoker trigger invalidates consent in the same transaction.
-- Future routine credential renewal MUST NOT change security revision.
CREATE FUNCTION dpg_agent_private.invalidate_durable_consent()
 RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF NEW.revision IS DISTINCT FROM OLD.revision OR NEW.status IS DISTINCT FROM OLD.status OR NEW.scopes IS DISTINCT FROM OLD.scopes THEN
  UPDATE dpg_agent_private.durable_consents
  SET revoked_at=greatest(granted_at,clock_timestamp())
  WHERE connection_id=OLD.id AND employee_id=OLD.employee_id AND revoked_at IS NULL;
 END IF;
 RETURN NEW;
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION dpg_agent_private.invalidate_durable_consent() FROM PUBLIC,anon,authenticated;
CREATE TRIGGER invalidate_durable_consent AFTER UPDATE OF revision,status,scopes
 ON dpg_agent_private.connections FOR EACH ROW EXECUTE FUNCTION dpg_agent_private.invalidate_durable_consent();

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('20a2607f676644fc1a4a9109d6c34cad2845dd11383ec3b89d1e31ef682664c5', 1796342400035);

-- 0048_agent_renewable_credentials
-- Independent renewable credential generations. Only opaque digests are stored.
-- This table is not reachable from either public agent transport.
CREATE TABLE dpg_agent_private.renewable_credentials (
 id uuid PRIMARY KEY,
 connection_id uuid NOT NULL,
 security_revision integer NOT NULL CHECK(security_revision>0),
 generation integer NOT NULL CHECK(generation>0),
 refresh_digest text NOT NULL CHECK(refresh_digest ~ '^[0-9a-f]{64}$'),
 access_digest text NOT NULL CHECK(access_digest ~ '^[0-9a-f]{64}$'),
 access_expires_at timestamptz NOT NULL,
 created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
 consumed_at timestamptz,
 revoked_at timestamptz,
 FOREIGN KEY(connection_id,security_revision) REFERENCES dpg_agent_private.durable_consents(connection_id,security_revision),
 UNIQUE(connection_id,security_revision,generation),
 CHECK(access_expires_at>created_at),
 CHECK(consumed_at IS NULL OR consumed_at>=created_at),
 CHECK(revoked_at IS NULL OR revoked_at>=created_at)
);
--> statement-breakpoint
CREATE UNIQUE INDEX one_current_renewable_generation ON dpg_agent_private.renewable_credentials(connection_id,security_revision)
 WHERE consumed_at IS NULL AND revoked_at IS NULL;
ALTER TABLE dpg_agent_private.renewable_credentials ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON dpg_agent_private.renewable_credentials FROM PUBLIC,anon,authenticated,dpg_agent_metadata;
GRANT SELECT,INSERT ON dpg_agent_private.renewable_credentials TO dpg_agent_metadata;
GRANT UPDATE(consumed_at,revoked_at) ON dpg_agent_private.renewable_credentials TO dpg_agent_metadata;
CREATE POLICY metadata_renewable_read ON dpg_agent_private.renewable_credentials FOR SELECT TO dpg_agent_metadata USING(true);
CREATE POLICY metadata_renewable_insert ON dpg_agent_private.renewable_credentials FOR INSERT TO dpg_agent_metadata WITH CHECK(consumed_at IS NULL AND revoked_at IS NULL);
CREATE POLICY metadata_renewable_update ON dpg_agent_private.renewable_credentials FOR UPDATE TO dpg_agent_metadata
 USING(revoked_at IS NULL) WITH CHECK(consumed_at IS NOT NULL OR revoked_at IS NOT NULL);

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('b5c80e45a47544e4112033eff572dcde8c059e9e2cb1482bc5288122be7130ec', 1796342400036);

-- 0049_agent_durable_work_bridge
-- Narrow durable read bridge for one existing business operation.
-- No human JWT, service role, or membership in authenticated is needed.
-- Install only with an authorized migration owner able to create/own roles.
CREATE ROLE dpg_agent_work_reader NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS NOINHERIT;
--> statement-breakpoint
GRANT USAGE ON SCHEMA dpg_agent_private,public,auth TO dpg_agent_work_reader;
GRANT SELECT(id,employee_id,revision,status,scopes) ON dpg_agent_private.connections TO dpg_agent_work_reader;
GRANT SELECT(connection_id,employee_id,security_revision,scopes,revoked_at) ON dpg_agent_private.durable_consents TO dpg_agent_work_reader;
GRANT SELECT(id,connection_id,security_revision,access_digest,access_expires_at,consumed_at,revoked_at) ON dpg_agent_private.renewable_credentials TO dpg_agent_work_reader;
GRANT SELECT(employee_id) ON dpg_agent_private.pilot_owner TO dpg_agent_work_reader;
GRANT SELECT(employee_id,enabled) ON dpg_agent_private.enrolled_employees TO dpg_agent_work_reader;
GRANT SELECT(id,deleted_at,is_anonymous,banned_until) ON auth.users TO dpg_agent_work_reader;
GRANT SELECT(id,is_active) ON public.profiles TO dpg_agent_work_reader;
GRANT SELECT(user_id,role) ON public.user_roles TO dpg_agent_work_reader;
GRANT SELECT(id,title,assigned_to,status,priority,due_at,related_type,related_id,related_label) ON public.tasks TO dpg_agent_work_reader;
GRANT INSERT(execution_id,connection_id,employee_id,operation,phase) ON dpg_agent_private.execution_events TO dpg_agent_work_reader;
GRANT USAGE ON SEQUENCE dpg_agent_private.execution_events_id_seq TO dpg_agent_work_reader;
--> statement-breakpoint
CREATE POLICY work_reader_connections ON dpg_agent_private.connections FOR SELECT TO dpg_agent_work_reader USING(true);
CREATE POLICY work_reader_consents ON dpg_agent_private.durable_consents FOR SELECT TO dpg_agent_work_reader USING(revoked_at IS NULL);
CREATE POLICY work_reader_credentials ON dpg_agent_private.renewable_credentials FOR SELECT TO dpg_agent_work_reader USING(revoked_at IS NULL AND consumed_at IS NULL);
CREATE POLICY work_reader_owner ON dpg_agent_private.pilot_owner FOR SELECT TO dpg_agent_work_reader USING(true);
CREATE POLICY work_reader_enrollment ON dpg_agent_private.enrolled_employees FOR SELECT TO dpg_agent_work_reader USING(enabled);
CREATE POLICY work_reader_auth ON auth.users FOR SELECT TO dpg_agent_work_reader USING(deleted_at IS NULL AND NOT coalesce(is_anonymous,false));
CREATE POLICY work_reader_profile ON public.profiles FOR SELECT TO dpg_agent_work_reader USING(is_active);
CREATE POLICY work_reader_roles ON public.user_roles FOR SELECT TO dpg_agent_work_reader USING(true);
CREATE POLICY work_reader_own_tasks ON public.tasks FOR SELECT TO dpg_agent_work_reader
 USING(assigned_to::text=current_setting('dpg.agent_work_employee',true));
CREATE POLICY work_reader_audit ON dpg_agent_private.execution_events FOR INSERT TO dpg_agent_work_reader
 WITH CHECK(operation='my_work_summary' AND employee_id::text=current_setting('dpg.agent_work_employee',true));
--> statement-breakpoint
-- SECURITY DEFINER is deliberately owned by a constrained NOLOGIN role,
-- never postgres or service_role. It does not bypass RLS. Only the trusted
-- metadata server can invoke it. The opaque access credential is verified
-- against private storage rather than pretending to have auth.uid().
CREATE FUNCTION dpg_agent_private.read_durable_my_work(p_credential uuid,p_digest text,p_execution uuid)
 RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
 SET search_path='' SET row_security=on AS $$
DECLARE
 v_employee uuid;
 v_connection uuid;
 v_rows jsonb;
 v_count integer;
 -- Managed PostgreSQL does not permit a non-superuser to persist an
 -- arbitrary custom GUC in a function SET clause. Capture the caller's
 -- context and restore it after the scoped work; errors roll back local SETs.
 v_previous_employee text := current_setting('dpg.agent_work_employee',true);
BEGIN
 SELECT c.employee_id,c.id INTO v_employee,v_connection
 FROM dpg_agent_private.renewable_credentials k
 JOIN dpg_agent_private.connections c ON c.id=k.connection_id AND c.revision=k.security_revision
 JOIN dpg_agent_private.durable_consents g ON g.connection_id=c.id AND g.employee_id=c.employee_id AND g.security_revision=c.revision
 JOIN auth.users u ON u.id=c.employee_id
 JOIN public.profiles p ON p.id=c.employee_id
 WHERE k.id=p_credential AND k.access_digest=p_digest
 AND k.consumed_at IS NULL AND k.revoked_at IS NULL AND k.access_expires_at>clock_timestamp()
 AND c.status='active' AND g.revoked_at IS NULL AND 'work.read'=ANY(c.scopes) AND 'work.read'=ANY(g.scopes)
 AND p.is_active AND u.deleted_at IS NULL AND NOT coalesce(u.is_anonymous,false)
 AND (u.banned_until IS NULL OR u.banned_until<=clock_timestamp())
 AND (EXISTS(SELECT 1 FROM dpg_agent_private.pilot_owner o JOIN public.user_roles r ON r.user_id=o.employee_id
        WHERE o.employee_id=c.employee_id AND r.role::text='owner_admin')
   OR EXISTS(SELECT 1 FROM dpg_agent_private.enrolled_employees e JOIN public.user_roles r ON r.user_id=e.employee_id
        WHERE e.employee_id=c.employee_id AND e.enabled AND r.role::text IN ('business_development','sales_rep','project_manager','accounting','estimator','field')));
 IF NOT FOUND THEN RETURN NULL; END IF;
 PERFORM set_config('dpg.agent_work_employee',v_employee::text,true);
 INSERT INTO dpg_agent_private.execution_events(execution_id,connection_id,employee_id,operation,phase)
 VALUES(p_execution,v_connection,v_employee,'my_work_summary','started');
 SELECT count(*)::integer,coalesce(jsonb_agg(to_jsonb(q) ORDER BY q.id),'[]'::jsonb)
 INTO v_count,v_rows FROM (
  SELECT id,title,assigned_to,status::text AS status,priority::text AS priority,due_at,related_type,related_id,related_label
  FROM public.tasks WHERE assigned_to=v_employee AND status::text IN ('OPEN','IN_PROGRESS')
  ORDER BY id LIMIT 20001
 ) q;
 IF v_count>20000 THEN RAISE EXCEPTION 'Complete report exceeds row limit'; END IF;
 INSERT INTO dpg_agent_private.execution_events(execution_id,connection_id,employee_id,operation,phase)
 VALUES(p_execution,v_connection,v_employee,'my_work_summary','completed');
 PERFORM set_config('dpg.agent_work_employee',coalesce(v_previous_employee,''),true);
 RETURN jsonb_build_object('employeeId',v_employee,'connectionId',v_connection,'rows',v_rows);
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION dpg_agent_private.read_durable_my_work(uuid,text,uuid) FROM PUBLIC,anon,authenticated;
-- Grant execution while the installer still owns the function.
GRANT EXECUTE ON FUNCTION dpg_agent_private.read_durable_my_work(uuid,text,uuid) TO dpg_agent_metadata;
GRANT CREATE ON SCHEMA dpg_agent_private TO dpg_agent_work_reader;
-- PostgreSQL 16+ grants CREATEROLE installers ADMIN but not SET by default.
-- Temporarily grant SET only to the installer, never the runtime or API roles.
DO $work_reader_owner_transfer$
DECLARE needs_set boolean := NOT pg_has_role(current_user,'dpg_agent_work_reader','SET');
BEGIN
 IF needs_set THEN
  EXECUTE format('GRANT dpg_agent_work_reader TO %I WITH SET TRUE, INHERIT FALSE',current_user);
 END IF;
 ALTER FUNCTION dpg_agent_private.read_durable_my_work(uuid,text,uuid) OWNER TO dpg_agent_work_reader;
 IF needs_set THEN
  EXECUTE format('REVOKE SET OPTION FOR dpg_agent_work_reader FROM %I',current_user);
  IF pg_has_role(current_user,'dpg_agent_work_reader','SET') THEN
   RAISE EXCEPTION 'Temporary work reader SET privilege was not removed';
  END IF;
 END IF;
END;
$work_reader_owner_transfer$;
REVOKE CREATE ON SCHEMA dpg_agent_private FROM dpg_agent_work_reader;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('0d576a5cd93b8cdb104adeab97d1b5ea29a7fd3045e7b448bce208464bd08fd6', 1796342400037);

-- 0050_agent_oauth_codes
-- Opaque authorization codes and immutable client/resource bindings.
-- Only the trusted metadata runtime may insert or consume codes.
CREATE TABLE dpg_agent_private.oauth_authorization_codes (
 digest text PRIMARY KEY CHECK(digest ~ '^[0-9a-f]{64}$'),
 employee_id uuid NOT NULL,
 client_id text NOT NULL CHECK(char_length(client_id) BETWEEN 1 AND 512),
 redirect_uri text NOT NULL CHECK(char_length(redirect_uri) BETWEEN 1 AND 2048),
 resource text NOT NULL CHECK(char_length(resource) BETWEEN 1 AND 2048),
 challenge text NOT NULL CHECK(challenge ~ '^[A-Za-z0-9_-]{43}$'),
 scope text NOT NULL CHECK(scope='work.read'),
 created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
 expires_at timestamptz NOT NULL,
 consumed_at timestamptz,
 connection_id uuid UNIQUE,
 FOREIGN KEY(connection_id,employee_id) REFERENCES dpg_agent_private.connections(id,employee_id),
 CHECK(expires_at>created_at AND expires_at<=created_at+interval '2 minutes'),
 CHECK((consumed_at IS NULL AND connection_id IS NULL) OR
       (consumed_at IS NOT NULL AND connection_id IS NOT NULL AND consumed_at>=created_at AND consumed_at<expires_at))
);
--> statement-breakpoint
ALTER TABLE dpg_agent_private.oauth_authorization_codes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON dpg_agent_private.oauth_authorization_codes FROM PUBLIC,anon,authenticated,dpg_agent_metadata;
GRANT SELECT,INSERT ON dpg_agent_private.oauth_authorization_codes TO dpg_agent_metadata;
GRANT UPDATE(consumed_at,connection_id) ON dpg_agent_private.oauth_authorization_codes TO dpg_agent_metadata;
CREATE POLICY metadata_oauth_code_read ON dpg_agent_private.oauth_authorization_codes FOR SELECT TO dpg_agent_metadata USING(true);
CREATE POLICY metadata_oauth_code_insert ON dpg_agent_private.oauth_authorization_codes FOR INSERT TO dpg_agent_metadata
 WITH CHECK(consumed_at IS NULL AND connection_id IS NULL);
CREATE POLICY metadata_oauth_code_consume ON dpg_agent_private.oauth_authorization_codes FOR UPDATE TO dpg_agent_metadata
 USING(consumed_at IS NULL AND connection_id IS NULL)
 WITH CHECK(consumed_at IS NOT NULL AND connection_id IS NOT NULL);

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('d896d16294e1a58d93ad4ef02b313bc65a6fd6a79b609b84ecd92aaea97c2b99', 1796342400038);

-- 0051_agent_oauth_pending
-- One pending request per browser-bound OAuth authorization transaction.
CREATE TABLE dpg_agent_private.oauth_pending_authorizations (
 id uuid PRIMARY KEY,
 browser_digest text NOT NULL CHECK(browser_digest ~ '^[0-9a-f]{64}$'),
 client_id text NOT NULL CHECK(char_length(client_id) BETWEEN 1 AND 512),
 redirect_uri text NOT NULL CHECK(char_length(redirect_uri) BETWEEN 1 AND 2048),
 resource text NOT NULL CHECK(char_length(resource) BETWEEN 1 AND 2048),
 client_state text NOT NULL CHECK(char_length(client_state) BETWEEN 1 AND 1024),
 challenge text NOT NULL CHECK(challenge ~ '^[A-Za-z0-9_-]{43}$'),
 scope text NOT NULL CHECK(scope='work.read'),
 created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
 expires_at timestamptz NOT NULL,
 employee_id uuid,
 session_id uuid,
 decision text CHECK(decision IN ('approved','denied')),
 decided_at timestamptz,
 CHECK(expires_at>created_at AND expires_at<=created_at+interval '10 minutes'),
 CHECK((employee_id IS NULL)=(session_id IS NULL)),
 CHECK((decision IS NULL)=(decided_at IS NULL)),
 CHECK(decided_at IS NULL OR (employee_id IS NOT NULL AND decided_at>=created_at AND decided_at<expires_at))
);
--> statement-breakpoint
ALTER TABLE dpg_agent_private.oauth_pending_authorizations ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON dpg_agent_private.oauth_pending_authorizations FROM PUBLIC,anon,authenticated,dpg_agent_metadata;
GRANT SELECT,INSERT ON dpg_agent_private.oauth_pending_authorizations TO dpg_agent_metadata;
GRANT UPDATE(employee_id,session_id,decision,decided_at) ON dpg_agent_private.oauth_pending_authorizations TO dpg_agent_metadata;
CREATE POLICY metadata_oauth_pending_read ON dpg_agent_private.oauth_pending_authorizations FOR SELECT TO dpg_agent_metadata USING(true);
CREATE POLICY metadata_oauth_pending_insert ON dpg_agent_private.oauth_pending_authorizations FOR INSERT TO dpg_agent_metadata
 WITH CHECK(employee_id IS NULL AND session_id IS NULL AND decision IS NULL);
CREATE POLICY metadata_oauth_pending_update ON dpg_agent_private.oauth_pending_authorizations FOR UPDATE TO dpg_agent_metadata
 USING(decision IS NULL) WITH CHECK(employee_id IS NOT NULL AND session_id IS NOT NULL);
--> statement-breakpoint
CREATE FUNCTION dpg_agent_private.guard_oauth_pending_identity()
 RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF OLD.decision IS NOT NULL OR
  (OLD.employee_id IS NOT NULL AND (NEW.employee_id IS DISTINCT FROM OLD.employee_id OR NEW.session_id IS DISTINCT FROM OLD.session_id))
 THEN RAISE EXCEPTION 'Authorization identity or decision is immutable'; END IF;
 RETURN NEW;
END $$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION dpg_agent_private.guard_oauth_pending_identity() FROM PUBLIC,anon,authenticated;
CREATE TRIGGER guard_oauth_pending_identity BEFORE UPDATE ON dpg_agent_private.oauth_pending_authorizations
 FOR EACH ROW EXECUTE FUNCTION dpg_agent_private.guard_oauth_pending_identity();

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('d11a02feee4edf1c685121544d4b2f038d3ffed0121704a48c4e3daef2c79d0e', 1796342400039);

-- 0052_workforce_timekeeping
-- Workforce timekeeping, not payroll disbursement. One project assignment per employee/day in v1.
CREATE TABLE public.workforce_employees (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 full_name text NOT NULL CHECK(char_length(btrim(full_name)) BETWEEN 1 AND 160),
 hourly_rate_cents integer NOT NULL CHECK(hourly_rate_cents BETWEEN 0 AND 1000000),
 burden_bps integer NOT NULL DEFAULT 0 CHECK(burden_bps BETWEEN 0 AND 10000),
 is_active boolean NOT NULL DEFAULT true,
 created_by uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE RESTRICT,
 created_at timestamptz NOT NULL DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE public.workforce_days (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 employee_id uuid NOT NULL REFERENCES public.workforce_employees(id) ON DELETE RESTRICT,
 work_date date NOT NULL,
 project_id uuid REFERENCES public.projects(id) ON DELETE RESTRICT,
 scheduled_minutes integer NOT NULL CHECK(scheduled_minutes BETWEEN 1 AND 1440),
 hourly_rate_cents integer NOT NULL CHECK(hourly_rate_cents BETWEEN 0 AND 1000000),
 burden_bps integer NOT NULL CHECK(burden_bps BETWEEN 0 AND 10000),
 actual_minutes integer CHECK(actual_minutes BETWEEN 0 AND 1440),
 created_by uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE RESTRICT,
 created_at timestamptz NOT NULL DEFAULT now(),
 confirmed_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
 confirmed_at timestamptz,
 UNIQUE(employee_id,work_date),
 CHECK((actual_minutes IS NULL AND confirmed_by IS NULL AND confirmed_at IS NULL) OR
 (actual_minutes IS NOT NULL AND confirmed_by IS NOT NULL AND confirmed_at IS NOT NULL))
);
CREATE INDEX workforce_days_project_date ON public.workforce_days(project_id,work_date);
--> statement-breakpoint
ALTER TABLE public.workforce_employees ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workforce_days ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.workforce_employees,public.workforce_days FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.workforce_employees,public.workforce_days TO authenticated;
GRANT INSERT(full_name,hourly_rate_cents,burden_bps) ON public.workforce_employees TO authenticated;
GRANT UPDATE(is_active,hourly_rate_cents,burden_bps,full_name) ON public.workforce_employees TO authenticated;
GRANT INSERT(employee_id,work_date,project_id,scheduled_minutes) ON public.workforce_days TO authenticated;
GRANT UPDATE(actual_minutes) ON public.workforce_days TO authenticated;
CREATE POLICY workforce_employees_read ON public.workforce_employees FOR SELECT TO authenticated
 USING(public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY workforce_employees_insert ON public.workforce_employees FOR INSERT TO authenticated
 WITH CHECK(created_by=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY workforce_employees_update ON public.workforce_employees FOR UPDATE TO authenticated
 USING(public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active))
 WITH CHECK(public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY workforce_days_read ON public.workforce_days FOR SELECT TO authenticated
 USING(public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY workforce_days_insert ON public.workforce_days FOR INSERT TO authenticated
 WITH CHECK(created_by=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY workforce_days_confirm ON public.workforce_days FOR UPDATE TO authenticated
 USING(actual_minutes IS NULL AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active))
 WITH CHECK(confirmed_by=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
CREATE FUNCTION public.guard_workforce_day() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE worker public.workforce_employees%ROWTYPE;
BEGIN
 IF auth.uid() IS NULL OR NOT coalesce(public.can_write('finance'),false) OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active)
 THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 IF TG_OP='INSERT' THEN
  SELECT * INTO worker FROM public.workforce_employees WHERE id=NEW.employee_id FOR SHARE;
  IF NOT FOUND OR NOT worker.is_active THEN RAISE EXCEPTION 'Choose an active employee'; END IF;
  NEW.hourly_rate_cents:=worker.hourly_rate_cents;
  NEW.burden_bps:=worker.burden_bps;
  NEW.created_by:=auth.uid();
  NEW.actual_minutes:=NULL; NEW.confirmed_by:=NULL; NEW.confirmed_at:=NULL;
  RETURN NEW;
 END IF;
 IF OLD.actual_minutes IS NOT NULL OR NEW.actual_minutes IS NULL OR NEW.work_date>(clock_timestamp() AT TIME ZONE 'America/Los_Angeles')::date
 THEN RAISE EXCEPTION 'Only unconfirmed assignments through today can be confirmed'; END IF;
 IF NEW.id IS DISTINCT FROM OLD.id OR NEW.employee_id IS DISTINCT FROM OLD.employee_id OR NEW.work_date IS DISTINCT FROM OLD.work_date
 OR NEW.project_id IS DISTINCT FROM OLD.project_id OR NEW.scheduled_minutes IS DISTINCT FROM OLD.scheduled_minutes
 OR NEW.hourly_rate_cents IS DISTINCT FROM OLD.hourly_rate_cents OR NEW.burden_bps IS DISTINCT FROM OLD.burden_bps
 OR NEW.created_by IS DISTINCT FROM OLD.created_by OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN RAISE EXCEPTION 'Assignment is immutable'; END IF;
 NEW.confirmed_by:=auth.uid();NEW.confirmed_at:=clock_timestamp();RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_workforce_day() FROM PUBLIC,anon;
CREATE TRIGGER guard_workforce_day BEFORE INSERT OR UPDATE ON public.workforce_days FOR EACH ROW EXECUTE FUNCTION public.guard_workforce_day();
--> statement-breakpoint
CREATE FUNCTION public.schedule_workforce_day(_employees uuid[],_date date,_project_id uuid,_minutes integer)
 RETURNS integer LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE n integer;
BEGIN
 IF cardinality(_employees) IS NULL OR cardinality(_employees) NOT BETWEEN 1 AND 100 OR
  (SELECT count(DISTINCT x) FROM unnest(_employees) x)<>cardinality(_employees) OR _date IS NULL OR _minutes IS NULL OR _minutes NOT BETWEEN 1 AND 1440
 THEN RAISE EXCEPTION 'Invalid scheduling selection'; END IF;
 INSERT INTO public.workforce_days(employee_id,work_date,project_id,scheduled_minutes)
 SELECT x,_date,_project_id,_minutes FROM unnest(_employees) x ORDER BY x;
 GET DIAGNOSTICS n=ROW_COUNT;
 IF n<>cardinality(_employees) THEN RAISE EXCEPTION 'Schedule changed'; END IF;
 RETURN n;
END $$;
CREATE FUNCTION public.confirm_workforce_days(_ids uuid[],_minutes integer DEFAULT NULL)
 RETURNS integer LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE n integer;
BEGIN
 IF cardinality(_ids) IS NULL OR cardinality(_ids) NOT BETWEEN 1 AND 100 OR
 (SELECT count(DISTINCT x) FROM unnest(_ids) x)<>cardinality(_ids) OR (_minutes IS NOT NULL AND _minutes NOT BETWEEN 0 AND 1440)
 THEN RAISE EXCEPTION 'Invalid confirmation selection'; END IF;
 UPDATE public.workforce_days SET actual_minutes=coalesce(_minutes,scheduled_minutes)
 WHERE id=ANY(_ids) AND actual_minutes IS NULL;
 GET DIAGNOSTICS n=ROW_COUNT;
 IF n<>cardinality(_ids) THEN RAISE EXCEPTION 'Some assignments were already confirmed or unavailable; nothing changed'; END IF;
 RETURN n;
END $$;
REVOKE ALL ON FUNCTION public.schedule_workforce_day(uuid[],date,uuid,integer),public.confirm_workforce_days(uuid[],integer) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.schedule_workforce_day(uuid[],date,uuid,integer),public.confirm_workforce_days(uuid[],integer) TO authenticated;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('983be18c90449d041577a717f56e9d06197830ce7c6ac1d77bf99096c9f197e6', 1796342400040);

-- 0053_workforce_week
-- Weekly scheduling is one invoker transaction, not seven independent writes.
CREATE FUNCTION public.schedule_workforce_week(_employees uuid[],_dates date[],_project_id uuid,_minutes integer)
 RETURNS integer LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE n integer; expected integer;
BEGIN
 IF auth.uid() IS NULL OR NOT coalesce(public.can_write('finance'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active)
 THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 IF cardinality(_employees) IS NULL OR cardinality(_employees) NOT BETWEEN 1 AND 100
 OR (SELECT count(DISTINCT x) FROM unnest(_employees) x)<>cardinality(_employees)
 OR cardinality(_dates) IS NULL OR cardinality(_dates) NOT BETWEEN 1 AND 7
 OR (SELECT count(DISTINCT x) FROM unnest(_dates) x)<>cardinality(_dates)
 OR (SELECT max(x)-min(x) FROM unnest(_dates) x)>6
 OR _minutes IS NULL OR _minutes NOT BETWEEN 1 AND 1440
 THEN RAISE EXCEPTION 'Invalid weekly schedule selection'; END IF;
 expected:=cardinality(_employees)*cardinality(_dates);
 -- No ON CONFLICT skip: a conflicting day must roll back the whole batch.
 INSERT INTO public.workforce_days(employee_id,work_date,project_id,scheduled_minutes)
 SELECT e,d,_project_id,_minutes FROM unnest(_employees) e CROSS JOIN unnest(_dates) d ORDER BY e,d;
 GET DIAGNOSTICS n=ROW_COUNT;
 IF n<>expected THEN RAISE EXCEPTION 'Incomplete weekly schedule'; END IF;
 RETURN n;
END $$;
REVOKE ALL ON FUNCTION public.schedule_workforce_week(uuid[],date[],uuid,integer) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.schedule_workforce_week(uuid[],date[],uuid,integer) TO authenticated;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('fee4c6b050b0033f7fbc28dc3cc0574b5e6243856c48cd6835712fb7da01d832', 1796342400041);

-- 0054_workforce_revisions
-- Append-only complete-day revisions. Parent rows preserve original rates and hours.
CREATE TABLE public.workforce_day_revisions (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 day_id uuid NOT NULL REFERENCES public.workforce_days(id) ON DELETE RESTRICT,
 revision integer NOT NULL CHECK(revision>0),
 expected_original_actual_minutes integer,
 allocations jsonb NOT NULL CHECK(jsonb_typeof(allocations)='array' AND jsonb_array_length(allocations)<=20),
 reason text NOT NULL CHECK(char_length(btrim(reason)) BETWEEN 1 AND 500),
 created_by uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE RESTRICT,
 created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(day_id,revision)
);
ALTER TABLE public.workforce_day_revisions ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.workforce_day_revisions FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.workforce_day_revisions TO authenticated;
GRANT INSERT(day_id,revision,expected_original_actual_minutes,allocations,reason) ON public.workforce_day_revisions TO authenticated;
CREATE POLICY workforce_revision_read ON public.workforce_day_revisions FOR SELECT TO authenticated
 USING(public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY workforce_revision_insert ON public.workforce_day_revisions FOR INSERT TO authenticated
 WITH CHECK(created_by=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
-- Row locks must also be available for confirmed days. The existing immutable
-- guard_workforce_day trigger still rejects every direct update of a confirmed
-- row; a_guard_revised_workforce_day additionally rejects updates of revised days.
ALTER POLICY workforce_days_confirm ON public.workforce_days
 USING(public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
CREATE FUNCTION public.guard_workforce_revision() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE original public.workforce_days%ROWTYPE;
 prev public.workforce_day_revisions%ROWTYPE;
 entry jsonb;
 planned integer:=0; worked integer:=0; confirmed integer:=0; n integer;
 prior_confirmed boolean; p uuid; seen text[]:=ARRAY[]::text[]; project_key text;
BEGIN
 IF auth.uid() IS NULL OR NOT coalesce(public.can_write('finance'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active) THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 -- Shares the parent row lock with legacy confirmation; revision checks occur after locking.
 SELECT * INTO original FROM public.workforce_days WHERE id=NEW.day_id FOR UPDATE;
 IF NOT FOUND OR original.actual_minutes IS DISTINCT FROM NEW.expected_original_actual_minutes THEN RAISE EXCEPTION 'Day changed; refresh and review'; END IF;
 SELECT * INTO prev FROM public.workforce_day_revisions WHERE day_id=NEW.day_id ORDER BY revision DESC LIMIT 1;
 IF NEW.revision<>coalesce(prev.revision,0)+1 THEN RAISE EXCEPTION 'Day revision changed; refresh and review'; END IF;
 prior_confirmed:=CASE WHEN prev.revision IS NULL THEN original.actual_minutes IS NOT NULL
 ELSE jsonb_array_length(prev.allocations)>0 AND NOT EXISTS(SELECT 1 FROM jsonb_array_elements(prev.allocations) x WHERE x->>'actual_minutes' IS NULL) END;
 IF jsonb_typeof(NEW.allocations) IS DISTINCT FROM 'array' OR jsonb_array_length(NEW.allocations)>20
 OR octet_length(NEW.allocations::text)>16000 THEN RAISE EXCEPTION 'Invalid allocations'; END IF;
 n:=jsonb_array_length(NEW.allocations);
 IF n=0 AND prior_confirmed THEN RAISE EXCEPTION 'Correct confirmed hours explicitly; do not cancel confirmed work'; END IF;
 IF n>0 AND NOT prior_confirmed AND NOT EXISTS(SELECT 1 FROM public.workforce_employees WHERE id=original.employee_id AND is_active)
 AND (original.work_date>(clock_timestamp() AT TIME ZONE 'America/Los_Angeles')::date OR EXISTS(SELECT 1 FROM jsonb_array_elements(NEW.allocations) x WHERE x->>'actual_minutes' IS NULL))
 THEN RAISE EXCEPTION 'Inactive employee cannot receive a new pending schedule'; END IF;
 FOR entry IN SELECT value FROM jsonb_array_elements(NEW.allocations) LOOP
  IF jsonb_typeof(entry) IS DISTINCT FROM 'object' OR NOT (entry ?& ARRAY['project_id','scheduled_minutes','actual_minutes'])
  OR (SELECT count(*) FROM jsonb_object_keys(entry))<>3
  OR jsonb_typeof(entry->'scheduled_minutes') IS DISTINCT FROM 'number' OR coalesce(entry->>'scheduled_minutes','') !~ '^[0-9]{1,4}$'
  OR (entry->'actual_minutes'<>'null'::jsonb AND (jsonb_typeof(entry->'actual_minutes') IS DISTINCT FROM 'number' OR coalesce(entry->>'actual_minutes','') !~ '^[0-9]{1,4}$'))
  OR jsonb_typeof(entry->'project_id') NOT IN ('null','string') THEN RAISE EXCEPTION 'Invalid allocation fields'; END IF;
  IF (entry->>'scheduled_minutes')::integer>1440 OR coalesce((entry->>'actual_minutes')::integer,0)>1440
  OR ((entry->>'scheduled_minutes')::integer=0 AND coalesce((entry->>'actual_minutes')::integer,0)=0) THEN RAISE EXCEPTION 'Invalid allocation duration'; END IF;
  p:=(entry->>'project_id')::uuid; project_key:=coalesce(p::text,'company');
  IF project_key=ANY(seen) THEN RAISE EXCEPTION 'Combine duplicate project allocations'; END IF;
  seen:=array_append(seen,project_key);
  IF p IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.projects WHERE id=p) THEN RAISE EXCEPTION 'Project unavailable'; END IF;
  planned:=planned+(entry->>'scheduled_minutes')::integer;
  IF entry->>'actual_minutes' IS NOT NULL THEN confirmed:=confirmed+1; worked:=worked+(entry->>'actual_minutes')::integer; END IF;
 END LOOP;
 IF planned>1440 OR worked>1440 OR (n>0 AND confirmed=0 AND planned=0) OR confirmed NOT IN (0,n)
 OR (prior_confirmed AND confirmed<>n)
 OR (confirmed>0 AND original.work_date>(clock_timestamp() AT TIME ZONE 'America/Los_Angeles')::date)
 THEN RAISE EXCEPTION 'Confirm the complete day and keep scheduled and actual totals within 24 hours'; END IF;
 NEW.created_by:=auth.uid(); NEW.created_at:=clock_timestamp(); NEW.reason:=btrim(NEW.reason);RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_workforce_revision() FROM PUBLIC,anon;
CREATE TRIGGER guard_workforce_revision BEFORE INSERT ON public.workforce_day_revisions FOR EACH ROW EXECUTE FUNCTION public.guard_workforce_revision();
--> statement-breakpoint
CREATE FUNCTION public.guard_revised_workforce_day() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF EXISTS(SELECT 1 FROM public.workforce_day_revisions WHERE day_id=OLD.id)
 THEN RAISE EXCEPTION 'Use the revised day confirmation workflow'; END IF;
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_revised_workforce_day() FROM PUBLIC,anon;
CREATE TRIGGER a_guard_revised_workforce_day BEFORE UPDATE ON public.workforce_days FOR EACH ROW EXECUTE FUNCTION public.guard_revised_workforce_day();
--> statement-breakpoint
-- PostgreSQL 15+: both views obey the underlying finance-only RLS.
CREATE VIEW public.workforce_current_days WITH (security_invoker=true) AS
 SELECT d.id,d.employee_id,d.work_date,d.hourly_rate_cents,d.burden_bps,
 d.actual_minutes AS original_actual_minutes,coalesce(r.revision,0) AS revision,
 CASE WHEN r.revision IS NULL THEN jsonb_build_array(jsonb_build_object('project_id',d.project_id,'scheduled_minutes',d.scheduled_minutes,'actual_minutes',d.actual_minutes))
 ELSE r.allocations END AS allocations
 FROM public.workforce_days d LEFT JOIN LATERAL
 (SELECT revision,allocations FROM public.workforce_day_revisions WHERE day_id=d.id ORDER BY revision DESC LIMIT 1) r ON true;
CREATE VIEW public.workforce_current_allocations WITH (security_invoker=true) AS
 SELECT d.id::text||':'||a.ordinality::text AS id,d.id AS day_id,d.employee_id,d.work_date,
 (a.value->>'project_id')::uuid AS project_id,(a.value->>'scheduled_minutes')::integer AS scheduled_minutes,
 (a.value->>'actual_minutes')::integer AS actual_minutes,d.hourly_rate_cents,d.burden_bps
 FROM public.workforce_current_days d CROSS JOIN LATERAL jsonb_array_elements(d.allocations) WITH ORDINALITY a(value,ordinality);
REVOKE ALL ON public.workforce_current_days,public.workforce_current_allocations FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.workforce_current_days,public.workforce_current_allocations TO authenticated;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('a69e7e5b92d0557c4f7bdeb3323efaeb73597134fdb73f941e691ba3eed6aaef', 1796342400042);

-- 0055_workforce_period_close
-- Closed timekeeping evidence, not a statutory payroll run or payment authorization.
CREATE TABLE public.workforce_period_closes (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 period_start date NOT NULL,
 period_end date NOT NULL,
 reviewed_days jsonb NOT NULL CHECK(jsonb_typeof(reviewed_days)='array'),
 review_note text NOT NULL CHECK(char_length(btrim(review_note)) BETWEEN 1 AND 500),
 closed_by uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE RESTRICT,
 closed_at timestamptz NOT NULL DEFAULT now(),
 CHECK(period_end-period_start BETWEEN 0 AND 30),
 EXCLUDE USING gist (daterange(period_start,period_end,'[]') WITH &&)
);
ALTER TABLE public.workforce_period_closes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.workforce_period_closes FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.workforce_period_closes TO authenticated;
GRANT INSERT(period_start,period_end,reviewed_days,review_note) ON public.workforce_period_closes TO authenticated;
CREATE POLICY workforce_close_read ON public.workforce_period_closes FOR SELECT TO authenticated
 USING(public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY workforce_close_insert ON public.workforce_period_closes FOR INSERT TO authenticated
 WITH CHECK(closed_by=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
-- Serialize timekeeping mutations and closure BEFORE acquiring row locks.
-- READ COMMITTED is required for the volatile trigger's post-lock fresh reads.
CREATE FUNCTION public.lock_workforce_close_boundary() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF current_setting('transaction_isolation')<>'read committed' THEN RAISE EXCEPTION 'Timekeeping requires read committed isolation'; END IF;
 PERFORM pg_catalog.pg_advisory_xact_lock(1471039271,43);
 RETURN NULL;
END $$;
REVOKE ALL ON FUNCTION public.lock_workforce_close_boundary() FROM PUBLIC,anon;
CREATE TRIGGER a_workforce_close_boundary BEFORE INSERT OR UPDATE ON public.workforce_days FOR EACH STATEMENT EXECUTE FUNCTION public.lock_workforce_close_boundary();
CREATE TRIGGER a_workforce_revision_boundary BEFORE INSERT ON public.workforce_day_revisions FOR EACH STATEMENT EXECUTE FUNCTION public.lock_workforce_close_boundary();
CREATE TRIGGER a_workforce_period_boundary BEFORE INSERT ON public.workforce_period_closes FOR EACH STATEMENT EXECUTE FUNCTION public.lock_workforce_close_boundary();
--> statement-breakpoint
CREATE FUNCTION public.guard_workforce_closed_date() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE d date;
BEGIN
 IF TG_TABLE_NAME='workforce_days' THEN d:=NEW.work_date;
 ELSE SELECT work_date INTO d FROM public.workforce_days WHERE id=NEW.day_id;
 END IF;
 IF EXISTS(SELECT 1 FROM public.workforce_period_closes WHERE d BETWEEN period_start AND period_end)
 THEN RAISE EXCEPTION 'Workday belongs to a closed timekeeping period'; END IF;
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_workforce_closed_date() FROM PUBLIC,anon;
CREATE TRIGGER a_closed_workforce_day BEFORE INSERT OR UPDATE ON public.workforce_days FOR EACH ROW EXECUTE FUNCTION public.guard_workforce_closed_date();
CREATE TRIGGER a_closed_workforce_revision BEFORE INSERT ON public.workforce_day_revisions FOR EACH ROW EXECUTE FUNCTION public.guard_workforce_closed_date();
--> statement-breakpoint
CREATE FUNCTION public.read_workforce_period_snapshot(_start date,_end date)
 RETURNS jsonb LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE result jsonb; n integer;
BEGIN
 IF auth.uid() IS NULL OR NOT coalesce(public.can_write('finance'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active)
 THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 IF _start IS NULL OR _end IS NULL OR _end-_start NOT BETWEEN 0 AND 30 THEN RAISE EXCEPTION 'Invalid period'; END IF;
 SELECT count(*)::integer,coalesce(jsonb_agg(to_jsonb(d) ORDER BY d.id),'[]'::jsonb)
 INTO n,result FROM (SELECT * FROM public.workforce_current_days WHERE work_date BETWEEN _start AND _end ORDER BY id LIMIT 2001) d;
 IF n>2000 OR octet_length(result::text)>4000000 THEN RAISE EXCEPTION 'Period too large for complete snapshot'; END IF;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION public.read_workforce_period_snapshot(date,date) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.read_workforce_period_snapshot(date,date) TO authenticated;
--> statement-breakpoint
CREATE FUNCTION public.guard_workforce_period_close() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE fresh jsonb;
BEGIN
 IF NEW.period_end >= (clock_timestamp() AT TIME ZONE 'America/Los_Angeles')::date THEN RAISE EXCEPTION 'Only ended periods can close'; END IF;
 fresh:=public.read_workforce_period_snapshot(NEW.period_start,NEW.period_end);
 IF jsonb_array_length(fresh)=0 OR fresh IS DISTINCT FROM NEW.reviewed_days THEN RAISE EXCEPTION 'Period changed or has no recorded days; refresh and review'; END IF;
 IF EXISTS(SELECT 1 FROM jsonb_array_elements(fresh) d CROSS JOIN LATERAL jsonb_array_elements(d->'allocations') a WHERE a->>'actual_minutes' IS NULL)
 THEN RAISE EXCEPTION 'Confirm all recorded workdays first'; END IF;
 NEW.reviewed_days:=fresh;NEW.closed_by:=auth.uid();NEW.closed_at:=clock_timestamp();NEW.review_note:=btrim(NEW.review_note);
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_workforce_period_close() FROM PUBLIC,anon;
CREATE TRIGGER guard_workforce_period_close BEFORE INSERT ON public.workforce_period_closes FOR EACH ROW EXECUTE FUNCTION public.guard_workforce_period_close();
--> statement-breakpoint
-- Evidence links are append-only and unique across closes. Never create or modify
-- an expense. Capture the reviewed amount/attribution and flag subsequent drift.
CREATE TABLE public.workforce_period_expense_links (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 period_id uuid NOT NULL REFERENCES public.workforce_period_closes(id) ON DELETE RESTRICT,
 expense_id uuid NOT NULL UNIQUE REFERENCES public.expenses(id) ON DELETE RESTRICT,
 reviewed_expense jsonb NOT NULL CHECK(jsonb_typeof(reviewed_expense)='object'),
 note text NOT NULL CHECK(char_length(btrim(note)) BETWEEN 1 AND 500),
 linked_by uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE RESTRICT,
 linked_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.workforce_period_expense_links ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.workforce_period_expense_links FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.workforce_period_expense_links TO authenticated;
GRANT INSERT(period_id,expense_id,reviewed_expense,note) ON public.workforce_period_expense_links TO authenticated;
CREATE POLICY workforce_expense_link_read ON public.workforce_period_expense_links FOR SELECT TO authenticated
 USING(public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY workforce_expense_link_insert ON public.workforce_period_expense_links FOR INSERT TO authenticated
 WITH CHECK(linked_by=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
CREATE FUNCTION public.guard_workforce_expense_link() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE e public.expenses%ROWTYPE; fresh jsonb; p public.workforce_period_closes%ROWTYPE;
BEGIN
 IF auth.uid() IS NULL OR NOT coalesce(public.can_write('finance'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active) THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 SELECT * INTO p FROM public.workforce_period_closes WHERE id=NEW.period_id;
 IF NOT FOUND THEN RAISE EXCEPTION 'Closed period unavailable'; END IF;
 SELECT * INTO e FROM public.expenses WHERE id=NEW.expense_id FOR SHARE;
 IF NOT FOUND OR e.amount IS NULL OR e.amount<=0 OR e.expense_date<p.period_start OR e.expense_date>(clock_timestamp() AT TIME ZONE 'America/Los_Angeles')::date
 THEN RAISE EXCEPTION 'Choose a recorded positive payroll-related expense'; END IF;
 fresh:=jsonb_build_object('id',e.id,'vendor',e.vendor,'category',e.category,'amount',e.amount,'expense_date',e.expense_date,'project_id',e.project_id);
 IF fresh IS DISTINCT FROM NEW.reviewed_expense THEN RAISE EXCEPTION 'Expense changed; refresh and review'; END IF;
 NEW.reviewed_expense:=fresh;NEW.linked_by:=auth.uid();NEW.linked_at:=clock_timestamp();NEW.note:=btrim(NEW.note);
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_workforce_expense_link() FROM PUBLIC,anon;
CREATE TRIGGER guard_workforce_expense_link BEFORE INSERT ON public.workforce_period_expense_links FOR EACH ROW EXECUTE FUNCTION public.guard_workforce_expense_link();

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('5937442e61aa082293c170c51f034ff3fdbef659d6fed946c124e930fd6b3eac', 1796342400043);

-- 0056_receipt_allocation_plans
-- Reviewed allocation plans are NOT posted financial attribution.
-- Existing expense/project ledger remains authoritative until coordinated cutover.
CREATE TABLE public.expense_receipt_allocation_plans (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 expense_id uuid NOT NULL REFERENCES public.expense_receipts(expense_id) ON DELETE RESTRICT,
 revision integer NOT NULL CHECK(revision>0),
 expected_project_id uuid REFERENCES public.projects(id) ON DELETE RESTRICT,
 assignments jsonb NOT NULL CHECK(jsonb_typeof(assignments)='array' AND jsonb_array_length(assignments) BETWEEN 1 AND 200),
 note text NOT NULL CHECK(char_length(btrim(note)) BETWEEN 1 AND 500),
 created_by uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE RESTRICT,
 created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(expense_id,revision)
);
ALTER TABLE public.expense_receipt_allocation_plans ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.expense_receipt_allocation_plans FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.expense_receipt_allocation_plans TO authenticated;
GRANT INSERT(expense_id,revision,expected_project_id,assignments,note) ON public.expense_receipt_allocation_plans TO authenticated;
CREATE POLICY receipt_plan_read ON public.expense_receipt_allocation_plans FOR SELECT TO authenticated
 USING(public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY receipt_plan_insert ON public.expense_receipt_allocation_plans FOR INSERT TO authenticated
 WITH CHECK(created_by=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
CREATE FUNCTION public.guard_receipt_allocation_plan() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE e public.expenses%ROWTYPE; receipt jsonb; n integer; item jsonb; idx integer; seen integer[]:=ARRAY[]::integer[]; p uuid; prev integer;
BEGIN
 IF auth.uid() IS NULL OR NOT coalesce(public.can_write('finance'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active) THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 SELECT * INTO e FROM public.expenses WHERE id=NEW.expense_id FOR UPDATE;
 IF NOT FOUND OR e.project_id IS DISTINCT FROM NEW.expected_project_id THEN RAISE EXCEPTION 'Expense attribution changed; refresh and review'; END IF;
 SELECT reviewed INTO receipt FROM public.expense_receipts WHERE expense_id=e.id;
 IF NOT FOUND OR e.amount IS DISTINCT FROM (receipt->>'total')::numeric THEN RAISE EXCEPTION 'Reviewed receipt unavailable'; END IF;
 SELECT coalesce(max(revision),0) INTO prev FROM public.expense_receipt_allocation_plans WHERE expense_id=e.id;
 IF NEW.revision<>prev+1 THEN RAISE EXCEPTION 'Allocation plan changed; refresh and review'; END IF;
 n:=jsonb_array_length(receipt->'items');
 IF jsonb_typeof(NEW.assignments) IS DISTINCT FROM 'array' OR jsonb_array_length(NEW.assignments)<>n OR octet_length(NEW.assignments::text)>40000
 THEN RAISE EXCEPTION 'Assign every purchase line exactly once'; END IF;
 FOR item IN SELECT value FROM jsonb_array_elements(NEW.assignments) LOOP
  IF jsonb_typeof(item) IS DISTINCT FROM 'object' OR NOT (item ?& ARRAY['line','project_id'])
  OR (SELECT count(*) FROM jsonb_object_keys(item))<>2 OR jsonb_typeof(item->'line') IS DISTINCT FROM 'number'
  OR coalesce(item->>'line','') !~ '^[0-9]{1,3}$' OR jsonb_typeof(item->'project_id') NOT IN ('null','string')
  THEN RAISE EXCEPTION 'Invalid line assignment'; END IF;
  idx:=(item->>'line')::integer;
  IF idx<0 OR idx>=n OR idx=ANY(seen) THEN RAISE EXCEPTION 'Duplicate or unavailable receipt line'; END IF;
  seen:=array_append(seen,idx);
  p:=(item->>'project_id')::uuid;
  IF p IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.projects WHERE id=p) THEN RAISE EXCEPTION 'Project unavailable'; END IF;
 END LOOP;
 NEW.created_by:=auth.uid();NEW.created_at:=clock_timestamp();NEW.note:=btrim(NEW.note);
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_receipt_allocation_plan() FROM PUBLIC,anon;
CREATE TRIGGER guard_receipt_allocation_plan BEFORE INSERT ON public.expense_receipt_allocation_plans FOR EACH ROW EXECUTE FUNCTION public.guard_receipt_allocation_plan();

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('b2b722bc45a0b44b1e62938f31cb57a0d994ad5d20269cd8f8fac2367dc2e703', 1796342400044);

-- 0057_receipt_cost_publications
-- Publication remains OFF until every expense-cost reader is verified.
CREATE TABLE public.receipt_allocation_release (
 singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
 enabled boolean NOT NULL DEFAULT false
);
INSERT INTO public.receipt_allocation_release(singleton,enabled) VALUES(true,false);
ALTER TABLE public.receipt_allocation_release ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.receipt_allocation_release FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.receipt_allocation_release TO authenticated;
CREATE POLICY receipt_release_read ON public.receipt_allocation_release FOR SELECT TO authenticated USING(true);
--> statement-breakpoint
-- Exact numeric arithmetic: allocate signed shared charges over positive lines,
-- distributing residual cents by largest remainder, then original line order.
-- Only derived project totals are exposed; the original receipt remains private.
CREATE FUNCTION public.calculate_receipt_project_totals(_receipt jsonb,_assignments jsonb)
 RETURNS jsonb LANGUAGE plpgsql IMMUTABLE SECURITY INVOKER SET search_path='' AS $$
DECLARE result jsonb; total numeric; n integer; tax numeric; discount numeric; other numeric;
BEGIN
 IF jsonb_typeof(_receipt->'items') IS DISTINCT FROM 'array' OR jsonb_typeof(_assignments) IS DISTINCT FROM 'array'
 OR octet_length(_receipt::text)>300000 OR octet_length(_assignments::text)>40000 THEN RAISE EXCEPTION 'Invalid receipt allocation'; END IF;
 n:=jsonb_array_length(_receipt->'items');
 IF n NOT BETWEEN 1 AND 200 OR jsonb_array_length(_assignments)<>n THEN RAISE EXCEPTION 'Assign every receipt line'; END IF;
 IF EXISTS(SELECT 1 FROM jsonb_array_elements(_receipt->'items') i WHERE coalesce(i->>'lineTotal','') !~ '^-?[0-9]{1,9}([.][0-9]{1,2})?$')
 OR EXISTS(SELECT 1 FROM unnest(ARRAY['tax','discount','otherCharges','total']) k WHERE coalesce(_receipt->>k,'') !~ '^-?[0-9]{1,9}([.][0-9]{1,2})?$')
 THEN RAISE EXCEPTION 'Invalid receipt amounts'; END IF;
 tax:=(_receipt->>'tax')::numeric*100; discount:=(_receipt->>'discount')::numeric*100; other:=(_receipt->>'otherCharges')::numeric*100; total:=(_receipt->>'total')::numeric*100;
 IF total<=0 OR discount<0 OR (SELECT sum((i->>'lineTotal')::numeric*100) FROM jsonb_array_elements(_receipt->'items') i)+tax-discount+other<>total THEN RAISE EXCEPTION 'Receipt does not reconcile'; END IF;
 IF EXISTS(SELECT 1 FROM jsonb_array_elements(_assignments) a WHERE jsonb_typeof(a) IS DISTINCT FROM 'object' OR NOT(a ?& ARRAY['line','project_id']) OR coalesce(a->>'line','') !~ '^[0-9]{1,3}$' OR jsonb_typeof(a->'project_id') NOT IN ('null','string'))
 THEN RAISE EXCEPTION 'Invalid assignment'; END IF;
 IF (SELECT count(DISTINCT (a->>'line')::integer) FROM jsonb_array_elements(_assignments) a)<>n
 OR EXISTS(SELECT 1 FROM jsonb_array_elements(_assignments) a WHERE (a->>'line')::integer NOT BETWEEN 0 AND n-1)
 THEN RAISE EXCEPTION 'Duplicate or unavailable line'; END IF;
 WITH lines AS (
  SELECT (i.ordinality-1)::integer AS line,(i.value->>'lineTotal')::numeric*100 AS base
  FROM jsonb_array_elements(_receipt->'items') WITH ORDINALITY i(value,ordinality)
 ), weights AS (
  SELECT *,greatest(base,0) AS weight,sum(greatest(base,0)) OVER() AS denominator FROM lines
 ), shares AS (
  SELECT w.line,w.base,c.kind,c.amount,
   div(abs(c.amount)*w.weight,w.denominator) AS quotient,
   mod(abs(c.amount)*w.weight,w.denominator) AS remainder
  FROM weights w CROSS JOIN (VALUES ('tax',tax),('discount',-discount),('other',other)) c(kind,amount)
 ), ranked AS (
  SELECT *,row_number() OVER(PARTITION BY kind ORDER BY remainder DESC,line) AS rank,
   abs(amount)-sum(quotient) OVER(PARTITION BY kind) AS residual FROM shares
 ), line_totals AS (
  SELECT line,base+sum(sign(amount)*(quotient+CASE WHEN rank<=residual THEN 1 ELSE 0 END)) AS total_cents
  FROM ranked GROUP BY line,base
 ), project_totals AS (
  SELECT (a->>'project_id')::uuid AS project_id,sum(l.total_cents) AS total_cents
  FROM line_totals l JOIN jsonb_array_elements(_assignments) a ON (a->>'line')::integer=l.line
  GROUP BY (a->>'project_id')::uuid
 )
 SELECT jsonb_agg(jsonb_build_object('project_id',project_id,'total_cents',total_cents) ORDER BY project_id NULLS FIRST)
 INTO result FROM project_totals;
 IF result IS NULL OR (SELECT sum((x->>'total_cents')::numeric) FROM jsonb_array_elements(result) x) IS DISTINCT FROM total THEN RAISE EXCEPTION 'Allocation total mismatch'; END IF;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION public.calculate_receipt_project_totals(jsonb,jsonb) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.calculate_receipt_project_totals(jsonb,jsonb) TO authenticated;
--> statement-breakpoint
CREATE TABLE public.expense_allocation_publications (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 expense_id uuid NOT NULL REFERENCES public.expenses(id) ON DELETE RESTRICT,
 plan_id uuid NOT NULL UNIQUE REFERENCES public.expense_receipt_allocation_plans(id) ON DELETE RESTRICT,
 revision integer NOT NULL CHECK(revision>0),
 project_totals jsonb NOT NULL CHECK(jsonb_typeof(project_totals)='array' AND jsonb_array_length(project_totals) BETWEEN 1 AND 200),
 created_by uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE RESTRICT,
 created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(expense_id,revision)
);
ALTER TABLE public.expense_allocation_publications ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.expense_allocation_publications FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.expense_allocation_publications TO authenticated;
GRANT INSERT(expense_id,plan_id) ON public.expense_allocation_publications TO authenticated;
-- Published aggregates follow visibility of their parent expense, not private receipt access.
CREATE POLICY receipt_publication_read ON public.expense_allocation_publications FOR SELECT TO authenticated
 USING(EXISTS(SELECT 1 FROM public.expenses e WHERE e.id=expense_id));
CREATE POLICY receipt_publication_insert ON public.expense_allocation_publications FOR INSERT TO authenticated
 WITH CHECK(created_by=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
CREATE FUNCTION public.guard_receipt_publication() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE e public.expenses%ROWTYPE; p public.expense_receipt_allocation_plans%ROWTYPE; receipt jsonb; previous_revision integer;
BEGIN
 IF auth.uid() IS NULL OR NOT coalesce(public.can_write('finance'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active) THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 IF NOT EXISTS(SELECT 1 FROM public.receipt_allocation_release WHERE singleton AND enabled) THEN RAISE EXCEPTION 'Receipt allocation publication disabled pending reporting acceptance'; END IF;
 SELECT * INTO e FROM public.expenses WHERE id=NEW.expense_id FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Expense unavailable'; END IF;
 SELECT * INTO p FROM public.expense_receipt_allocation_plans WHERE id=NEW.plan_id AND expense_id=e.id;
 IF NOT FOUND OR p.expected_project_id IS DISTINCT FROM e.project_id OR p.revision<>(SELECT max(revision) FROM public.expense_receipt_allocation_plans WHERE expense_id=e.id)
 THEN RAISE EXCEPTION 'Review the latest allocation plan'; END IF;
 SELECT coalesce(max(revision),0) INTO previous_revision FROM public.expense_allocation_publications WHERE expense_id=e.id;
 IF p.revision<=previous_revision THEN RAISE EXCEPTION 'Allocation already published'; END IF;
 SELECT reviewed INTO receipt FROM public.expense_receipts WHERE expense_id=e.id;
 IF NOT FOUND OR (receipt->>'total')::numeric IS DISTINCT FROM e.amount THEN RAISE EXCEPTION 'Original receipt mismatch'; END IF;
 IF EXISTS(SELECT 1 FROM jsonb_array_elements(p.assignments) a WHERE a->>'project_id' IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.projects WHERE id=(a->>'project_id')::uuid))
 THEN RAISE EXCEPTION 'Allocation project unavailable'; END IF;
 NEW.revision:=p.revision;NEW.project_totals:=public.calculate_receipt_project_totals(receipt,p.assignments);
 NEW.created_by:=auth.uid();NEW.created_at:=clock_timestamp();RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_receipt_publication() FROM PUBLIC,anon;
CREATE TRIGGER guard_receipt_publication BEFORE INSERT ON public.expense_allocation_publications FOR EACH ROW EXECUTE FUNCTION public.guard_receipt_publication();
--> statement-breakpoint
CREATE FUNCTION public.guard_published_receipt_project() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF NEW.project_id IS DISTINCT FROM OLD.project_id AND EXISTS(SELECT 1 FROM public.expense_allocation_publications WHERE expense_id=OLD.id)
 THEN RAISE EXCEPTION 'Revise the published receipt allocation instead'; END IF;
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_published_receipt_project() FROM PUBLIC,anon;
CREATE TRIGGER guard_published_receipt_project BEFORE UPDATE ON public.expenses FOR EACH ROW EXECUTE FUNCTION public.guard_published_receipt_project();
--> statement-breakpoint
-- One cost row per effective project/company allocation, or the original expense
-- when no publication exists. Parent expense IDs remain the evidence identity.
CREATE VIEW public.expense_project_cost_rows WITH (security_invoker=true) AS
 SELECT CASE WHEN p.id IS NULL THEN e.id::text ELSE e.id::text||':'||coalesce(a.value->>'project_id','company') END AS id,
 e.id AS expense_id,
 CASE WHEN p.id IS NULL THEN e.project_id ELSE (a.value->>'project_id')::uuid END AS project_id,
 CASE WHEN p.id IS NULL THEN e.amount ELSE (a.value->>'total_cents')::numeric/100 END AS amount,
 e.vendor,e.category,e.expense_date,e.receipt_url,coalesce(p.revision,0) AS allocation_revision
 FROM public.expenses e
 LEFT JOIN LATERAL (SELECT id,revision,project_totals FROM public.expense_allocation_publications WHERE expense_id=e.id ORDER BY revision DESC LIMIT 1) p ON true
 LEFT JOIN LATERAL jsonb_array_elements(p.project_totals) a(value) ON true;
REVOKE ALL ON public.expense_project_cost_rows FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.expense_project_cost_rows TO authenticated;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('1a227bb99e64c04785da5d0c183895dcc700ad6237e9767aca8924e264474db1', 1796342400045);

-- 0058_receipt_review_drafts
-- Personal, unposted receipt review drafts. Original image is not stored here.
CREATE TABLE public.expense_receipt_drafts (
 id uuid PRIMARY KEY,
 owner_id uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE RESTRICT,
 source_sha256 text NOT NULL CHECK(source_sha256 ~ '^[0-9a-f]{64}$'),
 source_mime text NOT NULL CHECK(source_mime IN ('image/jpeg','image/png','image/webp')),
 source_size integer NOT NULL CHECK(source_size BETWEEN 12 AND 4194304),
 review jsonb NOT NULL CHECK(jsonb_typeof(review)='object' AND octet_length(review::text)<=300000),
 project_id uuid REFERENCES public.projects(id) ON DELETE RESTRICT,
 attribution_chosen boolean NOT NULL DEFAULT false CHECK(attribution_chosen OR project_id IS NULL),
 category text NOT NULL DEFAULT '' CHECK(char_length(category)<=100),
 revision integer NOT NULL DEFAULT 1 CHECK(revision>0),
 archived boolean NOT NULL DEFAULT false,
 created_at timestamptz NOT NULL DEFAULT now(),
 updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX expense_receipt_drafts_owner_recent ON public.expense_receipt_drafts(owner_id,archived,updated_at DESC,id);
ALTER TABLE public.expense_receipt_drafts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.expense_receipt_drafts FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.expense_receipt_drafts TO authenticated;
GRANT INSERT(id,source_sha256,source_mime,source_size,review,project_id,attribution_chosen,category) ON public.expense_receipt_drafts TO authenticated;
GRANT UPDATE(review,project_id,attribution_chosen,category,revision,archived) ON public.expense_receipt_drafts TO authenticated;
CREATE POLICY receipt_draft_read ON public.expense_receipt_drafts FOR SELECT TO authenticated
 USING(owner_id=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY receipt_draft_insert ON public.expense_receipt_drafts FOR INSERT TO authenticated
 WITH CHECK(owner_id=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY receipt_draft_update ON public.expense_receipt_drafts FOR UPDATE TO authenticated
 USING(owner_id=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active))
 WITH CHECK(owner_id=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
CREATE FUNCTION public.guard_receipt_draft() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF auth.uid() IS NULL OR NEW.owner_id IS DISTINCT FROM auth.uid() OR NOT coalesce(public.can_write('finance'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active)
 THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 IF EXISTS(SELECT 1 FROM public.expenses WHERE id=NEW.id) OR EXISTS(SELECT 1 FROM public.expense_receipts WHERE expense_id=NEW.id OR sha256=NEW.source_sha256)
 THEN RAISE EXCEPTION 'Receipt already posted; open the original expense'; END IF;
 IF TG_OP='UPDATE' THEN
  IF OLD.archived OR NEW.revision<>OLD.revision+1 THEN RAISE EXCEPTION 'Draft changed or archived; reload'; END IF;
  IF NEW.id IS DISTINCT FROM OLD.id OR NEW.owner_id IS DISTINCT FROM OLD.owner_id OR NEW.source_sha256 IS DISTINCT FROM OLD.source_sha256 OR NEW.source_mime IS DISTINCT FROM OLD.source_mime OR NEW.source_size IS DISTINCT FROM OLD.source_size OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN RAISE EXCEPTION 'Original draft identity cannot change'; END IF;
 ELSE NEW.revision:=1;NEW.archived:=false; END IF;
 IF jsonb_typeof(NEW.review->'items') IS DISTINCT FROM 'array' OR jsonb_array_length(NEW.review->'items')>200
 THEN RAISE EXCEPTION 'Invalid draft items'; END IF;
 IF NEW.project_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.projects WHERE id=NEW.project_id) THEN RAISE EXCEPTION 'Project unavailable'; END IF;
 NEW.updated_at:=clock_timestamp();RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_receipt_draft() FROM PUBLIC,anon;
CREATE TRIGGER guard_receipt_draft BEFORE INSERT OR UPDATE ON public.expense_receipt_drafts FOR EACH ROW EXECUTE FUNCTION public.guard_receipt_draft();
--> statement-breakpoint
-- A draft is a separate workflow, never a cost. Status follows posted evidence,
-- even when the post response was lost. No expense mutation is performed here.
CREATE VIEW public.expense_receipt_draft_queue WITH (security_invoker=true) AS
 SELECT d.*,CASE WHEN EXISTS(SELECT 1 FROM public.expense_receipts r WHERE r.expense_id=d.id OR r.sha256=d.source_sha256)
 THEN 'posted' WHEN d.archived THEN 'archived' ELSE 'draft' END AS status
 FROM public.expense_receipt_drafts d;
REVOKE ALL ON public.expense_receipt_draft_queue FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.expense_receipt_draft_queue TO authenticated;

--> statement-breakpoint
-- Also check the saved fingerprint at the database posting boundary for an
-- employee's own resumed draft. The existing receipt validation still checks
-- the original storage path, totals, actor and expense.
CREATE FUNCTION public.guard_posted_receipt_draft() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE d public.expense_receipt_drafts%ROWTYPE; suffix text;
BEGIN
 SELECT * INTO d FROM public.expense_receipt_drafts WHERE id=NEW.expense_id AND owner_id=auth.uid() FOR UPDATE;
 IF FOUND THEN
  suffix:=CASE d.source_mime WHEN 'image/jpeg' THEN '.jpg' WHEN 'image/png' THEN '.png' ELSE '.webp' END;
  IF d.archived OR NEW.sha256 IS DISTINCT FROM d.source_sha256 OR right(NEW.storage_path,length(suffix))<>suffix THEN
   RAISE EXCEPTION 'Saved receipt original changed or draft archived';
  END IF;
 END IF;
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_posted_receipt_draft() FROM PUBLIC,anon;
CREATE TRIGGER a_guard_posted_receipt_draft BEFORE INSERT ON public.expense_receipts FOR EACH ROW EXECUTE FUNCTION public.guard_posted_receipt_draft();

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('b37e9ef3588b3f4c011e4f6efca4590f2b1973329b2133957633dd0f0a22e483', 1796342400046);

-- 0059_receipt_pdf_support
-- Candidate: PDF receipt support. Do not enable before provider, bucket,
-- browser and native DB acceptance. Existing image policy is unchanged.
CREATE TABLE public.receipt_pdf_release (
 singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
 enabled boolean NOT NULL DEFAULT false
);
INSERT INTO public.receipt_pdf_release(singleton,enabled) VALUES(true,false);
ALTER TABLE public.receipt_pdf_release ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.receipt_pdf_release FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.receipt_pdf_release TO authenticated;
CREATE POLICY receipt_pdf_release_read ON public.receipt_pdf_release FOR SELECT TO authenticated USING(true);
--> statement-breakpoint
ALTER TABLE public.expense_receipt_drafts DROP CONSTRAINT expense_receipt_drafts_source_mime_check;
ALTER TABLE public.expense_receipt_drafts ADD CONSTRAINT expense_receipt_drafts_source_mime_check CHECK(source_mime IN ('image/jpeg','image/png','image/webp','application/pdf'));
CREATE POLICY expense_receipt_pdf_insert ON storage.objects FOR INSERT TO authenticated
 WITH CHECK(bucket_id='expense-receipts' AND (storage.foldername(name))[1]=auth.uid()::text
 AND name ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}/[0-9a-f]{64}[.]pdf$'
 AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active)
 AND EXISTS(SELECT 1 FROM public.receipt_pdf_release WHERE singleton AND enabled));
--> statement-breakpoint
CREATE OR REPLACE FUNCTION public.validate_expense_receipt() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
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
 IF NEW.storage_path NOT IN (NEW.created_by::text||'/'||NEW.expense_id::text||'/'||NEW.sha256||'.jpg',NEW.created_by::text||'/'||NEW.expense_id::text||'/'||NEW.sha256||'.png',NEW.created_by::text||'/'||NEW.expense_id::text||'/'||NEW.sha256||'.webp',NEW.created_by::text||'/'||NEW.expense_id::text||'/'||NEW.sha256||'.pdf') THEN RAISE EXCEPTION 'Invalid receipt path'; END IF;
 IF right(NEW.storage_path,4)='.pdf' AND NOT EXISTS(SELECT 1 FROM public.receipt_pdf_release WHERE singleton AND enabled) THEN RAISE EXCEPTION 'PDF receipt posting disabled'; END IF;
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
CREATE OR REPLACE FUNCTION public.guard_posted_receipt_draft() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE d public.expense_receipt_drafts%ROWTYPE; suffix text;
BEGIN
 SELECT * INTO d FROM public.expense_receipt_drafts WHERE id=NEW.expense_id AND owner_id=auth.uid() FOR UPDATE;
 IF FOUND THEN
  suffix:=CASE d.source_mime WHEN 'image/jpeg' THEN '.jpg' WHEN 'image/png' THEN '.png' WHEN 'application/pdf' THEN '.pdf' ELSE '.webp' END;
  IF d.archived OR NEW.sha256 IS DISTINCT FROM d.source_sha256 OR right(NEW.storage_path,length(suffix))<>suffix THEN
   RAISE EXCEPTION 'Saved receipt original changed or draft archived';
  END IF;
 END IF;
 RETURN NEW;
END $$;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('6864e8d5de8a431ac9d1de2bf79b873430d84530a27a3521b868a56bcdcdb1b6', 1796342400047);

-- 0060_receipt_draft_originals
-- Restrictive policy supplements the original permissive policies, so another
-- permissive SELECT policy cannot expose an unposted original in this bucket.
CREATE POLICY expense_receipt_original_privacy ON storage.objects AS RESTRICTIVE FOR SELECT TO public
 USING(bucket_id IS DISTINCT FROM 'expense-receipts' OR
 (auth.uid() IS NOT NULL AND public.can_write('finance')
 AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active)
 AND ((storage.foldername(name))[1]=auth.uid()::text
 OR EXISTS(SELECT 1 FROM public.expense_receipts r WHERE r.storage_path=storage.objects.name))));
--> statement-breakpoint
-- Presence is derived from actual object metadata, never a client flag.
-- Existing 0046 columns stay in the same order for CREATE OR REPLACE VIEW.
CREATE OR REPLACE VIEW public.expense_receipt_draft_queue WITH (security_invoker=true) AS
 SELECT d.*,CASE WHEN EXISTS(SELECT 1 FROM public.expense_receipts r WHERE r.expense_id=d.id OR r.sha256=d.source_sha256)
 THEN 'posted' WHEN d.archived THEN 'archived' ELSE 'draft' END AS status,
 EXISTS(SELECT 1 FROM storage.objects o WHERE o.bucket_id='expense-receipts'
 AND o.name=d.owner_id::text||'/'||d.id::text||'/'||d.source_sha256||
 CASE d.source_mime WHEN 'image/jpeg' THEN '.jpg' WHEN 'image/png' THEN '.png' WHEN 'application/pdf' THEN '.pdf' ELSE '.webp' END) AS original_retained
 FROM public.expense_receipt_drafts d;
REVOKE ALL ON public.expense_receipt_draft_queue FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.expense_receipt_draft_queue TO authenticated;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('d7ccbbc24e416b5c2b88cd5021ec9b4c1ab9d34ebfaa71f3035048739564a980', 1796342400048);

-- 0061_receipt_batch_recognition
-- Separate batch recognition release; disabled until provider/cost acceptance.
CREATE TABLE public.receipt_batch_recognition_release (
 singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
 enabled boolean NOT NULL DEFAULT false
);
INSERT INTO public.receipt_batch_recognition_release(singleton,enabled) VALUES(true,false);
ALTER TABLE public.receipt_batch_recognition_release ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.receipt_batch_recognition_release FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.receipt_batch_recognition_release TO authenticated;
CREATE POLICY receipt_batch_release_read ON public.receipt_batch_recognition_release FOR SELECT TO authenticated USING(true);
--> statement-breakpoint
-- A reservation is consumed even on provider failure or lost response.
-- No authenticated role can erase or refund a reservation.
CREATE TABLE public.receipt_recognition_attempts (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 owner_id uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE RESTRICT,
 draft_id uuid NOT NULL REFERENCES public.expense_receipt_drafts(id) ON DELETE RESTRICT,
 draft_revision integer NOT NULL CHECK(draft_revision>0),
 reserved_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX receipt_recognition_owner_day ON public.receipt_recognition_attempts(owner_id,reserved_at);
CREATE INDEX receipt_recognition_draft ON public.receipt_recognition_attempts(draft_id,reserved_at DESC);
ALTER TABLE public.receipt_recognition_attempts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.receipt_recognition_attempts FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.receipt_recognition_attempts TO authenticated;
GRANT INSERT(draft_id,draft_revision) ON public.receipt_recognition_attempts TO authenticated;
CREATE POLICY receipt_recognition_read ON public.receipt_recognition_attempts FOR SELECT TO authenticated
 USING(owner_id=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
CREATE POLICY receipt_recognition_insert ON public.receipt_recognition_attempts FOR INSERT TO authenticated
 WITH CHECK(owner_id=auth.uid() AND public.can_write('finance') AND EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active));
--> statement-breakpoint
CREATE FUNCTION public.guard_receipt_recognition_attempt() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE d public.expense_receipt_drafts%ROWTYPE; t timestamptz; day_start timestamptz;
BEGIN
 IF auth.uid() IS NULL OR NOT coalesce(public.can_write('finance'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active)
 THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 IF NOT EXISTS(SELECT 1 FROM public.receipt_batch_recognition_release WHERE singleton AND enabled)
 THEN RAISE EXCEPTION 'Batch recognition disabled'; END IF;
 IF current_setting('transaction_isolation')<>'read committed' THEN RAISE EXCEPTION 'Recognition requires read committed isolation'; END IF;
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(auth.uid()::text,498461));
 SELECT * INTO d FROM public.expense_receipt_drafts WHERE id=NEW.draft_id AND owner_id=auth.uid() FOR UPDATE;
 IF NOT FOUND OR d.archived OR d.revision<>NEW.draft_revision OR d.review IS DISTINCT FROM '{"vendor":null,"date":null,"receiptNumber":null,"currency":null,"items":[{"description":"","sku":null,"quantity":null,"unit":null,"unitPrice":null,"lineTotal":null}],"subtotal":null,"tax":null,"discount":null,"otherCharges":null,"total":null,"warnings":[]}'::jsonb
 THEN RAISE EXCEPTION 'Only an unchanged blank draft can be recognized'; END IF;
 IF NOT EXISTS(SELECT 1 FROM public.expense_receipt_draft_queue WHERE id=d.id AND status='draft' AND original_retained)
 THEN RAISE EXCEPTION 'Retained original unavailable'; END IF;
 t:=clock_timestamp(); day_start:=date_trunc('day',t AT TIME ZONE 'UTC') AT TIME ZONE 'UTC';
 IF (SELECT count(*) FROM public.receipt_recognition_attempts WHERE owner_id=auth.uid() AND reserved_at>=day_start)>=20
 THEN RAISE EXCEPTION 'Daily batch recognition attempt limit reached'; END IF;
 IF (SELECT count(*) FROM public.receipt_recognition_attempts WHERE draft_id=d.id)>=3
 THEN RAISE EXCEPTION 'Draft attempt limit reached; use manual review'; END IF;
 IF EXISTS(SELECT 1 FROM public.receipt_recognition_attempts WHERE draft_id=d.id AND reserved_at>t-interval '3 minutes')
 THEN RAISE EXCEPTION 'Previous attempt may still be running; wait before retrying'; END IF;
 NEW.owner_id:=auth.uid(); NEW.reserved_at:=t; RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_receipt_recognition_attempt() FROM PUBLIC,anon;
CREATE TRIGGER guard_receipt_recognition_attempt BEFORE INSERT ON public.receipt_recognition_attempts FOR EACH ROW EXECUTE FUNCTION public.guard_receipt_recognition_attempt();

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('1a9a93de356b2e85a368ef0467ba3dbc06a1ae2cdcd67a65a3fefa1e19cf901b', 1796342400049);

-- 0062_company_receipt_command
-- Read-only owner oversight. Personal draft and storage policies unchanged.
CREATE FUNCTION public.read_company_receipt_command(_start date,_end date)
 RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE result jsonb; n bigint;
BEGIN
 IF auth.uid() IS NULL OR NOT coalesce(public.can_write('finance'),false)
 OR NOT EXISTS(SELECT 1 FROM public.profiles p WHERE p.id=auth.uid() AND p.is_active)
 OR NOT EXISTS(SELECT 1 FROM public.user_roles r WHERE r.user_id=auth.uid() AND r.role::text='owner_admin')
 THEN RAISE EXCEPTION 'Active owner administrator required' USING ERRCODE='42501'; END IF;
 IF _start IS NULL OR _end IS NULL OR _end-_start NOT BETWEEN 0 AND 30 THEN RAISE EXCEPTION 'Choose a 1–31 day activity range'; END IF;
 WITH open_drafts AS (
  SELECT d.* FROM public.expense_receipt_drafts d
  WHERE NOT d.archived AND NOT EXISTS(SELECT 1 FROM public.expense_receipts r WHERE r.expense_id=d.id OR r.sha256=d.source_sha256)
  ORDER BY d.updated_at,d.id LIMIT 2001
 ), reviewed AS (
  SELECT d.id,d.owner_id AS employee_id,coalesce(nullif(btrim(p.full_name),''),'Team member') AS employee_name,
   coalesce(p.is_active,false) AS employee_active,d.created_at,d.updated_at,d.attribution_chosen,
   EXISTS(SELECT 1 FROM storage.objects o WHERE o.bucket_id='expense-receipts'
    AND o.name=d.owner_id::text||'/'||d.id::text||'/'||d.source_sha256||
    CASE d.source_mime WHEN 'image/jpeg' THEN '.jpg' WHEN 'image/png' THEN '.png' WHEN 'application/pdf' THEN '.pdf' ELSE '.webp' END) AS original_retained,
   d.review='{"vendor":null,"date":null,"receiptNumber":null,"currency":null,"items":[{"description":"","sku":null,"quantity":null,"unit":null,"unitPrice":null,"lineTotal":null}],"subtotal":null,"tax":null,"discount":null,"otherCharges":null,"total":null,"warnings":[]}'::jsonb AS blank,
   NOT coalesce(
    nullif(btrim(d.review->>'vendor'),'') IS NOT NULL
    AND coalesce(d.review->>'date','') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
    AND d.review->>'currency'='USD'
    AND d.review->'warnings'='[]'::jsonb
    AND line_stats.n BETWEEN 1 AND 200 AND line_stats.all_valid
    AND amounts.total>0 AND amounts.discount>=0
    AND (d.review->>'subtotal' IS NULL OR amounts.subtotal=line_stats.line_sum)
    AND line_stats.line_sum+amounts.tax-amounts.discount+amounts.other=amounts.total
   ,false) AS review_issue,
   (SELECT count(*) FROM public.receipt_recognition_attempts a WHERE a.draft_id=d.id) AS attempts
  FROM open_drafts d LEFT JOIN public.profiles p ON p.id=d.owner_id
  CROSS JOIN LATERAL (
   SELECT count(*) AS n,
    bool_and(nullif(btrim(i->>'description'),'') IS NOT NULL AND coalesce(i->>'lineTotal','') ~ '^-?[0-9]{1,9}([.][0-9]{1,2})?$') AS all_valid,
    sum(CASE WHEN coalesce(i->>'lineTotal','') ~ '^-?[0-9]{1,9}([.][0-9]{1,2})?$' THEN (i->>'lineTotal')::numeric END) AS line_sum
   FROM jsonb_array_elements(CASE WHEN jsonb_typeof(d.review->'items')='array' THEN d.review->'items' ELSE '[]'::jsonb END) i
  ) line_stats
  CROSS JOIN LATERAL (SELECT
   CASE WHEN coalesce(d.review->>'total','') ~ '^-?[0-9]{1,9}([.][0-9]{1,2})?$' THEN (d.review->>'total')::numeric END AS total,
   CASE WHEN coalesce(d.review->>'subtotal','') ~ '^-?[0-9]{1,9}([.][0-9]{1,2})?$' THEN (d.review->>'subtotal')::numeric END AS subtotal,
   CASE WHEN coalesce(d.review->>'tax','') ~ '^-?[0-9]{1,9}([.][0-9]{1,2})?$' THEN (d.review->>'tax')::numeric END AS tax,
   CASE WHEN coalesce(d.review->>'discount','') ~ '^-?[0-9]{1,9}([.][0-9]{1,2})?$' THEN (d.review->>'discount')::numeric END AS discount,
   CASE WHEN coalesce(d.review->>'otherCharges','') ~ '^-?[0-9]{1,9}([.][0-9]{1,2})?$' THEN (d.review->>'otherCharges')::numeric END AS other
  ) amounts
 ), activity AS (
  SELECT employee_id,sum(drafts_created) AS drafts_created,sum(receipts_posted) AS receipts_posted,sum(attempts_reserved) AS attempts_reserved
  FROM (
   SELECT owner_id AS employee_id,count(*) AS drafts_created,0::bigint AS receipts_posted,0::bigint AS attempts_reserved
   FROM public.expense_receipt_drafts WHERE created_at>=(_start::timestamp AT TIME ZONE 'UTC') AND created_at<((_end+1)::timestamp AT TIME ZONE 'UTC') GROUP BY owner_id
   UNION ALL
   SELECT created_by,0,count(*),0 FROM public.expense_receipts
   WHERE created_at>=(_start::timestamp AT TIME ZONE 'UTC') AND created_at<((_end+1)::timestamp AT TIME ZONE 'UTC') GROUP BY created_by
   UNION ALL
   SELECT owner_id,0,0,count(*) FROM public.receipt_recognition_attempts
   WHERE reserved_at>=(_start::timestamp AT TIME ZONE 'UTC') AND reserved_at<((_end+1)::timestamp AT TIME ZONE 'UTC') GROUP BY owner_id
  ) a GROUP BY employee_id
 ), named_activity AS (
  SELECT a.*,coalesce(nullif(btrim(p.full_name),''),'Team member') AS employee_name,coalesce(p.is_active,false) AS employee_active
  FROM activity a LEFT JOIN public.profiles p ON p.id=a.employee_id ORDER BY a.employee_id LIMIT 2001
 )
 SELECT jsonb_build_object(
  'asOf',statement_timestamp(),
  'drafts',coalesce((SELECT jsonb_agg(to_jsonb(r) ORDER BY r.updated_at,r.id) FROM reviewed r),'[]'::jsonb),
  'activity',coalesce((SELECT jsonb_agg(to_jsonb(a) ORDER BY a.employee_name,a.employee_id) FROM named_activity a),'[]'::jsonb),
  'missingReceiptReferences',(SELECT count(*) FROM public.expenses e WHERE e.expense_date BETWEEN _start AND _end
   AND nullif(btrim(e.receipt_url),'') IS NULL AND NOT EXISTS(SELECT 1 FROM public.expense_receipts r WHERE r.expense_id=e.id))
 ),greatest((SELECT count(*) FROM reviewed),(SELECT count(*) FROM named_activity))
 INTO result,n;
 IF n>2000 OR octet_length(result::text)>2000000 THEN RAISE EXCEPTION 'Receipt oversight exceeds bounded snapshot; no partial totals returned'; END IF;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION public.read_company_receipt_command(date,date) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.read_company_receipt_command(date,date) TO authenticated;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('4932eb1dc365528882c657426cafab69b4882aef21154ebc0966105135eb960d', 1796342400050);

-- 0063_receipt_intake_allocations
-- Persist fully reconciled intake allocations alongside the reviewed draft.
ALTER TABLE public.expense_receipt_drafts ADD COLUMN intake_assignments jsonb;
GRANT INSERT(intake_assignments),UPDATE(intake_assignments) ON public.expense_receipt_drafts TO authenticated;
CREATE FUNCTION public.guard_intake_assignments() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF NEW.intake_assignments IS NULL THEN RETURN NEW; END IF;
 IF NEW.project_id IS NOT NULL OR NOT NEW.attribution_chosen THEN RAISE EXCEPTION 'Split attribution must replace the whole-expense choice'; END IF;
 -- The UI clears assignments on line edits; the saved revision and full review
 -- are rechecked at posting. Identical reassignment after editing is allowed.
 PERFORM public.calculate_receipt_project_totals(NEW.review,NEW.intake_assignments);
 IF EXISTS(SELECT 1 FROM jsonb_array_elements(NEW.intake_assignments) a WHERE a->>'project_id' IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.projects p WHERE p.id=(a->>'project_id')::uuid))
 THEN RAISE EXCEPTION 'Allocation project unavailable'; END IF;
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_intake_assignments() FROM PUBLIC,anon;
CREATE TRIGGER guard_intake_assignments BEFORE INSERT OR UPDATE ON public.expense_receipt_drafts FOR EACH ROW EXECUTE FUNCTION public.guard_intake_assignments();
--> statement-breakpoint
CREATE OR REPLACE VIEW public.expense_receipt_draft_queue WITH (security_invoker=true) AS
 SELECT d.id,d.owner_id,d.source_sha256,d.source_mime,d.source_size,d.review,d.project_id,d.attribution_chosen,d.category,d.revision,d.archived,d.created_at,d.updated_at,
 CASE WHEN EXISTS(SELECT 1 FROM public.expense_receipts r WHERE r.expense_id=d.id OR r.sha256=d.source_sha256)
 THEN 'posted' WHEN d.archived THEN 'archived' ELSE 'draft' END AS status,
 EXISTS(SELECT 1 FROM storage.objects o WHERE o.bucket_id='expense-receipts'
 AND o.name=d.owner_id::text||'/'||d.id::text||'/'||d.source_sha256||
 CASE d.source_mime WHEN 'image/jpeg' THEN '.jpg' WHEN 'image/png' THEN '.png' WHEN 'application/pdf' THEN '.pdf' ELSE '.webp' END) AS original_retained,
 d.intake_assignments
 FROM public.expense_receipt_drafts d;
REVOKE ALL ON public.expense_receipt_draft_queue FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.expense_receipt_draft_queue TO authenticated;
--> statement-breakpoint
-- A new split expense and its first publication succeed or roll back together.
-- Retry verifies the original immutable revision, never publishes a new plan.
CREATE FUNCTION public.post_reviewed_split_expense(_id uuid,_path text,_sha256 text,_review jsonb,_category text,_duplicate_ack boolean,_assignments jsonb,_draft_revision integer)
 RETURNS uuid LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE d public.expense_receipt_drafts%ROWTYPE; plan uuid; result uuid;
 vendor_key text:=lower(regexp_replace(btrim(_review->>'vendor'),'[[:space:]]+',' ','g'));
 purchase_date date:=(_review->>'date')::date; receipt_amount numeric:=(_review->>'total')::numeric;
BEGIN
 IF auth.uid() IS NULL OR NOT coalesce(public.can_write('finance'),false) OR NOT EXISTS(SELECT 1 FROM public.profiles WHERE id=auth.uid() AND is_active) THEN RAISE EXCEPTION 'Active finance permission required'; END IF;
 IF NOT EXISTS(SELECT 1 FROM public.receipt_allocation_release WHERE singleton AND enabled) THEN RAISE EXCEPTION 'Split posting disabled pending reporting acceptance'; END IF;
 IF _draft_revision IS NULL OR _draft_revision<1 THEN RAISE EXCEPTION 'Save the reviewed split draft first'; END IF;
 PERFORM public.calculate_receipt_project_totals(_review,_assignments);
 -- Match the existing posting RPC purchase-key lock ordering.
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(coalesce(vendor_key,'')||'|'||purchase_date::text||'|'||receipt_amount::numeric(12,2)::text,0));
 IF EXISTS(SELECT 1 FROM public.expense_receipts WHERE expense_id=_id) THEN
  result:=public.post_reviewed_expense(_id,_path,_sha256,_review,NULL,btrim(_category),_duplicate_ack);
  IF NOT EXISTS(SELECT 1 FROM public.expense_receipt_allocation_plans p JOIN public.expense_allocation_publications a ON a.plan_id=p.id
   WHERE p.expense_id=_id AND p.revision=1 AND p.assignments=_assignments AND p.created_by=auth.uid() AND p.note='Reviewed at initial receipt posting')
  THEN RAISE EXCEPTION 'Existing expense does not match the original split publication'; END IF;
  RETURN result;
 END IF;
 SELECT * INTO d FROM public.expense_receipt_drafts WHERE id=_id AND owner_id=auth.uid() FOR UPDATE;
 IF NOT FOUND OR d.archived OR d.revision<>_draft_revision OR d.source_sha256 IS DISTINCT FROM _sha256
 OR d.review IS DISTINCT FROM _review OR d.intake_assignments IS DISTINCT FROM _assignments OR d.project_id IS NOT NULL
 OR NOT d.attribution_chosen OR btrim(d.category) IS DISTINCT FROM btrim(_category)
 THEN RAISE EXCEPTION 'Split draft changed; save and review the current revision'; END IF;
 result:=public.post_reviewed_expense(_id,_path,_sha256,_review,NULL,btrim(_category),_duplicate_ack);
 INSERT INTO public.expense_receipt_allocation_plans(expense_id,revision,expected_project_id,assignments,note)
 VALUES(_id,1,NULL,_assignments,'Reviewed at initial receipt posting') RETURNING id INTO plan;
 INSERT INTO public.expense_allocation_publications(expense_id,plan_id) VALUES(_id,plan);
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION public.post_reviewed_split_expense(uuid,text,text,jsonb,text,boolean,jsonb,integer) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.post_reviewed_split_expense(uuid,text,text,jsonb,text,boolean,jsonb,integer) TO authenticated;

--> statement-breakpoint
-- Even the legacy single-project RPC must not silently discard a saved split.
-- Deferral allows the new split RPC to insert its publication in the same
-- transaction before the receipt's commit-time invariant is checked.
CREATE FUNCTION public.guard_initial_split_publication() RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
DECLARE d public.expense_receipt_drafts%ROWTYPE;
BEGIN
 SELECT * INTO d FROM public.expense_receipt_drafts WHERE id=NEW.expense_id AND owner_id=NEW.created_by;
 IF FOUND AND d.intake_assignments IS NOT NULL THEN
  IF d.review IS DISTINCT FROM NEW.reviewed OR NOT EXISTS(
   SELECT 1 FROM public.expense_receipt_allocation_plans p
   JOIN public.expense_allocation_publications a ON a.plan_id=p.id
   WHERE p.expense_id=NEW.expense_id AND p.revision=1 AND p.assignments=d.intake_assignments
   AND p.created_by=NEW.created_by AND p.note='Reviewed at initial receipt posting')
  THEN RAISE EXCEPTION 'Saved split draft requires its matching initial publication; save a new attribution before posting'; END IF;
 END IF;
 RETURN NULL;
END $$;
REVOKE ALL ON FUNCTION public.guard_initial_split_publication() FROM PUBLIC,anon;
CREATE CONSTRAINT TRIGGER guard_initial_split_publication AFTER INSERT ON public.expense_receipts
 DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.guard_initial_split_publication();

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('f944ff9ee6fda46625496c3cda7789a75edc66eb4ac5e506fcdb781b94838cd1', 1796342400051);

-- 0064_unified_expense_approval
CREATE OR REPLACE FUNCTION public.is_owner()
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles JOIN public.profiles p ON p.id=user_id AND p.is_active
    WHERE user_id = auth.uid() AND role = 'owner_admin'
  );
$$;

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles JOIN public.profiles p ON p.id=user_id AND p.is_active
    WHERE user_id = auth.uid() AND role IN ('owner_admin', 'admin')
  );
$$;

CREATE OR REPLACE FUNCTION public.can_write(_module text)
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles ur JOIN public.profiles p ON p.id=ur.user_id AND p.is_active
    WHERE ur.user_id = auth.uid() AND (
      ur.role IN ('owner_admin', 'admin')
      OR (_module = 'crm' AND ur.role IN ('sales_rep','business_development','project_manager','estimator'))
      OR (_module = 'projects' AND ur.role IN ('project_manager','sales_rep','field','estimator'))
      OR (_module = 'inventory' AND ur.role IN ('project_manager','field','estimator'))
      OR (_module = 'estimating' AND ur.role IN ('estimator','project_manager','sales_rep','business_development'))
      OR (_module = 'finance' AND ur.role IN ('accounting'))
      OR (_module = 'blog' AND ur.role IN ('business_development','accounting'))
      OR (_module = 'work')
    )
  );
$$;


--> statement-breakpoint
-- The live expense form supports weekly recurrence alongside the stored choices.
ALTER TABLE public.expenses DROP CONSTRAINT expenses_recurrence_interval_check;
ALTER TABLE public.expenses ADD CHECK (recurrence_interval IN ('weekly','monthly','quarterly','yearly'));
--> statement-breakpoint
CREATE FUNCTION public.guard_expense_approval() RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF TG_OP='INSERT' THEN
   IF NEW.approval_status='pending_approval' AND NEW.approved_by IS NULL AND NEW.approved_at IS NULL THEN RETURN NEW; END IF;
 ELSIF (NEW.approval_status,NEW.approved_by,NEW.approved_at) IS NOT DISTINCT FROM
       (OLD.approval_status,OLD.approved_by,OLD.approved_at) THEN
   IF OLD.approval_status='approved' AND (NEW.amount,NEW.vendor,NEW.expense_date) IS DISTINCT FROM (OLD.amount,OLD.vendor,OLD.expense_date)
   THEN RAISE EXCEPTION 'Return the expense to review before changing approved purchase details'; END IF;
   RETURN NEW;
 END IF;
 IF NOT public.is_owner() THEN RAISE EXCEPTION 'Active owner approval required'; END IF;
 IF NEW.approval_status='pending_approval' THEN NEW.approved_by:=NULL; NEW.approved_at:=NULL;
 ELSE NEW.approved_by:=auth.uid(); NEW.approved_at:=statement_timestamp(); END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER guard_expense_approval BEFORE INSERT OR UPDATE ON public.expenses
FOR EACH ROW EXECUTE FUNCTION public.guard_expense_approval();
--> statement-breakpoint
CREATE OR REPLACE VIEW public.expense_project_cost_rows WITH (security_invoker=true) AS
 SELECT CASE WHEN p.id IS NULL THEN e.id::text ELSE e.id::text||':'||coalesce(a.value->>'project_id','company') END AS id,
 e.id AS expense_id,
 CASE WHEN p.id IS NULL THEN e.project_id ELSE (a.value->>'project_id')::uuid END AS project_id,
 CASE WHEN p.id IS NULL THEN e.amount ELSE (a.value->>'total_cents')::numeric/100 END AS amount,
 e.vendor,e.category,e.expense_date,e.receipt_url,coalesce(p.revision,0) AS allocation_revision
 FROM public.expenses e
 LEFT JOIN LATERAL (SELECT id,revision,project_totals FROM public.expense_allocation_publications WHERE expense_id=e.id ORDER BY revision DESC LIMIT 1) p ON true
 LEFT JOIN LATERAL jsonb_array_elements(p.project_totals) a(value) ON true
 WHERE e.approval_status='approved';

--> statement-breakpoint
-- The live permission editor uses set_user_roles. Direct grants inherited from
-- Supabase defaults would bypass that RPC's owner and last-owner checks.
REVOKE ALL ON public.user_roles FROM anon,authenticated;
GRANT SELECT ON public.user_roles TO authenticated;
REVOKE TRUNCATE,TRIGGER,REFERENCES ON public.profiles,public.expenses FROM anon,authenticated;

--> statement-breakpoint
-- Retain historical unlinked corrections. Require an explicit predecessor for new entries.
CREATE FUNCTION public.check_timesheet_predecessor() RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path='' AS $$
BEGIN
  IF (NEW.entry_kind='correction') <> (NEW.corrects_entry_id IS NOT NULL) OR NEW.corrects_entry_id=NEW.id THEN
    RAISE EXCEPTION 'Select the entry being corrected';
  END IF;
  IF NEW.corrects_entry_id IS NOT NULL THEN
    PERFORM pg_advisory_xact_lock(hashtextextended(NEW.corrects_entry_id::text, 0));
    IF EXISTS (SELECT 1 FROM public.timesheet_entries WHERE corrects_entry_id=NEW.corrects_entry_id) THEN
      RAISE EXCEPTION 'This timesheet entry already has a correction';
    END IF;
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER check_timesheet_predecessor BEFORE INSERT ON public.timesheet_entries
FOR EACH ROW EXECUTE FUNCTION public.check_timesheet_predecessor();
REVOKE TRUNCATE,TRIGGER,REFERENCES ON public.timesheet_entries FROM anon,authenticated;

;
INSERT INTO drizzle.__drizzle_migrations (hash, created_at) VALUES ('b765e03c4b9a1d09aac43587217b8ae73d9460fbac45a329a2323ccf0fad7d12', 1796342400052);

DO $dpg_release_guard$
BEGIN
  IF (SELECT count(*) FROM drizzle.__drizzle_migrations) <> 65
    OR EXISTS (
      (SELECT hash::text, created_at::bigint FROM drizzle.__drizzle_migrations
       EXCEPT ALL SELECT * FROM (VALUES
    ('b2ef0326c0e718df15f5bac13ddd3a51bd87967f7790e42c9323c5f2453574c5'::text, 1789804139926::bigint),
    ('dbd65cfa38ef87d7ec62106346a88e94dfc5e5452e8b45712c1cd27129ba6dc9'::text, 1789804209348::bigint),
    ('7e854750da242dc912b8888147cbf6f1ea44dffbf9eca33f4bcf226bf8b993a6'::text, 1789804339502::bigint),
    ('4fa962fe07aecae6d3a65ed11741e66d6c0480f89c4cc7a78bc44070bf47c803'::text, 1789860000000::bigint),
    ('07a4ad3ee87e108f536249d373a25c51a559a12c42df5cfba8ea8720d7aada67'::text, 1789895117341::bigint),
    ('3a7d02762cb4a82a1d13ddaed5d4dbf23f058ec613052ccf43bde58d803c2c33'::text, 1789946958314::bigint),
    ('04220e3bf58738ce0651f42322d1574a1f8b3c4f7be364b1105f668c9ef5ec4b'::text, 1789990404447::bigint),
    ('51d8773901b18b407c77d2b68a3c91763df484f6a92f140cc1e0fcd02cb3c04e'::text, 1790011868438::bigint),
    ('ae2c0473684a0fce6b2daa5f01d720f9d328f359ec7eb4e030e92e40a20fd664'::text, 1790132493650::bigint),
    ('78d77df1e8007555ed04149e6356ff7ce07d733417b2a663b6f8f177f8c78961'::text, 1791742736929::bigint),
    ('e17054a4235f805d38f7709d0ede7486b73e3b14c9400caf00348f46ea4dbeff'::text, 1791747180085::bigint),
    ('1d00fe958af706f57364565b3bfe7ed61acfa54be887f00f50a2c9355230d10d'::text, 1791752960572::bigint),
    ('21c92af5d986e3e957646b371ac41121594f4e481f1d4ea0e27c3ff7e7f3ed7f'::text, 1791755922332::bigint),
    ('680a99e1509e24274d2bd232d497005dc15e204ef6e094f70ed11e016573c1ae'::text, 1791756522348::bigint),
    ('0e3542fa0565853d1bb714943b6ba094a331cd4573a485a42cacf2302db1b941'::text, 1791756538447::bigint),
    ('b5076c7d2bda654ddec8ccbf0b2376a654ae6e7f0b00d0657d6beb268dbad7dd'::text, 1793086617944::bigint),
    ('3cad3721992887ea7224b7b7cbbab72b5c33ab679ed3d2f9708e1142893472a3'::text, 1793087493644::bigint),
    ('2d972de0fee1b3a50f384b7f58f6c2e635b467081e312c6a4a61cf7f8ccf1448'::text, 1793090831957::bigint),
    ('a62b12397d7c943487776b4d9d793714303b9804043730a557138ceea909834b'::text, 1793094442348::bigint),
    ('214169988be340942bc9b424bf298b243bd3c56f64da9a3904ba5cd5440c6b15'::text, 1793099239680::bigint),
    ('1c5b46b31b42a2950b15c05f3081644279ef3f23fcdad0bfd23e3c20f816d2b0'::text, 1793100655673::bigint),
    ('6c64b40f542ec1d545acd45d42bb02ad5cc09bf618affa36706658ed0d5f917f'::text, 1793102134118::bigint),
    ('67842ed0dd472ff3ada90e7716686508714f06f0c6c19e08a4a40f7467b5ba84'::text, 1793102745300::bigint),
    ('c9d45e4153cabb56eb783ed005fc1749002ba7ffb7df61e4cb76d7c941c78c93'::text, 1793105735029::bigint),
    ('d25a1cdcb76eb8267fa79368d746ee5c7c6dca0884e0146a07e1097d57db7b46'::text, 1793117791412::bigint),
    ('2defdee6d797ffebf1280617c8d391e674d15f795d35fc54dba505c467e8f501'::text, 1793120529791::bigint),
    ('9f15dad255bd3bcc231828022bbc8088f9b1619fcd9561270ec55d06fa132d43'::text, 1793120551259::bigint),
    ('e55ac817947698800c3feac3191f46214a508690210b7d7ce0e14efffe054135'::text, 1796140458757::bigint),
    ('9f9a189c6d77819c2cfb9d486385c0f3d708a1d7d17e7c94bc610caa8f3a0bd6'::text, 1796140481745::bigint),
    ('a9b35deb1bf232646296c75ca1d86743456f4a87b6a1ae5ed1598ac7427fc05a'::text, 1796142471021::bigint),
    ('e793f2c8109e34470eb47d0b99d19abc780b76a3c62063c77887cdac7ce721d0'::text, 1796142607880::bigint),
    ('2201e26c15822264756c5424cae6e15bb08cbce2724501c9ca9436eb4e78e028'::text, 1796142698958::bigint),
    ('7cff4c02238ed8e4a360caca6074e425a9da43cc8a486692749e961cc90f226a'::text, 1796148356581::bigint),
    ('57846a6c840dc22221d48a7af23a27462d9b7535a34f9f1999647c19ebf57788'::text, 1796148736977::bigint),
    ('4d683744d9d81fbe772fd791ecf05a57932cee8326ec637e520403986bd739c1'::text, 1796148851294::bigint),
    ('1d00ff7b89b61c55fe7deb8524b6a933e5122dfc4f3d16f7f64feb30c5541c8d'::text, 1796342400023::bigint),
    ('5eebb310c1021167612bd383c17543f856c62900e3178eba73ab99485ccd9e00'::text, 1796342400024::bigint),
    ('67bdaf51cbda24cf1053eb7027aaa8f335c7e8010a4ab6e6e563e8612ccb6b01'::text, 1796342400025::bigint),
    ('2bee89db16b12a99a9c08a94da46649e964a10c71bdd6b94251d428a55258371'::text, 1796342400026::bigint),
    ('aa4d6d14e5358286cef5e204bdb88a4f70051ad876fb911380e3a6ce6951f08e'::text, 1796342400027::bigint),
    ('38e0930ee270e2133cc403681c4f2766038774a856d3d8cfbd4fa6f38c44fa76'::text, 1796342400028::bigint),
    ('a9272e47a52a9c9893e6471f59d005812057c373bae04c0e7283e029267e2eab'::text, 1796342400029::bigint),
    ('e86701d3d39c34f8ddb41eeac14c8f663a9fabbda14e4801eb6caaf2b30482b3'::text, 1796342400030::bigint),
    ('2559e2a7157a5c217a3bcc1c1c9e728e4f321cd8667ee596703f85a2ee2b7133'::text, 1796342400031::bigint),
    ('25e1053b070e2d387e88f299dbe6ef1ac755fc0451ab6427a400ca1b918f7e69'::text, 1796342400032::bigint),
    ('b733eb859abe47f43d925e3750ccc424b9c34fd0ee0830f0460f80a28653e96e'::text, 1796342400033::bigint),
    ('5591c28c2b892ac3e58abac2b86230cc0d0d61002424dbd15de4445ab171c134'::text, 1796342400034::bigint),
    ('20a2607f676644fc1a4a9109d6c34cad2845dd11383ec3b89d1e31ef682664c5'::text, 1796342400035::bigint),
    ('b5c80e45a47544e4112033eff572dcde8c059e9e2cb1482bc5288122be7130ec'::text, 1796342400036::bigint),
    ('0d576a5cd93b8cdb104adeab97d1b5ea29a7fd3045e7b448bce208464bd08fd6'::text, 1796342400037::bigint),
    ('d896d16294e1a58d93ad4ef02b313bc65a6fd6a79b609b84ecd92aaea97c2b99'::text, 1796342400038::bigint),
    ('d11a02feee4edf1c685121544d4b2f038d3ffed0121704a48c4e3daef2c79d0e'::text, 1796342400039::bigint),
    ('983be18c90449d041577a717f56e9d06197830ce7c6ac1d77bf99096c9f197e6'::text, 1796342400040::bigint),
    ('fee4c6b050b0033f7fbc28dc3cc0574b5e6243856c48cd6835712fb7da01d832'::text, 1796342400041::bigint),
    ('a69e7e5b92d0557c4f7bdeb3323efaeb73597134fdb73f941e691ba3eed6aaef'::text, 1796342400042::bigint),
    ('5937442e61aa082293c170c51f034ff3fdbef659d6fed946c124e930fd6b3eac'::text, 1796342400043::bigint),
    ('b2b722bc45a0b44b1e62938f31cb57a0d994ad5d20269cd8f8fac2367dc2e703'::text, 1796342400044::bigint),
    ('1a227bb99e64c04785da5d0c183895dcc700ad6237e9767aca8924e264474db1'::text, 1796342400045::bigint),
    ('b37e9ef3588b3f4c011e4f6efca4590f2b1973329b2133957633dd0f0a22e483'::text, 1796342400046::bigint),
    ('6864e8d5de8a431ac9d1de2bf79b873430d84530a27a3521b868a56bcdcdb1b6'::text, 1796342400047::bigint),
    ('d7ccbbc24e416b5c2b88cd5021ec9b4c1ab9d34ebfaa71f3035048739564a980'::text, 1796342400048::bigint),
    ('1a9a93de356b2e85a368ef0467ba3dbc06a1ae2cdcd67a65a3fefa1e19cf901b'::text, 1796342400049::bigint),
    ('4932eb1dc365528882c657426cafab69b4882aef21154ebc0966105135eb960d'::text, 1796342400050::bigint),
    ('f944ff9ee6fda46625496c3cda7789a75edc66eb4ac5e506fcdb781b94838cd1'::text, 1796342400051::bigint),
    ('b765e03c4b9a1d09aac43587217b8ae73d9460fbac45a329a2323ccf0fad7d12'::text, 1796342400052::bigint)
       ) AS expected(hash,created_at))
    ) THEN RAISE EXCEPTION 'DPG postflight: migration history mismatch; stop'; END IF;
END;
$dpg_release_guard$;

DO $dpg_release_objects$
BEGIN
  IF to_regnamespace('dpg_agent_private') IS NULL OR to_regclass('public.workforce_employees') IS NULL OR to_regclass('public.expense_receipt_drafts') IS NULL THEN
    RAISE EXCEPTION 'DPG postflight: expected release objects missing';
  END IF;
  IF EXISTS (SELECT 1 FROM public.receipt_allocation_release WHERE enabled IS DISTINCT FROM false)
     OR EXISTS (SELECT 1 FROM public.receipt_batch_recognition_release WHERE enabled IS DISTINCT FROM false)
     OR EXISTS (SELECT 1 FROM public.receipt_pdf_release WHERE enabled IS DISTINCT FROM false) THEN
    RAISE EXCEPTION 'DPG postflight: unexpected enabled receipt release gate';
  END IF;
END;
$dpg_release_objects$;
DO $dpg_work_bridge_privileges$
DECLARE f oid := 'dpg_agent_private.read_durable_my_work(uuid,text,uuid)'::regprocedure;
BEGIN
 IF NOT EXISTS (SELECT 1 FROM pg_proc p JOIN pg_roles r ON r.oid=p.proowner WHERE p.oid=f AND r.rolname='dpg_agent_work_reader' AND p.prosecdef AND NOT (r.rolsuper OR r.rolbypassrls OR r.rolcanlogin))
 OR has_function_privilege('anon',f,'EXECUTE') OR has_function_privilege('authenticated',f,'EXECUTE')
 OR NOT has_function_privilege('dpg_agent_metadata',f,'EXECUTE')
 OR has_any_column_privilege('dpg_agent_metadata','public.tasks','SELECT') THEN
  RAISE EXCEPTION 'DPG work bridge privilege check failed';
 END IF;
END;
$dpg_work_bridge_privileges$;

SELECT count(*) AS verified_migration_rows_inside_transaction, max(created_at) AS last_migration_timestamp FROM drizzle.__drizzle_migrations;
-- Leave ROLLBACK in place for this candidate.
ROLLBACK;
