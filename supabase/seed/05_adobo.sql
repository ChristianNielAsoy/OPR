-- Adobo x3 test fixture -- Tagalog, Kapampangan, Ilocano variants.
-- This is the canonical test fixture for F01-F05 (see CHEF-PLAN.md section 9).
--
-- Sample pantries from the plan:
--   A: chicken, potato, tomato, garlic, onion
--   B: pork, vinegar, soy sauce, garlic, peppercorn
--   C: only rice and egg
--
-- All text is original; source for the recipes is traditional knowledge.
-- Status: 'draft' -- to be promoted to 'sourced' after the cook tests them.
-- Safe to re-run: all inserts use ON CONFLICT (id) DO NOTHING or
-- WHERE NOT EXISTS guards.

-- ---- Dish -------------------------------------------------------------------
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0001-0000-0000-000000000000',
  'Adobo',
  'main dish',
  'A Filipino braise using vinegar and aromatics as the primary flavoring. '
  'Each region and household interprets it differently -- from the soy-dark '
  'Tagalog version to the pale, dry Kapampangan white adobo.'
) ON CONFLICT (id) DO NOTHING;


-- ============================================================
-- Variant 1: Tagalog Chicken Adobo
-- ============================================================
INSERT INTO variants (
  id, dish_id, group_id, origin_area_code,
  title, base_servings, time_mins, technique,
  flavor_tags, status, authenticity
) VALUES (
  'bbbbbbbb-0001-0000-0000-000000000000',
  'aaaaaaaa-0001-0000-0000-000000000000',
  '11111111-0001-0000-0000-000000000000',
  '041000000',
  'Tagalog Chicken Adobo',
  4, 50, 'braise',
  ARRAY['savory', 'tangy', 'garlicky'],
  'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

-- Ingredients: insert each row only if no ingredient row exists yet for this variant + ingredient pair.
INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0001-0000-0000-000000000000', im.id,
       1.0, 'kg', 'cut into serving pieces', 'main', false, true
FROM ingredient_master im WHERE im.name = 'chicken'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0001-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0001-0000-0000-000000000000', im.id,
       1.0, 'head', 'crushed', 'aromatic', false, true
FROM ingredient_master im WHERE im.name = 'garlic'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0001-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0001-0000-0000-000000000000', im.id,
       0.5, 'cup', NULL, 'aromatic', false, true
FROM ingredient_master im WHERE im.name = 'vinegar'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0001-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0001-0000-0000-000000000000', im.id,
       0.25, 'cup', NULL, 'seasoning', false, true
FROM ingredient_master im WHERE im.name = 'soy sauce'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0001-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0001-0000-0000-000000000000', im.id,
       1.0, 'tsp', 'whole', 'seasoning', false, false
FROM ingredient_master im WHERE im.name = 'black pepper'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0001-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0001-0000-0000-000000000000', im.id,
       3.0, NULL, NULL, 'aromatic', false, false
FROM ingredient_master im WHERE im.name = 'bay leaf'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0001-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0001-0000-0000-000000000000', im.id,
       0.5, 'cup', NULL, 'aromatic', false, true
FROM ingredient_master im WHERE im.name = 'water'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0001-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0001-0000-0000-000000000000', 1,
   'Combine chicken, soy sauce, vinegar, garlic, and peppercorns in a bowl. Marinate for at least 30 minutes.'),
  ('bbbbbbbb-0001-0000-0000-000000000000', 2,
   'Transfer everything to a heavy pot. Add bay leaves and water. Do not stir yet.'),
  ('bbbbbbbb-0001-0000-0000-000000000000', 3,
   'Bring to a boil over medium-high heat, then lower to a simmer. Cover and cook for 25 minutes.'),
  ('bbbbbbbb-0001-0000-0000-000000000000', 4,
   'Uncover and continue simmering until the sauce reduces to a glossy coating on the chicken, about 10-15 minutes more.'),
  ('bbbbbbbb-0001-0000-0000-000000000000', 5,
   'Taste and adjust with salt or a splash more vinegar. Serve over rice.')
ON CONFLICT (variant_id, step_order) DO NOTHING;


