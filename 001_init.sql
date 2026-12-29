create type user_role as enum ('student','teacher');
create type event_status as enum ('draft','scheduled','running','paused','ended');
create table professions(id text primary key, name text not null);
insert into professions values ('explorer','Explorer'),('historian','Historian'),('investigator','Investigator'),('diplomat','Diplomat'),('strategist','Strategist');
create table profiles(id uuid primary key references auth.users on delete cascade, role user_role not null default 'student', display_name text check (char_length(display_name) between 2 and 40), grade int check (grade in (10,11,12)), created_at timestamptz not null default now());
create table characters(user_id uuid primary key references profiles, profession_id text references professions, avatar jsonb not null default '{}');
create table classes(id uuid primary key default gen_random_uuid(), teacher_id uuid not null references profiles, name text not null, grade int not null);
create table class_enrollments(class_id uuid references classes on delete cascade, student_id uuid references profiles, primary key(class_id,student_id));
create table chapters(id uuid primary key default gen_random_uuid(), title text not null, grade int not null, capaian text, storyline text, refs text[] not null default '{}');
create table learning_objectives(id uuid primary key default gen_random_uuid(), chapter_id uuid not null references chapters on delete cascade, body text not null);
create table learning_content(id uuid primary key default gen_random_uuid(), chapter_id uuid not null references chapters on delete cascade, kind text not null, body jsonb not null, position int not null);
create table assessment_rubrics(id uuid primary key default gen_random_uuid(), teacher_id uuid references profiles, weights jsonb not null default '{"understanding":35,"individual":25,"team":20,"analysis":20}');
create table events(id uuid primary key default gen_random_uuid(), class_id uuid not null references classes, chapter_id uuid not null references chapters, rubric_id uuid references assessment_rubrics, title text not null, mode text not null, room_code text unique not null, team_size int not null default 5, duration_seconds int not null, status event_status not null default 'draft', scheduled_at timestamptz, ends_at timestamptz, remaining_seconds int, is_template boolean not null default false);
create table teams(id uuid primary key default gen_random_uuid(), event_id uuid not null references events on delete cascade, name text not null, unique(event_id,name), unique(event_id,id));
create table event_participants(event_id uuid references events on delete cascade, user_id uuid references profiles, joined_at timestamptz not null default now(), primary key(event_id,user_id));
create table team_members(event_id uuid not null, team_id uuid not null, user_id uuid not null, profession_id text references professions, primary key(event_id,user_id), foreign key(event_id,team_id) references teams(event_id,id) on delete cascade, foreign key(event_id,user_id) references event_participants on delete cascade);
create table missions(id uuid primary key default gen_random_uuid(), chapter_id uuid not null references chapters, title text not null, scope text not null check(scope in ('individual','team')), profession_id text references professions, prompt jsonb not null, position int not null, min_contributors int not null default 1);
create table mission_keys(mission_id uuid primary key references missions on delete cascade, answer jsonb not null);
create table event_missions(event_id uuid references events on delete cascade, mission_id uuid references missions, unlocked boolean not null default false, primary key(event_id,mission_id));
create table mission_submissions(id uuid primary key default gen_random_uuid(), event_id uuid not null, mission_id uuid not null references missions, user_id uuid not null, answer jsonb not null, score numeric, submitted_at timestamptz not null default now(), unique(event_id,mission_id,user_id), foreign key(event_id,user_id) references event_participants);
create table historical_artifacts(id uuid primary key default gen_random_uuid(), chapter_id uuid references chapters, name text not null, period text, origin text, context text, description text, reference text not null);
create table user_artifacts(user_id uuid references profiles, artifact_id uuid references historical_artifacts, primary key(user_id,artifact_id));
create table journal_entries(id uuid primary key default gen_random_uuid(), user_id uuid not null references profiles, chapter_id uuid references chapters, body text not null);
create table xp_transactions(id bigint generated always as identity primary key, user_id uuid not null references profiles, amount int not null, reason text not null, created_at timestamptz not null default now());
create table team_scores(id bigint generated always as identity primary key, team_id uuid not null references teams on delete cascade, mission_id uuid references missions, points int not null);
create table academic_assessments(event_id uuid references events, user_id uuid references profiles, understanding numeric, individual numeric, team numeric, analysis numeric, final numeric, primary key(event_id,user_id));
create table assessment_revisions(id bigint generated always as identity primary key, event_id uuid not null, user_id uuid not null, old_final numeric, new_final numeric not null, reason text not null, changed_by uuid not null references profiles, changed_at timestamptz not null default now());
create table achievements(id text primary key, name text not null);
create table user_achievements(user_id uuid references profiles, achievement_id text references achievements, primary key(user_id,achievement_id));
create table event_announcements(id uuid primary key default gen_random_uuid(), event_id uuid not null references events on delete cascade, body text not null, created_at timestamptz not null default now());

-- RLS aktif di semua tabel: tanpa policy = ditolak. Policy tiap fitur ditambah di phase-nya.
do $$ declare t text; begin for t in select tablename from pg_tables where schemaname='public' loop execute format('alter table public.%I enable row level security',t); end loop; end $$;

create policy own_read on profiles for select to authenticated using (id = (select auth.uid()));
create policy own_update on profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));
-- siswa tidak bisa mengubah role sendiri
revoke insert, update, delete on profiles from anon, authenticated;
grant update (display_name, grade) on profiles to authenticated;

create function handle_new_user() returns trigger language plpgsql security definer set search_path = '' as $$
begin insert into public.profiles(id) values (new.id); return new; end $$;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();
