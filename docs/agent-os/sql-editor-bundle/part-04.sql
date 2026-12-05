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
