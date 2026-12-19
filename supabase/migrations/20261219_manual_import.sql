begin;
create index if not exists next_shipments_import_idx on public.next_shipments(import_id);
alter function public.next_finalize(uuid) set statement_timeout = '120s';
alter function public.next_stage(uuid,jsonb) set statement_timeout = '30s';
notify pgrst, 'reload schema';
commit;
select i.filename, i.created_at, i.expected_shipments,
 (select count(*) from private.next_staging s where s.import_id=i.id) staged,
 exists(select from storage.objects o where o.bucket_id='shiprocket-sources' and o.name=i.object_path) archived
from public.next_imports i where i.status='staging' order by i.created_at;
