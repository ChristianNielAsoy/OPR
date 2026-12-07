-- Core Filipino cooking ingredients with Tagalog/regional aliases.
-- Staples (is_staple = true) are auto-assumed in the pantry matcher (F04).
-- parent_id links child cuts/forms to their parent ingredient (F03.3).
-- Safe to re-run: INSERT … ON CONFLICT (name) DO NOTHING.

-- ── Helper: resolve ingredient name → id in a single expression ──────────────
-- Used by alias inserts below; avoids hard-coding UUIDs across files.

-- ── Staples ───────────────────────────────────────────────────────────────────
INSERT INTO ingredient_master (name, category, is_staple) VALUES
  ('salt',        'seasoning', true),
  ('oil',         'fat',       true),
  ('water',       'liquid',    true),
  ('rice',        'grain',     true),
  ('garlic',      'aromatic',  true),
  ('onion',       'aromatic',  true),
  ('soy sauce',   'condiment', true),
  ('vinegar',     'condiment', true),
  ('black pepper','seasoning', true)
ON CONFLICT (name) DO NOTHING;

-- ── Proteins ──────────────────────────────────────────────────────────────────
INSERT INTO ingredient_master (name, category, is_staple) VALUES
  ('chicken',        'protein', false),
  ('pork',           'protein', false),
  ('beef',           'protein', false),
  ('bangus',         'protein', false),   -- milkfish
  ('tilapia',        'protein', false),
  ('shrimp',         'protein', false),
  ('eggs',           'protein', false)
ON CONFLICT (name) DO NOTHING;

-- Child cuts (parent_id set via subquery)
INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'chicken thigh', 'protein', false, id FROM ingredient_master WHERE name = 'chicken'
ON CONFLICT (name) DO NOTHING;

INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'chicken breast', 'protein', false, id FROM ingredient_master WHERE name = 'chicken'
ON CONFLICT (name) DO NOTHING;

INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'pork belly', 'protein', false, id FROM ingredient_master WHERE name = 'pork'
ON CONFLICT (name) DO NOTHING;

INSERT INTO ingredient_master (name, category, is_staple, parent_id)
SELECT 'pork shoulder', 'protein', false, id FROM ingredient_master WHERE name = 'pork'
ON CONFLICT (name) DO NOTHING;

-- ── Aromatics & vegetables ────────────────────────────────────────────────────
INSERT INTO ingredient_master (name, category, is_staple) VALUES
  ('ginger',          'aromatic',  false),
  ('bay leaf',        'aromatic',  false),
  ('tomato',          'vegetable', false),
  ('potato',          'vegetable', false),
  ('sweet potato',    'vegetable', false),
  ('sayote',          'vegetable', false),   -- chayote
  ('eggplant',        'vegetable', false),
  ('string beans',    'vegetable', false),
  ('bitter melon',    'vegetable', false),   -- ampalaya
  ('pechay',          'vegetable', false),   -- bok choy variant
  ('kangkong',        'vegetable', false),   -- water spinach
  ('green onion',     'aromatic',  false),
  ('red chili',       'spice',     false),
  ('turmeric',        'spice',     false)
ON CONFLICT (name) DO NOTHING;

-- ── Condiments & sauces ───────────────────────────────────────────────────────
INSERT INTO ingredient_master (name, category, is_staple) VALUES
  ('fish sauce',      'condiment', false),
  ('oyster sauce',    'condiment', false),
  ('coconut milk',    'liquid',    false),
  ('coconut cream',   'liquid',    false),
  ('tomato paste',    'condiment', false),
  ('shrimp paste',    'condiment', false),   -- bagoong alamang
  ('annatto seeds',   'spice',     false),   -- atsuete
  ('peanuts',         'nut',       false),
  ('sugar',           'seasoning', false),
  ('calamansi',       'citrus',    false)
ON CONFLICT (name) DO NOTHING;

-- ── Aliases ───────────────────────────────────────────────────────────────────
-- Each alias is UNIQUE across all ingredients (F03.4 enforced by DB constraint).
-- Tagalog names, regional variants, and common English alternatives.

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES
  ('asin')
) AS a(alias) WHERE name = 'salt'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('mantika'), ('cooking oil')) AS a(alias) WHERE name = 'oil'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('tubig')) AS a(alias) WHERE name = 'water'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('bigas'), ('kanin'), ('white rice')) AS a(alias) WHERE name = 'rice'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('bawang'), ('ajo')) AS a(alias) WHERE name = 'garlic'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('sibuyas'), ('bombay onion'), ('red onion')) AS a(alias) WHERE name = 'onion'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('toyo'), ('toyomansi')) AS a(alias) WHERE name = 'soy sauce'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('suka'), ('sukang maasim'), ('cane vinegar'), ('white vinegar')) AS a(alias)
WHERE name = 'vinegar'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('paminta'), ('pamintang buo'), ('peppercorn')) AS a(alias)
WHERE name = 'black pepper'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('manok')) AS a(alias) WHERE name = 'chicken'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('baboy'), ('karne')) AS a(alias) WHERE name = 'pork'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('baka'), ('beef steak')) AS a(alias) WHERE name = 'beef'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('milkfish')) AS a(alias) WHERE name = 'bangus'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('liempo')) AS a(alias) WHERE name = 'pork belly'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('luya')) AS a(alias) WHERE name = 'ginger'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('laurel'), ('dahon ng laurel'), ('bay laurel')) AS a(alias)
WHERE name = 'bay leaf'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('kamatis')) AS a(alias) WHERE name = 'tomato'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('patatas'), ('papas')) AS a(alias) WHERE name = 'potato'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('kamote')) AS a(alias) WHERE name = 'sweet potato'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('chayote')) AS a(alias) WHERE name = 'sayote'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('talong')) AS a(alias) WHERE name = 'eggplant'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('sitaw'), ('yard-long beans')) AS a(alias) WHERE name = 'string beans'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('ampalaya'), ('bitter gourd')) AS a(alias) WHERE name = 'bitter melon'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('bok choy'), ('Chinese cabbage')) AS a(alias) WHERE name = 'pechay'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('water spinach'), ('swamp cabbage')) AS a(alias) WHERE name = 'kangkong'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('siling labuyo'), ('bird chili')) AS a(alias) WHERE name = 'red chili'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('luyang dilaw'), ('yellow ginger')) AS a(alias) WHERE name = 'turmeric'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('patis')) AS a(alias) WHERE name = 'fish sauce'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('gata')) AS a(alias) WHERE name = 'coconut milk'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('bagoong alamang'), ('shrimp bagoong')) AS a(alias) WHERE name = 'shrimp paste'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('atsuete'), ('achuete'), ('annatto')) AS a(alias) WHERE name = 'annatto seeds'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('mani')) AS a(alias) WHERE name = 'peanuts'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('asukal'), ('brown sugar')) AS a(alias) WHERE name = 'sugar'
ON CONFLICT (alias) DO NOTHING;

INSERT INTO ingredient_aliases (ingredient_id, alias)
SELECT id, alias FROM ingredient_master
CROSS JOIN (VALUES ('kalamansi'), ('Philippine lime'), ('calamondin')) AS a(alias)
WHERE name = 'calamansi'
ON CONFLICT (alias) DO NOTHING;
