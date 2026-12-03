-- OVERRIDE TAMPILAN REPO GITHUB UNTUK PORTOFOLIO (4 Des 2026).
-- Tabel baru public.portfolio_repo_overrides di database bersama ini:
-- satu baris per repo GitHub yang tampilan publiknya diubah dari admin
-- CMS portofolio (nama tampilan, deskripsi, foto sampul, status
-- unggulan, urutan). Daftar repo sendiri tetap otomatis dari API
-- GitHub; tabel ini hanya menimpa cara repo ditampilkan. Baris yang
-- tidak ada berarti repo tampil apa adanya dari GitHub + kurasi kode.
-- RLS menyala dengan policy baca untuk anon, meniru 6 tabel konten
-- portfolio yang memang publik; penulisan hanya lewat service role
-- dari API admin. Grant SELECT untuk anon dinyatakan eksplisit karena
-- default privileges di database ini sudah dicabut sejak 0004.
-- Seed: keenam repo pin GitHub Yudhis dengan nama dan deskripsi yang
-- selama ini hidup di OVERRIDES repo-curation.ts, featured urut pin,
-- supaya tampilan publik tidak berubah saat fitur ini mulai dipakai.
-- Idempotent: aman dijalankan ulang.
CREATE TABLE IF NOT EXISTS public.portfolio_repo_overrides (
  repo text PRIMARY KEY,
  display_name text,
  description text,
  image_url text,
  featured boolean NOT NULL DEFAULT false,
  sort int
);

ALTER TABLE public.portfolio_repo_overrides ENABLE ROW LEVEL SECURITY;

GRANT SELECT ON public.portfolio_repo_overrides TO anon;
GRANT ALL ON public.portfolio_repo_overrides TO service_role;

DROP POLICY IF EXISTS anon_read ON public.portfolio_repo_overrides;
CREATE POLICY anon_read ON public.portfolio_repo_overrides
  FOR SELECT TO anon USING (true);

INSERT INTO public.portfolio_repo_overrides (repo, display_name, description, featured, sort) VALUES
  ('menu-digital-saas', 'Menu Digital SaaS: Menu Digital untuk Banyak Toko', 'SaaS menu digital untuk banyak toko, dibangun dengan Laravel 12. Setiap toko mengelola daftar menunya sendiri di dalam satu platform yang sama.', true, 1),
  ('flutter-frontend-laundry', 'Frontend Laundry: Aplikasi Laundry Berbasis Flutter', 'Sisi depan aplikasi laundry yang dibangun dengan Flutter, terhubung ke backend Laravel pendampingnya lewat API.', true, 2),
  ('laravel-backend-laundry', 'Backend Laundry: API Laundry Berbasis Laravel', 'Sisi server aplikasi laundry berbasis Laravel: menyediakan API dan mengelola data untuk aplikasi Flutter pendampingnya.', true, 3),
  ('animequ', 'Animequ: Katalog Anime dan Jadwal Tayang', 'Website informasi anime yang datanya diambil langsung dari AniList: anime yang sedang tayang, peringkat, pencarian per genre, dan halaman detail berisi trailer serta tautan menonton resmi. Untuk judul yang tersedia di Muse Indonesia, videonya bisa diputar langsung di halaman detail.', true, 4),
  ('portfolio', 'Portofolio: Website Portofolio dengan CMS Admin', 'Website portofolio ini sendiri, dibangun dengan Next.js, Tailwind CSS, dan Supabase. Isinya dikelola lewat CMS admin: profil, pengalaman, proyek, keahlian, sertifikasi, dan publikasi.', true, 5),
  ('tulisqu', 'Tulisqu: Catatan Kuliah, Berkas, dan Tugas Harian', 'Aplikasi produktivitas untuk mahasiswa: catatan yang dikelompokkan per mata kuliah, lampiran berkas seperti PDF dan presentasi, tautan referensi yang disimpan beserta judul halamannya, dan daftar tugas harian. Berjalan sebagai aplikasi web yang datanya tersimpan di server.', true, 6)
ON CONFLICT (repo) DO NOTHING;
