-- Substitution pairs for the adobo×3 fixture (and common Filipino cooking swaps).
-- These drive the "needs_swap" bucket in match_variants (F09, F10).
--
-- Quality scale:
--   exact      — same flavour profile, 1:1 ratio
--   good       — works well, minor difference
--   acceptable — noticeable change, still makes the dish
--
-- Safe to re-run: ON CONFLICT (ingredient_id, substitute_id) DO NOTHING.

-- ── Helpers ───────────────────────────────────────────────────────────────────
-- Each INSERT resolves names → UUIDs via sub-selects on ingredient_master.

-- fish sauce ↔ soy sauce
-- Patis and toyo are both salty umami liquids; fish sauce adds more funk.
INSERT INTO substitutions (ingredient_id, substitute_id, ratio, quality, effect_note, context)
SELECT
  (SELECT id FROM ingredient_master WHERE name = 'fish sauce'),
  (SELECT id FROM ingredient_master WHERE name = 'soy sauce'),
  1.0, 'good',
  'Loses the fermented funk; add a pinch of salt to compensate.',
  'braised dishes, adobo'
WHERE (SELECT id FROM ingredient_master WHERE name = 'fish sauce') IS NOT NULL
  AND (SELECT id FROM ingredient_master WHERE name = 'soy sauce') IS NOT NULL
ON CONFLICT (ingredient_id, substitute_id) DO NOTHING;

INSERT INTO substitutions (ingredient_id, substitute_id, ratio, quality, effect_note, context)
SELECT
  (SELECT id FROM ingredient_master WHERE name = 'soy sauce'),
  (SELECT id FROM ingredient_master WHERE name = 'fish sauce'),
  1.0, 'acceptable',
  'Stronger umami and salt hit; reduces to almost nothing if overcooked.',
  'marinades, braised dishes'
WHERE (SELECT id FROM ingredient_master WHERE name = 'soy sauce') IS NOT NULL
  AND (SELECT id FROM ingredient_master WHERE name = 'fish sauce') IS NOT NULL
ON CONFLICT (ingredient_id, substitute_id) DO NOTHING;

-- pork belly → pork shoulder (same meat, leaner cut)
INSERT INTO substitutions (ingredient_id, substitute_id, ratio, quality, effect_note, context)
SELECT
  (SELECT id FROM ingredient_master WHERE name = 'pork belly'),
  (SELECT id FROM ingredient_master WHERE name = 'pork shoulder'),
  1.0, 'exact',
  'Less fat renders out; cook a few minutes longer.',
  'all pork dishes'
WHERE (SELECT id FROM ingredient_master WHERE name = 'pork belly') IS NOT NULL
  AND (SELECT id FROM ingredient_master WHERE name = 'pork shoulder') IS NOT NULL
ON CONFLICT (ingredient_id, substitute_id) DO NOTHING;

-- pork belly → chicken thigh (lighter protein)
INSERT INTO substitutions (ingredient_id, substitute_id, ratio, quality, effect_note, context)
SELECT
  (SELECT id FROM ingredient_master WHERE name = 'pork belly'),
  (SELECT id FROM ingredient_master WHERE name = 'chicken thigh'),
  1.0, 'acceptable',
  'Result is lighter and less fatty; reduce braising time by 10 minutes.',
  'adobo, braises'
WHERE (SELECT id FROM ingredient_master WHERE name = 'pork belly') IS NOT NULL
  AND (SELECT id FROM ingredient_master WHERE name = 'chicken thigh') IS NOT NULL
ON CONFLICT (ingredient_id, substitute_id) DO NOTHING;

-- pork → chicken (main protein swap)
INSERT INTO substitutions (ingredient_id, substitute_id, ratio, quality, effect_note, context)
SELECT
  (SELECT id FROM ingredient_master WHERE name = 'pork'),
  (SELECT id FROM ingredient_master WHERE name = 'chicken'),
  1.0, 'acceptable',
  'Shorter cook time; white meat dries out faster so watch the braise.',
  'adobo, stews'
