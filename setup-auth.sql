-- ZonaGo: akses aman untuk Panel Developer.
-- Jalankan di Supabase SQL Editor setelah akun admin dibuat lewat aplikasi.
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'admin' check (role in ('admin','owner')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;

-- Klien hanya boleh membaca status akses miliknya sendiri.
revoke all on table public.admin_users from anon, authenticated;
grant select on table public.admin_users to authenticated;

drop policy if exists "admin can read own access" on public.admin_users;
create policy "admin can read own access"
  on public.admin_users
  for select
  to authenticated
  using (auth.uid() = user_id);

-- PENTING: pemberian/perubahan hak admin dilakukan HANYA dari SQL Editor
-- atau backend tepercaya. Jangan memberi INSERT/UPDATE/DELETE kepada client.
-- Setelah mendaftar di ZonaGo dan mengonfirmasi email, jalankan:
--
-- insert into public.admin_users (user_id, role, active)
-- select id, 'owner', true
-- from auth.users
-- where lower(email) = lower('EMAIL_ADMIN_ANDA')
-- on conflict (user_id) do update
-- set role = excluded.role, active = true;
