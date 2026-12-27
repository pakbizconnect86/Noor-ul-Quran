-- Run once after schema.sql: stores teacher recordings.
insert into storage.buckets(id,name,public) values('qaida','qaida',true);
create policy qaida_admin on storage.objects for all to authenticated
 using(bucket_id='qaida' and exists(select 1 from public.profiles where id=auth.uid() and role='admin'))
 with check(bucket_id='qaida' and exists(select 1 from public.profiles where id=auth.uid() and role='admin'));
