create extension if not exists "pgcrypto";

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role text not null default 'student'
    check (role in ('admin', 'teacher', 'student')),
  student_number text unique,
  created_at timestamptz default now()
);

create table public.students (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  student_number text unique not null,
  class_name text not null,
  created_at timestamptz default now()
);

create table public.subjects (
  id uuid primary key default gen_random_uuid(),
  name text not null unique
);

create table public.grades (
  id uuid primary key default gen_random_uuid(),
  student_id uuid references public.students(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete cascade,
  grade numeric(5,2) not null check (grade >= 0),
  created_at timestamptz default now()
);

alter table public.profiles enable row level security;
alter table public.students enable row level security;
alter table public.subjects enable row level security;
alter table public.grades enable row level security;

create policy "Profiles read own"
on public.profiles for select
using (auth.uid() = id);

create policy "Students read authenticated"
on public.students for select
to authenticated
using (true);

create policy "Subjects read authenticated"
on public.subjects for select
to authenticated
using (true);

create policy "Grades read authenticated"
on public.grades for select
to authenticated
using (true);
