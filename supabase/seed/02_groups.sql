-- Tier A ethnolinguistic groups (tier = 1 → load first).
-- Safe to re-run: ON CONFLICT DO NOTHING.

INSERT INTO groups (id, name, parent_id, tier) VALUES
  ('11111111-0001-0000-0000-000000000000', 'Tagalog',          NULL, 1),
  ('11111111-0002-0000-0000-000000000000', 'Kapampangan',      NULL, 1),
  ('11111111-0003-0000-0000-000000000000', 'Ilocano',          NULL, 1),
  ('11111111-0004-0000-0000-000000000000', 'Pangasinense',     NULL, 1),
  ('11111111-0005-0000-0000-000000000000', 'Bikolano',         NULL, 1),
  ('11111111-0006-0000-0000-000000000000', 'Ivatan',           NULL, 1),
  ('11111111-0007-0000-0000-000000000000', 'Kankanaey/Ibaloi', NULL, 1)
ON CONFLICT (id) DO NOTHING;
