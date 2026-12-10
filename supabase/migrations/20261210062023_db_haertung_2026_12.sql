-- DB-Härtung Dezember 2026 (Supabase-Advisor-Befunde vom 10.12.2026)

-- 1) Trigger-Funktion nicht über die Data API (/rest/v1/rpc) aufrufbar machen.
--    Trigger laufen unabhängig vom EXECUTE-Recht des aufrufenden Benutzers weiter.
revoke execute on function public.log_erste_ansicht() from public, anon, authenticated;

-- 2) RLS: auth.uid() nur einmal je Abfrage auswerten statt je Zeile (auth_rls_initplan).
alter policy "profil eigenes lesen" on public.profiles
  using ((id = (select auth.uid())) or public.ist_verwaltung());
alter policy "profil eigenes aendern" on public.profiles
  using (id = (select auth.uid()))
  with check ((id = (select auth.uid())) and (rolle = public.meine_rolle()) and aktiv);
alter policy "mg lesen" on public.mitglied_gremien
  using ((user_id = (select auth.uid())) or public.ist_verwaltung());
alter policy "log eigenes schreiben" on public.zugriffs_log
  with check (user_id = (select auth.uid()));
alter policy "log lesen" on public.zugriffs_log
  using (public.ist_verwaltung() or (user_id = (select auth.uid())));
alter policy "einladungen lesen" on public.sitzungs_einladungen
  using (public.darf_hochladen() or (user_id = (select auth.uid())));

-- 3) Indizes für Fremdschlüssel (unindexed_foreign_keys)
create index if not exists mitglied_gremien_gremium_id_idx on public.mitglied_gremien (gremium_id);
create index if not exists protokolle_hochgeladen_von_idx on public.protokolle (hochgeladen_von);
create index if not exists sitzungen_eingeladen_von_idx on public.sitzungen (eingeladen_von);
create index if not exists sitzungen_erstellt_von_idx on public.sitzungen (erstellt_von);
create index if not exists sitzungs_einladungen_user_id_idx on public.sitzungs_einladungen (user_id);
create index if not exists zugriffs_log_protokoll_id_idx on public.zugriffs_log (protokoll_id);
create index if not exists zugriffs_log_user_id_idx on public.zugriffs_log (user_id);
