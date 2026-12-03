SET local check_function_bodies = off;

ALTER TABLE "public"."profiles"
  ADD COLUMN "guardian_consent" text NOT NULL DEFAULT 'not_required'::text;

CREATE OR REPLACE FUNCTION public.set_initial_guardian_consent()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  AS $function$
declare
  user_age integer;
begin
  user_age := extract(year from age(public.app_today(), new.birth_date))::integer;
  if user_age<13 then
    new.guardian_consent := 'pending';
  else 
    new.guardian_consent := 'not_required';
  end if;
  return new;
end;
$function$;

REVOKE ALL ON FUNCTION "public"."set_initial_guardian_consent"() FROM "anon", "authenticated", "service_role";

CREATE TRIGGER set_guardian_consent_trigger
  BEFORE INSERT ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.set_initial_guardian_consent();

GRANT EXECUTE ON FUNCTION "public"."set_initial_guardian_consent"() TO PUBLIC;

REVOKE ALL ON FUNCTION "public"."set_initial_guardian_consent"() FROM "postgres";

GRANT EXECUTE ON FUNCTION "public"."set_initial_guardian_consent"() TO "postgres";
