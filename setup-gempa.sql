-- ZonaGo: tabel gempa BMKG. Jalankan di Supabase > SQL Editor.
create extension if not exists pg_cron;
create extension if not exists pg_net;

create table if not exists earthquakes (
  event_time timestamptz primary key,
  magnitude numeric not null,
  depth text, region text, potential text, felt text,
  coordinates text, tanggal text, jam text
);

-- Publik hanya boleh MEMBACA. Menulis hanya lewat Edge Function (service role).
alter table earthquakes enable row level security;
create policy "baca gempa" on earthquakes for select to anon, authenticated using (true);

-- Ambil gempa BMKG tiap 2 menit. Ganti PROJECT_REF dan SERVICE_ROLE_KEY dengan milik proyek Anda.
-- Jalankan bagian ini SETELAH fungsi "sync" di-deploy.
select cron.schedule('sync-gempa', '*/2 * * * *', $$
  select net.http_post(
    url := 'https://PROJECT_REF.supabase.co/functions/v1/sync?job=quake',
    headers := jsonb_build_object('Authorization','Bearer SERVICE_ROLE_KEY'));
$$);