WHERE (SELECT id FROM ingredient_master WHERE name = 'pork') IS NOT NULL
  AND (SELECT id FROM ingredient_master WHERE name = 'chicken') IS NOT NULL
ON CONFLICT (ingredient_id, substitute_id) DO NOTHING;

-- chicken → pork
INSERT INTO substitutions (ingredient_id, substitute_id, ratio, quality, effect_note, context)
SELECT
  (SELECT id FROM ingredient_master WHERE name = 'chicken'),
  (SELECT id FROM ingredient_master WHERE name = 'pork'),
  1.0, 'acceptable',
  'Richer, fattier result; needs 10–15 more minutes in the braise.',
  'adobo, stews'
WHERE (SELECT id FROM ingredient_master WHERE name = 'chicken') IS NOT NULL
  AND (SELECT id FROM ingredient_master WHERE name = 'pork') IS NOT NULL
ON CONFLICT (ingredient_id, substitute_id) DO NOTHING;

-- calamansi → lime (sourness)
INSERT INTO substitutions (ingredient_id, substitute_id, ratio, quality, effect_note, context)
SELECT
  (SELECT id FROM ingredient_master WHERE name = 'calamansi'),
  (SELECT id FROM ingredient_master WHERE name = 'vinegar'),
  0.5, 'good',
  'Use half the amount; vinegar is sharper and lacks the floral note.',
  'dipping sauces, marinades'
WHERE (SELECT id FROM ingredient_master WHERE name = 'calamansi') IS NOT NULL
  AND (SELECT id FROM ingredient_master WHERE name = 'vinegar') IS NOT NULL
ON CONFLICT (ingredient_id, substitute_id) DO NOTHING;

-- shrimp paste (bagoong) → fish sauce
INSERT INTO substitutions (ingredient_id, substitute_id, ratio, quality, effect_note, context)
SELECT
  (SELECT id FROM ingredient_master WHERE name = 'shrimp paste'),
  (SELECT id FROM ingredient_master WHERE name = 'fish sauce'),
  0.5, 'good',
  'Less chunky texture; use half the volume.',
  'kare-kare condiment, vegetable dishes'
WHERE (SELECT id FROM ingredient_master WHERE name = 'shrimp paste') IS NOT NULL
  AND (SELECT id FROM ingredient_master WHERE name = 'fish sauce') IS NOT NULL
ON CONFLICT (ingredient_id, substitute_id) DO NOTHING;

-- coconut milk → coconut cream (diluted)
INSERT INTO substitutions (ingredient_id, substitute_id, ratio, quality, effect_note, context)
SELECT
  (SELECT id FROM ingredient_master WHERE name = 'coconut milk'),
  (SELECT id FROM ingredient_master WHERE name = 'coconut cream'),
  0.5, 'good',
  'Dilute with equal water; richer so use half and top up with water.',
  'ginataan, bicol express'
WHERE (SELECT id FROM ingredient_master WHERE name = 'coconut milk') IS NOT NULL
  AND (SELECT id FROM ingredient_master WHERE name = 'coconut cream') IS NOT NULL
ON CONFLICT (ingredient_id, substitute_id) DO NOTHING;

-- tomato paste → tomato (fresh, reduced)
INSERT INTO substitutions (ingredient_id, substitute_id, ratio, quality, effect_note, context)
SELECT
  (SELECT id FROM ingredient_master WHERE name = 'tomato paste'),
  (SELECT id FROM ingredient_master WHERE name = 'tomato'),
  3.0, 'good',
  'Use 3× the amount and cook down until thick.',
  'caldereta, menudo, tomato-based stews'
WHERE (SELECT id FROM ingredient_master WHERE name = 'tomato paste') IS NOT NULL
  AND (SELECT id FROM ingredient_master WHERE name = 'tomato') IS NOT NULL
ON CONFLICT (ingredient_id, substitute_id) DO NOTHING;
