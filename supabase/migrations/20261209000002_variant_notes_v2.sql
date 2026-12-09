-- F32: add kind, resolved, and created_at to variant_notes.

ALTER TABLE variant_notes
  ADD COLUMN IF NOT EXISTS kind       text        NOT NULL DEFAULT 'general',
  ADD COLUMN IF NOT EXISTS resolved   bool        NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS created_at timestamptz NOT NULL DEFAULT now();

-- Index for "fetch latest unresolved" queries.
CREATE INDEX IF NOT EXISTS variant_notes_unresolved
  ON variant_notes (variant_id, resolved, created_at DESC);
