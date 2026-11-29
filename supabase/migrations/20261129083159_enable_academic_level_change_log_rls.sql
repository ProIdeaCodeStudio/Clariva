-- Add defense-in-depth row-level security to the private academic change audit log.
-- No client policies are created; existing restricted grants remain unchanged.
alter table private.academic_level_change_log enable row level security;
