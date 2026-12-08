-- Secure, authenticated sharing for published Clariva resource documents.
-- Raw share tokens are never stored; only SHA-256 hashes are persisted.
CREATE TABLE IF NOT EXISTS public.document_share_links (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  resource_id uuid NOT NULL REFERENCES public."Resources"(id) ON DELETE CASCADE,
  created_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  token_hash text NOT NULL UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz,
  redemption_count bigint NOT NULL DEFAULT 0 CHECK (redemption_count >= 0)
);

CREATE INDEX IF NOT EXISTS document_share_links_resource_id_idx
  ON public.document_share_links(resource_id);
CREATE INDEX IF NOT EXISTS document_share_links_creator_idx
  ON public.document_share_links(created_by);
CREATE INDEX IF NOT EXISTS document_share_links_expiry_idx
  ON public.document_share_links(expires_at)
  WHERE revoked_at IS NULL;

ALTER TABLE public.document_share_links ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.document_share_links FROM anon, authenticated;
GRANT ALL ON TABLE public.document_share_links TO service_role;
