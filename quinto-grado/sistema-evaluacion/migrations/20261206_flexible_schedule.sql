-- HOZEGA 2026
-- Migración para bases que ya ejecutaron una versión anterior de schema.sql.
-- Ejecutar en Supabase SQL Editor una sola vez cuando se cree el proyecto.

alter table public.exam_events
  add column if not exists scheduled_end timestamptz;

alter table public.exam_events
  drop constraint if exists exam_events_duration_minutes_check;

alter table public.exam_events
  add constraint exam_events_duration_minutes_check
  check (duration_minutes between 1 and 1440);

alter table public.exam_events
  drop constraint if exists exam_events_schedule_window_check;

alter table public.exam_events
  add constraint exam_events_schedule_window_check
  check (
    scheduled_end is null
    or scheduled_start is null
    or scheduled_end > scheduled_start
  );

comment on column public.exam_events.scheduled_start is
  'Fecha y hora de apertura del examen; usar zona America/Lima al configurar.';
comment on column public.exam_events.scheduled_end is
  'Hora global de cierre: no se aceptan nuevos intentos y los intentos activos vencen.';
comment on column public.exam_events.duration_minutes is
  'Duración individual flexible, definida por el docente entre 1 y 1440 minutos.';
