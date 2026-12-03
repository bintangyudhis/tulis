-- KOLOM PDF UNTUK PUBLIKASI PORTOFOLIO (3 Des 2026).
-- Menambah kolom pdf_url (text, nullable) ke public.portfolio_publications
-- di database bersama ini. Website portofolio menampilkan tautan PDF di
-- samping publikasi bila kolom ini terisi; nilainya URL publik berkas
-- yang diunggah admin CMS ke bucket portfolio-media. Publikasi lama
-- tidak punya PDF, jadi kolomnya memang harus boleh kosong.
-- Idempotent: aman dijalankan ulang.
ALTER TABLE public.portfolio_publications ADD COLUMN IF NOT EXISTS pdf_url text;
