-- Sinigang (3 variants) + Kare-kare (2 variants) = 5 new variants.
-- Running total after this file: 8 variants.
-- Safe to re-run: ON CONFLICT (id) DO NOTHING + WHERE NOT EXISTS guards.

-- â”€â”€ Helper macro (inline) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
-- Each ingredient row: SELECT variant_uuid, ingredient_name, qty, unit, prep, role, opt, scale

-- =============================================================================
-- SINIGANG
-- A tart tamarind-based soup, the definitive Filipino comfort dish.
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0002-0000-0000-000000000000',
  'Sinigang',
  'soup',
  'A sour tamarind broth with vegetables and your protein of choice. '
  'The sourness is the soul of the dish -- adjust to taste.'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 4: Tagalog Pork Sinigang â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0004-0000-0000-000000000000',
  'aaaaaaaa-0002-0000-0000-000000000000',
  '11111111-0001-0000-0000-000000000000', '041000000',
  'Tagalog Pork Sinigang', 4, 50, 'boil',
  ARRAY['sour', 'savory', 'light'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0004-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'kg', 'cut into chunks', 'main', false, true FROM ingredient_master WHERE name = 'pork ribs'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.5, 'liters', null, 'aromatic', false, true FROM ingredient_master WHERE name = 'water'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 3.0, 'tbsp', 'powder or paste', 'seasoning', false, false FROM ingredient_master WHERE name = 'tamarind'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'quartered', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, null, 'halved', 'aromatic', false, true FROM ingredient_master WHERE name = 'tomato'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 6.0, null, null, 'main', false, true FROM ingredient_master WHERE name = 'okra'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'bundle', 'cut into 2-inch pieces', 'main', false, true FROM ingredient_master WHERE name = 'kangkong'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'fish sauce'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, null, 'whole', 'aromatic', true, false FROM ingredient_master WHERE name = 'green chili'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0004-0000-0000-000000000000', 1, 'Bring water to a boil with onion and tomato. Add pork ribs and simmer for 25-30 minutes, skimming scum as it rises.'),
  ('bbbbbbbb-0004-0000-0000-000000000000', 2, 'Stir in tamarind paste. Season with fish sauce. Add okra and string beans; cook 5 minutes.'),
  ('bbbbbbbb-0004-0000-0000-000000000000', 3, 'Add kangkong, stir, and immediately remove from heat. Adjust sourness and salt. Serve hot with steamed rice.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- â”€â”€ Variant 5: Ilocano Sinigang sa Miso â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0005-0000-0000-000000000000',
  'aaaaaaaa-0002-0000-0000-000000000000',
  '11111111-0003-0000-0000-000000000000', '012800000',
  'Ilocano Sinigang sa Miso', 4, 40, 'boil',
  ARRAY['sour', 'savory', 'umami'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0005-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'kg', 'cleaned and sliced', 'main', false, true FROM ingredient_master WHERE name = 'bangus'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.2, 'liters', null, 'aromatic', false, true FROM ingredient_master WHERE name = 'water'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 3.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'tamarind'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', 'white or yellow', 'seasoning', false, false FROM ingredient_master WHERE name = 'shrimp paste'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'quartered', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, null, 'halved', 'aromatic', false, true FROM ingredient_master WHERE name = 'tomato'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'bundle', null, 'main', false, true FROM ingredient_master WHERE name = 'kangkong'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0005-0000-0000-000000000000', 1, 'Boil water with onion and tomato. Stir in bagoong and tamarind; simmer 5 minutes.'),
  ('bbbbbbbb-0005-0000-0000-000000000000', 2, 'Add bangus and cook until opaque, about 8 minutes.'),
  ('bbbbbbbb-0005-0000-0000-000000000000', 3, 'Drop in kangkong, stir once, remove from heat. Serve immediately.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- â”€â”€ Variant 6: Bikolano Sinigang sa Gata â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0006-0000-0000-000000000000',
  'aaaaaaaa-0002-0000-0000-000000000000',
  '11111111-0005-0000-0000-000000000000', '051700000',
  'Bikolano Sinigang sa Gata', 4, 45, 'boil, simmer',
  ARRAY['sour', 'creamy', 'spicy'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0006-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'kg', 'sliced', 'main', false, true FROM ingredient_master WHERE name = 'pork'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'cup', null, 'seasoning', false, true FROM ingredient_master WHERE name = 'coconut milk'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'tamarind'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 3.0, null, 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'red chili'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'bundle', null, 'main', false, true FROM ingredient_master WHERE name = 'kangkong'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'fish sauce'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0006-0000-0000-000000000000', 1, 'Simmer pork in 2 cups water until tender, about 25 minutes.'),
  ('bbbbbbbb-0006-0000-0000-000000000000', 2, 'Stir in tamarind and coconut milk. Add chili. Simmer 5 minutes; do not boil hard or the gata will curdle.'),
  ('bbbbbbbb-0006-0000-0000-000000000000', 3, 'Season with fish sauce. Add kangkong, stir, and serve.')
ON CONFLICT (variant_id, step_order) DO NOTHING;


-- =============================================================================
-- KARE-KARE
-- Peanut-based braise, always served with bagoong.
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0003-0000-0000-000000000000',
  'Kare-kare',
  'main dish',
  'A thick peanut stew with oxtail and vegetables, inseparable from bagoong alamang. '
  'One of the most labour-intensive and celebrated Filipino dishes.'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 7: Tagalog Kare-kare â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0007-0000-0000-000000000000',
  'aaaaaaaa-0003-0000-0000-000000000000',
  '11111111-0001-0000-0000-000000000000', '041000000',
  'Tagalog Kare-kare', 6, 120, 'braise',
  ARRAY['nutty', 'savory', 'rich'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0007-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'kg', 'cut into 2-inch pieces', 'main', false, true FROM ingredient_master WHERE name = 'oxtail'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'cup', 'ground', 'seasoning', false, true FROM ingredient_master WHERE name = 'peanuts'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'head', 'crushed', 'aromatic', false, true FROM ingredient_master WHERE name = 'garlic'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'annatto seeds'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced lengthwise', 'main', false, true FROM ingredient_master WHERE name = 'eggplant'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'bundle', 'cut to 2-inch', 'main', false, true FROM ingredient_master WHERE name = 'string beans'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 6.0, null, null, 'main', false, true FROM ingredient_master WHERE name = 'okra'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'head', 'separated into petals', 'main', false, true FROM ingredient_master WHERE name = 'banana blossom'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 3.0, 'tbsp', 'sauteed in garlic', 'seasoning', false, false FROM ingredient_master WHERE name = 'shrimp paste'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0007-0000-0000-000000000000', 1, 'Boil oxtail 1.5-2 hours until very tender. Reserve 3 cups broth.'),
  ('bbbbbbbb-0007-0000-0000-000000000000', 2, 'Saute garlic and onion in annatto oil. Add oxtail, pour in reserved broth, and stir in ground peanuts. Simmer until sauce thickens, about 15 minutes.'),
  ('bbbbbbbb-0007-0000-0000-000000000000', 3, 'Blanch eggplant, string beans, okra, and banana blossom separately. Arrange over the stew.'),
  ('bbbbbbbb-0007-0000-0000-000000000000', 4, 'Serve with sauteed bagoong alamang on the side -- never stir it into the pot.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- â”€â”€ Variant 8: Kapampangan Kare-kare sa Gata â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0008-0000-0000-000000000000',
  'aaaaaaaa-0003-0000-0000-000000000000',
  '11111111-0002-0000-0000-000000000000', '035400000',
  'Kapampangan Kare-kare sa Gata', 6, 110, 'braise',
  ARRAY['nutty', 'creamy', 'rich'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0008-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.75, 'kg', 'cut into chunks', 'main', false, true FROM ingredient_master WHERE name = 'oxtail'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.25, 'kg', 'cleaned', 'main', true, true FROM ingredient_master WHERE name = 'shrimp'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.75, 'cup', 'ground', 'seasoning', false, true FROM ingredient_master WHERE name = 'peanuts'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'cup', null, 'seasoning', false, true FROM ingredient_master WHERE name = 'coconut cream'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'main', false, true FROM ingredient_master WHERE name = 'eggplant'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 3.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'shrimp paste'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0008-0000-0000-000000000000', 1, 'Pressure-cook oxtail 45 minutes or braise 90 minutes until tender. Reserve broth.'),
  ('bbbbbbbb-0008-0000-0000-000000000000', 2, 'Saute onion and garlic. Add oxtail and broth. Stir in ground peanuts and coconut cream. Simmer until sauce coats the back of a spoon.'),
  ('bbbbbbbb-0008-0000-0000-000000000000', 3, 'Add shrimp and eggplant; cook 5 minutes more. Serve with sauteed bagoong.')
ON CONFLICT (variant_id, step_order) DO NOTHING;
