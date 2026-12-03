-- PENGUNCIAN DATABASE BERSAMA, PUTARAN 2 (project Supabase dompetku).
-- Pengulangan idempotent dari 0004_rls_lockdown (23 Nov 2026), dibuat
-- 3 Des 2026 menanggapi notifikasi bahwa ada tabel yang bisa diakses.
-- Probe anon via PostgREST sebelum migrasi ini: dari 40 tabel, anon
-- hanya bisa membaca 6 tabel konten portfolio (memang publik) dan
-- ditolak di semua tabel lain. Migrasi ini menyapu ulang SEMUA tabel
-- skema public tanpa kecuali, supaya tabel apa pun yang terlewat
-- (termasuk yang tidak terlihat lewat PostgREST) ikut terkunci.
-- Perilaku yang memang publik tidak diubah: 6 tabel konten portfolio
-- tetap bisa dibaca anon, portfolio_messages tetap hanya bisa
-- ditulisi anon (form kontak), tidak dibaca.
DO $$
DECLARE r RECORD;
BEGIN
  FOR r IN SELECT tablename FROM pg_tables WHERE schemaname = 'public'
  LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', r.tablename);
  END LOOP;
END $$;

DO $$
DECLARE r RECORD;
BEGIN
  FOR r IN SELECT tablename FROM pg_tables
           WHERE schemaname = 'public'
             AND tablename IN ('portfolio_certifications','portfolio_experiences','portfolio_profile','portfolio_projects','portfolio_publications','portfolio_skills')
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS anon_read ON public.%I;', r.tablename);
    EXECUTE format('CREATE POLICY anon_read ON public.%I FOR SELECT TO anon USING (true);', r.tablename);
  END LOOP;
END $$;

DROP POLICY IF EXISTS anon_insert ON public.portfolio_messages;
CREATE POLICY anon_insert ON public.portfolio_messages FOR INSERT TO anon WITH CHECK (true);

ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES FROM anon, authenticated;
