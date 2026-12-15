-- Clariva share links do not expire automatically. They remain valid until
-- the creator revokes them or the underlying resource is removed.
ALTER TABLE public.document_share_links
  ALTER COLUMN expires_at DROP NOT NULL;

UPDATE public.document_share_links
SET expires_at = NULL
WHERE expires_at IS NOT NULL;

DROP INDEX IF EXISTS public.document_share_links_expiry_idx;
