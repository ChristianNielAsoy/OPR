-- Additional ingredients for the F13 starter recipe set.
-- Extends 04_ingredients.sql with vegetables, cuts, and aromatics needed
-- for Sinigang, Kare-kare, Bicol Express, Pinakbet, Tinola, and others.
-- Safe to re-run: ON CONFLICT (name) DO NOTHING.

-- ── New vegetables & aromatics ────────────────────────────────────────────────
INSERT INTO ingredient_master (name, category, is_staple) VALUES
  ('tamarind',       'souring',   false),  -- sampalok
  ('okra',           'vegetable', false),
  ('taro',           'vegetable', false),  -- gabi
  ('taro leaves',    'vegetable', false),  -- dahon ng gabi, for laing
  ('lemongrass',     'aromatic',  false),  -- tanglad
  ('green papaya',   'vegetable', false),
  ('malunggay',      'vegetable', false),  -- moringa
  ('cabbage',        'vegetable', false),
  ('carrot',         'vegetable', false),
  ('leeks',          'aromatic',  false),
  ('green chili',    'spice',     false),  -- siling haba (finger chili, mild)
  ('banana blossom', 'vegetable', false),  -- puso ng saging
  ('dried shrimp',   'condiment', false),  -- hibi
  ('coconut cream',  'liquid',    false)   -- kakang gata (already in 04? guard handles it)
ON CONFLICT (name) DO NOTHING;

-- ── New protein cuts (parent_id via subquery) ─────────────────────────────────
INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'pork ribs', 'protein', false, id FROM ingredient_master WHERE name = 'pork'
ON CONFLICT (name) DO NOTHING;

INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'pork liver', 'protein', false, id FROM ingredient_master WHERE name = 'pork'
ON CONFLICT (name) DO NOTHING;

INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'pork face', 'protein', false, id FROM ingredient_master WHERE name = 'pork'
ON CONFLICT (name) DO NOTHING;

INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'pork blood', 'protein', false, id FROM ingredient_master WHERE name = 'pork'
ON CONFLICT (name) DO NOTHING;

INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'oxtail', 'protein', false, id FROM ingredient_master WHERE name = 'beef'
ON CONFLICT (name) DO NOTHING;

INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'beef short ribs', 'protein', false, id FROM ingredient_master WHERE name = 'beef'
ON CONFLICT (name) DO NOTHING;

INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'beef sirloin', 'protein', false, id FROM ingredient_master WHERE name = 'beef'
ON CONFLICT (name) DO NOTHING;

-- ── Aliases ───────────────────────────────────────────────────────────────────
INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('sampalok'), ('tamarind paste'), ('tamarind powder')) AS a(alias)
WHERE name = 'tamarind' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('gabi'), ('taro root')) AS a(alias)
WHERE name = 'taro' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('dahon ng gabi'), ('gabi leaves')) AS a(alias)
WHERE name = 'taro leaves' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('tanglad'), ('lemon grass'), ('serai')) AS a(alias)
WHERE name = 'lemongrass' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('green papaya'), ('unripe papaya'), ('papaya')) AS a(alias)
WHERE name = 'green papaya' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('malunggay leaves'), ('moringa'), ('kamunggay')) AS a(alias)
WHERE name = 'malunggay' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('repolyo'), ('petsay')) AS a(alias)
WHERE name = 'cabbage' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('karot'), ('kalabasa na pula')) AS a(alias)
WHERE name = 'carrot' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('siling haba'), ('finger chili'), ('long chili'), ('siling pansigang')) AS a(alias)
WHERE name = 'green chili' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('puso ng saging'), ('banana heart')) AS a(alias)
WHERE name = 'banana blossom' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('hibi'), ('dried small shrimp')) AS a(alias)
WHERE name = 'dried shrimp' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('tadyang', 'spare ribs')) AS a(alias)
WHERE name = 'pork ribs' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('atay ng baboy'), ('pig liver')) AS a(alias)
WHERE name = 'pork liver' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('maskara'), ('pig face'), ('pig ears')) AS a(alias)
WHERE name = 'pork face' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('dugo'), ('pig blood')) AS a(alias)
WHERE name = 'pork blood' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('buntot ng baka'), ('ox tail')) AS a(alias)
WHERE name = 'oxtail' ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('bulalo cut'), ('beef shank with marrow')) AS a(alias)
WHERE name = 'beef short ribs' ON CONFLICT (alias) DO NOTHING;
