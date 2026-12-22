\set ON_ERROR_STOP on
insert into public."Resources"(id,file_url,file_name,file_size,title,course_code,course_title,department,level,semester)
values
 ('11111111-1111-4111-8111-111111111111','resources/200/1/123e4567-e89b-42d3-a456-426614174000-MTS201.pdf','MTS201.pdf',1024,'MTS 201 Notes','MTS 201','Mathematical Methods','EEE',200,1),
 ('22222222-2222-4222-8222-222222222222','resources/200/1/223e4567-e89b-42d3-a456-426614174000-Scanned.pdf','Scanned.pdf',2048,'Scanned Notes','MTS 201','Mathematical Methods','EEE',200,1),
 ('33333333-3333-4333-8333-333333333333','resources/200/1/323e4567-e89b-42d3-a456-426614174000-Transient.pdf','Transient.pdf',1024,'Transient Notes','MTS 201','Mathematical Methods','EEE',200,1);

insert into public.learning_resource_processing_jobs(id,resource_id,source_version_key,status,attempts,lease_token,lease_expires_at,locked_at)
values
 ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','11111111-1111-4111-8111-111111111111','source-v1','processing',1,'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',now()+interval '15 minutes',now()),
 ('cccccccc-cccc-4ccc-8ccc-cccccccccccc','22222222-2222-4222-8222-222222222222','source-v1','processing',1,'dddddddd-dddd-4ddd-8ddd-dddddddddddd',now()+interval '15 minutes',now()),
 ('eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee','33333333-3333-4333-8333-333333333333','source-v1','processing',1,'ffffffff-ffff-4fff-8fff-ffffffffffff',now()+interval '15 minutes',now());
insert into public.learning_resource_processing_attempts(job_id,attempt_number)
select id,1 from public.learning_resource_processing_jobs;

set role service_role;
select public.complete_learning_resource_extraction(
 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
 jsonb_build_object(
  'source_version_key','source-v1','source_file_path','resources/200/1/123e4567-e89b-42d3-a456-426614174000-MTS201.pdf',
  'source_file_name','MTS201.pdf','source_file_size',1024,'content_sha256',repeat('a',64),
  'parser_name','pdfjs-dist','parser_version','4.10.38','page_count',2,'extracted_character_count',70
 ),
 jsonb_build_array(jsonb_build_object(
  'chunk_index',0,'content','Laplace transforms and engineering mathematics.',
  'page_start',1,'page_end',2,'content_sha256',repeat('b',64)
 ))
);
select public.complete_learning_resource_extraction(
 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
 '{}'::jsonb,'[]'::jsonb
);
insert into public.learning_resource_processing_jobs(
 id,resource_id,job_type,source_version_key,status,attempts,lease_token,lease_expires_at,locked_at
) values(
 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb','11111111-1111-4111-8111-111111111111',
 'reextract','source-v1','processing',1,'aaaaaaaa-bbbb-4bbb-8bbb-bbbbbbbbbbbb',now()+interval '15 minutes',now()
);
insert into public.learning_resource_processing_attempts(job_id,attempt_number)
values('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',1);

select public.complete_learning_resource_extraction(
 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb','aaaaaaaa-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
 jsonb_build_object(
  'source_version_key','source-v1','source_file_path','resources/200/1/123e4567-e89b-42d3-a456-426614174000-MTS201.pdf',
  'source_file_name','MTS201.pdf','source_file_size',1024,'content_sha256',repeat('c',64),
  'parser_name','pdfjs-dist','parser_version','4.10.38','page_count',2,'extracted_character_count',80
 ),
 jsonb_build_array(jsonb_build_object(
  'chunk_index',0,'content','Updated MTS 201 extraction replaces the previous chunk set.',
  'page_start',2,'page_end',2,'content_sha256',repeat('d',64)
 ))
);
select public.fail_learning_resource_extraction(
 'cccccccc-cccc-4ccc-8ccc-cccccccccccc','dddddddd-dddd-4ddd-8ddd-dddddddddddd',
 'needs_ocr',false,'needs_ocr',
 jsonb_build_object('source_file_path','resources/200/1/223e4567-e89b-42d3-a456-426614174000-Scanned.pdf',
 'source_file_name','Scanned.pdf','source_file_size',2048,'parser_name','pdfjs-dist','parser_version','4.10.38')
);
select public.fail_learning_resource_extraction(
 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee','ffffffff-ffff-4fff-8fff-ffffffffffff',
 'storage_download_failed',true,'failed',
 jsonb_build_object('source_file_path','resources/200/1/323e4567-e89b-42d3-a456-426614174000-Transient.pdf',
 'source_file_name','Transient.pdf','source_file_size',1024,'parser_name','pdfjs-dist','parser_version','4.10.38')
);
reset role;

do $$
begin
  if (select status from public.learning_resource_processing_jobs where id='aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa') <> 'completed' then
    raise exception 'Successful extraction did not complete the job.';
  end if;
  if (select processing_status from public.learning_resource_documents where resource_id='11111111-1111-4111-8111-111111111111') <> 'completed' then
    raise exception 'Successful extraction did not complete document metadata.';
  end if;
  if (select count(*) from public.learning_resource_chunks where resource_id='11111111-1111-4111-8111-111111111111') <> 1
     or (select content from public.learning_resource_chunks where resource_id='11111111-1111-4111-8111-111111111111') <> 'Updated MTS 201 extraction replaces the previous chunk set.' then
    raise exception 'Re-extraction duplicated chunks or failed to replace the previous chunk set.';
  end if;
  if (select outcome from public.learning_resource_processing_attempts where job_id='aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa') <> 'succeeded' then
    raise exception 'Successful attempt outcome was not recorded.';
  end if;
  if (select status from public.learning_resource_processing_jobs where id='cccccccc-cccc-4ccc-8ccc-cccccccccccc') <> 'failed'
     or (select processing_status from public.learning_resource_documents where resource_id='22222222-2222-4222-8222-222222222222') <> 'needs_ocr' then
    raise exception 'Scanned PDF was not safely marked needs_ocr.';
  end if;
  if (select status from public.learning_resource_processing_jobs where id='eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee') <> 'queued'
     or (select outcome from public.learning_resource_processing_attempts where job_id='eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee') <> 'retryable_failure' then
    raise exception 'Retryable failure did not return to the queue.';
  end if;
  if has_function_privilege('authenticated','public.complete_learning_resource_extraction(uuid,uuid,jsonb,jsonb)','EXECUTE') then
    raise exception 'Authenticated role unexpectedly has completion RPC access.';
  end if;
end $$;

select 'resource extraction RPC regression passed' as result;
