-- Luzon regions and provinces relevant to Tier A ethnolinguistic groups.
-- PSGC codes follow the PSA 9-digit format (verify against official list at
-- https://psa.gov.ph/classification/psgc before promoting to production).
-- Safe to re-run: ON CONFLICT DO NOTHING.

-- ── Regions ──────────────────────────────────────────────────────────────────
INSERT INTO areas (psgc_code, name, level, parent_code) VALUES
  ('010000000', 'Ilocos Region',                       'region', NULL),
  ('020000000', 'Cagayan Valley',                      'region', NULL),
  ('030000000', 'Central Luzon',                       'region', NULL),
  ('040000000', 'CALABARZON',                          'region', NULL),
  ('050000000', 'Bicol Region',                        'region', NULL),
  ('140000000', 'Cordillera Administrative Region',    'region', NULL)
ON CONFLICT (psgc_code) DO NOTHING;

-- ── Provinces ─────────────────────────────────────────────────────────────────
INSERT INTO areas (psgc_code, name, level, parent_code) VALUES
  -- Region I – Ilocos
  ('012800000', 'Ilocos Norte',   'province', '010000000'),
  ('012900000', 'Ilocos Sur',     'province', '010000000'),
  ('013300000', 'La Union',       'province', '010000000'),
  ('015500000', 'Pangasinan',     'province', '010000000'),
  -- Region II – Cagayan Valley (home of Ivatan/Batanes)
  ('020800000', 'Batanes',        'province', '020000000'),
  -- Region III – Central Luzon
  ('030800000', 'Bulacan',        'province', '030000000'),
  ('034900000', 'Nueva Ecija',    'province', '030000000'),
  ('035400000', 'Pampanga',       'province', '030000000'),
  ('036900000', 'Tarlac',         'province', '030000000'),
  ('030700000', 'Bataan',         'province', '030000000'),
  -- Region IV-A – CALABARZON
  ('041000000', 'Batangas',       'province', '040000000'),
  ('042100000', 'Cavite',         'province', '040000000'),
  ('043400000', 'Laguna',         'province', '040000000'),
  ('045600000', 'Quezon',         'province', '040000000'),
  ('045800000', 'Rizal',          'province', '040000000'),
  -- Region V – Bicol
  ('050800000', 'Albay',          'province', '050000000'),
  ('051600000', 'Camarines Norte','province', '050000000'),
  ('051700000', 'Camarines Sur',  'province', '050000000'),
  ('052000000', 'Catanduanes',    'province', '050000000'),
  ('054300000', 'Masbate',        'province', '050000000'),
  ('056200000', 'Sorsogon',       'province', '050000000'),
  -- CAR – Cordillera
  ('141400000', 'Benguet',        'province', '140000000'),
  ('142700000', 'Ifugao',         'province', '140000000'),
  ('143200000', 'Kalinga',        'province', '140000000'),
  ('144400000', 'Mountain Province','province','140000000')
ON CONFLICT (psgc_code) DO NOTHING;
