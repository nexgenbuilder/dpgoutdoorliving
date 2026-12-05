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
