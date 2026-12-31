-- Keep announcement deletion from scanning the entire notification-action token table.
-- admin_delete_announcement removes action tokens for the notifications belonging
-- to one announcement before deleting those notification rows.
create index if not exists clariva_notification_action_tokens_notification_id_idx
  on public.clariva_notification_action_tokens (notification_id);
