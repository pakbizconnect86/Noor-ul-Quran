create table profiles(id uuid primary key references auth.users on delete cascade, role text not null default 'student');
create table progress(user_id uuid references auth.users on delete cascade default auth.uid(), item text, primary key(user_id,item));
create table lessons(id bigint generated always as identity primary key, track text not null default 'lesson' check(track in('lesson','tajweed')),
 sort int default 0, title_en text not null, title_ur text, title_ar text, body_en text, body_ur text, body_ar text, ayah text, audio_url text);
alter table profiles enable row level security; alter table progress enable row level security; alter table lessons enable row level security;
create policy own_profile on profiles for select using(id=auth.uid());
create policy own_progress on progress for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy read_lessons on lessons for select using(true);
create policy admin_lessons on lessons for all using(exists(select 1 from profiles where id=auth.uid() and role='admin'))
 with check(exists(select 1 from profiles where id=auth.uid() and role='admin'));
create function new_user() returns trigger language plpgsql security definer set search_path=public as
$$begin insert into profiles(id) values(new.id); return new; end$$;
create trigger on_signup after insert on auth.users for each row execute function new_user();
-- After you sign up, make yourself admin:
-- update profiles set role='admin' where id=(select id from auth.users where email='you@example.com');