-- ============================================================
-- Variant 2: Kapampangan White Adobo
-- The Kapampangan adobong puti skips soy sauce entirely. The result is
-- pale, dry, and intensely garlicky -- cooked until all liquid evaporates
-- and the meat fries in its own fat.
-- ============================================================
INSERT INTO variants (
  id, dish_id, group_id, origin_area_code,
  title, base_servings, time_mins, technique,
  flavor_tags, status, authenticity
) VALUES (
  'bbbbbbbb-0002-0000-0000-000000000000',
  'aaaaaaaa-0001-0000-0000-000000000000',
  '11111111-0002-0000-0000-000000000000',
  '035400000',
  'Kapampangan White Adobo',
  4, 65, 'braise, pan-fry',
  ARRAY['savory', 'tangy', 'garlicky', 'dry'],
  'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0002-0000-0000-000000000000', im.id,
       0.75, 'kg', 'cut into 2-inch pieces', 'main', false, true
FROM ingredient_master im WHERE im.name = 'pork belly'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0002-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0002-0000-0000-000000000000', im.id,
       1.5, 'head', 'crushed', 'aromatic', false, true
FROM ingredient_master im WHERE im.name = 'garlic'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0002-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0002-0000-0000-000000000000', im.id,
       1.0, 'cup', NULL, 'aromatic', false, true
FROM ingredient_master im WHERE im.name = 'vinegar'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0002-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0002-0000-0000-000000000000', im.id,
       1.0, 'tsp', 'whole', 'seasoning', false, false
FROM ingredient_master im WHERE im.name = 'black pepper'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0002-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0002-0000-0000-000000000000', im.id,
       3.0, NULL, NULL, 'aromatic', false, false
FROM ingredient_master im WHERE im.name = 'bay leaf'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0002-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0002-0000-0000-000000000000', im.id,
       1.0, 'tsp', NULL, 'seasoning', false, false
FROM ingredient_master im WHERE im.name = 'salt'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0002-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0002-0000-0000-000000000000', 1,
   'Place pork, vinegar, garlic, peppercorns, bay leaves, and salt in a pot. Do not stir yet -- adding heat before stirring keeps the vinegar from toughening the meat.'),
  ('bbbbbbbb-0002-0000-0000-000000000000', 2,
   'Bring to a boil uncovered over medium heat, then lower to a gentle simmer. Cover and cook for 30 minutes.'),
  ('bbbbbbbb-0002-0000-0000-000000000000', 3,
   'Uncover. Continue cooking until all the liquid has completely evaporated, about 15-20 minutes, stirring occasionally.'),
  ('bbbbbbbb-0002-0000-0000-000000000000', 4,
   'Once dry, let the pork fry in its own rendered fat until lightly browned and slightly crisp on the edges, about 10 minutes.'),
  ('bbbbbbbb-0002-0000-0000-000000000000', 5,
   'Remove bay leaves. Serve immediately -- the crust softens as it cools.')
ON CONFLICT (variant_id, step_order) DO NOTHING;


-- ============================================================
-- Variant 3: Ilocano Pork Adobo
-- The Ilocano version tends toward more vinegar and uses fish sauce (patis)
-- rather than soy sauce. Ginger is a common addition that sets it apart.
-- ============================================================
INSERT INTO variants (
  id, dish_id, group_id, origin_area_code,
  title, base_servings, time_mins, technique,
  flavor_tags, status, authenticity
) VALUES (
  'bbbbbbbb-0003-0000-0000-000000000000',
  'aaaaaaaa-0001-0000-0000-000000000000',
  '11111111-0003-0000-0000-000000000000',
  '012800000',
  'Ilocano Pork Adobo',
  4, 55, 'braise',
  ARRAY['savory', 'tangy', 'funky', 'warming'],
  'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0003-0000-0000-000000000000', im.id,
       0.75, 'kg', 'cut into chunks', 'main', false, true
FROM ingredient_master im WHERE im.name = 'pork'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0003-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0003-0000-0000-000000000000', im.id,
       0.75, 'cup', NULL, 'aromatic', false, true
FROM ingredient_master im WHERE im.name = 'vinegar'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0003-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0003-0000-0000-000000000000', im.id,
       1.0, 'head', 'crushed', 'aromatic', false, true
FROM ingredient_master im WHERE im.name = 'garlic'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0003-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0003-0000-0000-000000000000', im.id,
       2.0, 'tbsp', 'sliced into coins', 'aromatic', true, true
FROM ingredient_master im WHERE im.name = 'ginger'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0003-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0003-0000-0000-000000000000', im.id,
       2.0, 'tbsp', NULL, 'seasoning', false, false
FROM ingredient_master im WHERE im.name = 'fish sauce'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0003-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0003-0000-0000-000000000000', im.id,
       1.0, 'tsp', 'whole', 'seasoning', false, false
FROM ingredient_master im WHERE im.name = 'black pepper'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0003-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0003-0000-0000-000000000000', im.id,
       2.0, NULL, NULL, 'aromatic', false, false
FROM ingredient_master im WHERE im.name = 'bay leaf'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0003-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
SELECT 'bbbbbbbb-0003-0000-0000-000000000000', im.id,
       1.0, 'tbsp', NULL, 'aromatic', false, false
FROM ingredient_master im WHERE im.name = 'oil'
AND NOT EXISTS (SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = 'bbbbbbbb-0003-0000-0000-000000000000' AND x.ingredient_id = im.id);

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0003-0000-0000-000000000000', 1,
   'Marinate pork in vinegar, fish sauce, garlic, and peppercorns for 20 minutes at room temperature.'),
  ('bbbbbbbb-0003-0000-0000-000000000000', 2,
   'Heat oil in a heavy pot over medium heat. Saute ginger until fragrant, then add garlic from the marinade.'),
  ('bbbbbbbb-0003-0000-0000-000000000000', 3,
   'Add pork with its marinade. Add bay leaves. Bring to a boil, then lower heat to a simmer.'),
  ('bbbbbbbb-0003-0000-0000-000000000000', 4,
   'Cover and cook for 35 minutes, turning the pork occasionally, until tender.'),
  ('bbbbbbbb-0003-0000-0000-000000000000', 5,
   'Uncover and reduce the sauce to your preferred thickness. The Ilocano version is typically more sour than sweet.')
ON CONFLICT (variant_id, step_order) DO NOTHING;
