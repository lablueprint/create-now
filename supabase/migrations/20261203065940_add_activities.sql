CREATE TABLE "public"."activities" (
  "user_id"    uuid                     NOT NULL,
  "day"        date                     NOT NULL,
  "kind"       public.activity_kind     NOT NULL,
  "created_at" timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT "activities_pkey" PRIMARY KEY (user_id, day),
  CONSTRAINT "activities_day_check" CHECK (((day > '1900-01-01'::date) AND (day <= public.app_today())))
);

ALTER TABLE "public"."activities"
  ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."activities"
  ADD CONSTRAINT "activities_user_id_fkey" FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

CREATE POLICY "Admins can see all activity" ON "public"."activities"
  FOR SELECT
  TO "authenticated"
  USING (( SELECT public.is_admin() AS is_admin));

CREATE POLICY "Table can only be written by service code" ON "public"."activities"
  FOR ALL
  TO "authenticated"
  USING (false)
  WITH CHECK (false);

CREATE POLICY "Users can read their own activties" ON "public"."activities"
  FOR SELECT
  TO "authenticated"
  USING ((user_id = ( SELECT auth.uid() AS uid)));

REVOKE ALL ON TABLE "public"."activities" FROM "anon";

GRANT MAINTAIN, REFERENCES, TRIGGER, TRUNCATE ON TABLE "public"."activities" TO "anon";

REVOKE ALL ON TABLE "public"."activities" FROM "authenticated";

GRANT DELETE, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."activities" TO "authenticated";

REVOKE ALL ON TABLE "public"."activities" FROM "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."activities" TO "postgres";

GRANT DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE "public"."activities" TO "service_role";
