-- Primary area associations for each Tier A group.
-- share = NULL means the group spans the province but share is unquantified.
-- Safe to re-run: ON CONFLICT DO NOTHING.

INSERT INTO group_areas (group_id, area_code, is_primary, share) VALUES
  -- Tagalog → CALABARZON core provinces
  ('11111111-0001-0000-0000-000000000000', '041000000', true,  NULL), -- Batangas
  ('11111111-0001-0000-0000-000000000000', '043400000', false, NULL), -- Laguna
  ('11111111-0001-0000-0000-000000000000', '045600000', false, NULL), -- Quezon
  ('11111111-0001-0000-0000-000000000000', '030800000', false, NULL), -- Bulacan

  -- Kapampangan → Pampanga (primary), Tarlac and Bataan (partial)
  ('11111111-0002-0000-0000-000000000000', '035400000', true,  NULL), -- Pampanga
  ('11111111-0002-0000-0000-000000000000', '036900000', false, NULL), -- Tarlac
  ('11111111-0002-0000-0000-000000000000', '030700000', false, NULL), -- Bataan

  -- Ilocano → Ilocos Norte and Sur (primary), La Union
  ('11111111-0003-0000-0000-000000000000', '012800000', true,  NULL), -- Ilocos Norte
  ('11111111-0003-0000-0000-000000000000', '012900000', false, NULL), -- Ilocos Sur
  ('11111111-0003-0000-0000-000000000000', '013300000', false, NULL), -- La Union

  -- Pangasinense → Pangasinan
  ('11111111-0004-0000-0000-000000000000', '015500000', true,  NULL), -- Pangasinan

  -- Bikolano → Camarines Sur and Albay (primary)
  ('11111111-0005-0000-0000-000000000000', '051700000', true,  NULL), -- Camarines Sur
  ('11111111-0005-0000-0000-000000000000', '050800000', false, NULL), -- Albay
  ('11111111-0005-0000-0000-000000000000', '056200000', false, NULL), -- Sorsogon

  -- Ivatan → Batanes
  ('11111111-0006-0000-0000-000000000000', '020800000', true,  NULL), -- Batanes

  -- Kankanaey/Ibaloi → Benguet (primary), Mountain Province
  ('11111111-0007-0000-0000-000000000000', '141400000', true,  NULL), -- Benguet
  ('11111111-0007-0000-0000-000000000000', '144400000', false, NULL)  -- Mountain Province
ON CONFLICT (group_id, area_code) DO NOTHING;
