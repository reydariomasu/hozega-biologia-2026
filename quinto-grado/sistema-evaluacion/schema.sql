-- HOZEGA 2026 | Esquema inicial de datos para evaluación automatizada
-- Aplicar en el proyecto Supabase destinado a producción DESPUÉS de revisar el README.
-- No contiene claves ni credenciales.

create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.student_roster (
  id uuid primary key default gen_random_uuid(),
  student_code text not null unique,
  surnames_names text not null,
  grade text not null default '5.º',
  section text not null,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.exam_events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  school_year integer not null default 2026,
  exam_date date not null default date '2026-12-18',
  scheduled_start timestamptz,
  duration_minutes integer not null default 60 check (duration_minutes = 60),
  question_count integer not null default 40 check (question_count = 40),
  max_score numeric(5,2) not null default 20 check (max_score = 20),
  status text not null default 'draft'
    check (status in ('draft','scheduled','open','closed','cancelled')),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.question_bank (
  id bigint generated always as identity primary key,
  source_question_key text unique,
  topic_number integer not null check (topic_number between 1 and 21),
  topic text not null,
  question_text text not null,
  options jsonb not null,
  correct_option_index integer not null check (correct_option_index between 0 and 3),
  explanation text,
  active boolean not null default true,
  check (jsonb_typeof(options) = 'array' and jsonb_array_length(options) = 4)
);

create table if not exists public.exam_attempts (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exam_events(id) on delete restrict,
  student_id uuid not null references public.student_roster(id) on delete restrict,
  started_at timestamptz not null default now(),
  deadline_at timestamptz not null,
  submitted_at timestamptz,
  status text not null default 'in_progress'
    check (status in ('in_progress','submitted','timed_out','interrupted')),
  correct_count integer,
  incorrect_count integer,
  score numeric(5,2),
  created_at timestamptz not null default now(),
  unique (exam_id, student_id),
  check (score is null or (score >= 0 and score <= 20))
);

create table if not exists public.attempt_items (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.exam_attempts(id) on delete cascade,
  position integer not null check (position between 1 and 40),
  question_id bigint not null references public.question_bank(id),
  question_snapshot jsonb not null,
  option_order integer[] not null check (array_length(option_order,1) = 4),
  unique (attempt_id, position),
  unique (attempt_id, question_id)
);

create table if not exists public.attempt_answers (
  id uuid primary key default gen_random_uuid(),
  attempt_item_id uuid not null unique references public.attempt_items(id) on delete cascade,
  selected_option_index integer check (selected_option_index between 0 and 3),
  is_correct boolean,
  saved_at timestamptz not null default now()
);

create index if not exists idx_roster_grade_section
  on public.student_roster(grade, section) where active;
create index if not exists idx_attempts_exam_status
  on public.exam_attempts(exam_id, status);
create index if not exists idx_attempt_items_attempt
  on public.attempt_items(attempt_id);

-- Defensa en profundidad: sin políticas públicas, anon/authenticated no acceden
-- directamente a claves ni a registros. Las operaciones de estudiante se harán
-- mediante Edge Functions/RPC validadas en servidor.
alter table public.admin_users enable row level security;
alter table public.student_roster enable row level security;
alter table public.exam_events enable row level security;
alter table public.question_bank enable row level security;
alter table public.exam_attempts enable row level security;
alter table public.attempt_items enable row level security;
alter table public.attempt_answers enable row level security;

-- Solo administradores autenticados pueden consultar y administrar el conjunto.
create policy "admins manage admin_users"
on public.admin_users for all to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

create policy "admins manage roster"
on public.student_roster for all to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

create policy "admins manage exam events"
on public.exam_events for all to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

create policy "admins manage question bank"
on public.question_bank for all to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

create policy "admins manage attempts"
on public.exam_attempts for all to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

create policy "admins manage attempt items"
on public.attempt_items for all to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

create policy "admins manage answers"
on public.attempt_answers for all to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

-- IMPORTANTE:
-- 1) No añadir políticas anon que expongan question_bank/correct_option_index.
-- 2) Las funciones/Edge Functions de estudiante deben validar fecha, hora,
--    lista activa, intento único y deadline usando reloj del servidor.
-- 3) Calcular la nota en servidor: correct_count * 0.5.
-- 4) Crear un usuario admin en Supabase Auth y después insertar su UUID
--    en admin_users desde el SQL Editor (acción manual del propietario).
