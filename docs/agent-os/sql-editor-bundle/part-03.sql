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
