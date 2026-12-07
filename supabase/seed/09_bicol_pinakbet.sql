-- Bicol dishes (3) + Pinakbet (2) = 5 new variants.
-- Running total after this file: 13 variants.

-- =============================================================================
-- BICOL EXPRESS
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0004-0000-0000-000000000000',
  'Bicol Express',
  'main dish',
  'Pork cooked in coconut milk with chili and bagoong. '
  'Named after the Manila-to-Bicol train, not a Bikolano invention -- '
  'but the flavours are unmistakably Bicol.'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 9: Classic Bicol Express â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0009-0000-0000-000000000000',
  'aaaaaaaa-0004-0000-0000-000000000000',
  '11111111-0005-0000-0000-000000000000', '051700000',
  'Classic Bicol Express', 4, 50, 'simmer',
  ARRAY['spicy', 'creamy', 'rich'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0009-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'kg', 'cut into small cubes', 'main', false, true FROM ingredient_master WHERE name = 'pork belly'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.5, 'cups', null, 'seasoning', false, true FROM ingredient_master WHERE name = 'coconut milk'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'cup', null, 'seasoning', false, true FROM ingredient_master WHERE name = 'coconut cream'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 6.0, null, 'sliced into rounds', 'aromatic', false, true FROM ingredient_master WHERE name = 'red chili'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'head', 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'garlic'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'shrimp paste'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0009-0000-0000-000000000000', 1, 'Saute garlic, onion, and bagoong in a little oil until fragrant. Add pork; cook until lightly browned.'),
  ('bbbbbbbb-0009-0000-0000-000000000000', 2, 'Pour in coconut milk and add chili. Simmer uncovered over medium heat, stirring occasionally, until liquid is absorbed and oil separates -- about 25 minutes.'),
  ('bbbbbbbb-0009-0000-0000-000000000000', 3, 'Stir in coconut cream and cook 5 more minutes. Taste and add salt if needed. Serve piled on steamed rice.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- â”€â”€ Variant 10: Milder Bicol Gulay (without siling labuyo) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0010-0000-0000-000000000000',
  'aaaaaaaa-0004-0000-0000-000000000000',
  '11111111-0005-0000-0000-000000000000', '051700000',
  'Bicol Gulay', 4, 40, 'simmer',
  ARRAY['creamy', 'savory', 'mild'], 'draft', 'adapted'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0010-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.3, 'kg', 'thinly sliced', 'main', false, true FROM ingredient_master WHERE name = 'pork belly'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'cup', null, 'seasoning', false, true FROM ingredient_master WHERE name = 'coconut milk'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'main', false, true FROM ingredient_master WHERE name = 'eggplant'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'head', 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'garlic'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'fish sauce'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0010-0000-0000-000000000000', 1, 'Saute garlic and onion. Add pork and cook until lightly browned.'),
  ('bbbbbbbb-0010-0000-0000-000000000000', 2, 'Add eggplant and coconut milk. Simmer 15 minutes until pork is tender and sauce thickens.'),
  ('bbbbbbbb-0010-0000-0000-000000000000', 3, 'Season with fish sauce. Serve as a vegetable side.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- =============================================================================
-- LAING
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0005-0000-0000-000000000000',
  'Laing',
  'main dish',
  'Dried taro leaves simmered low and slow in coconut milk. '
  'A Bikolano staple -- never stir it while cooking or the leaves will itch.'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 11: Bikolano Laing â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0011-0000-0000-000000000000',
  'aaaaaaaa-0005-0000-0000-000000000000',
  '11111111-0005-0000-0000-000000000000', '051700000',
  'Bikolano Laing', 4, 60, 'simmer',
  ARRAY['creamy', 'spicy', 'earthy'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0011-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 200.0, 'g', 'dried, whole leaves', 'main', false, true FROM ingredient_master WHERE name = 'taro leaves'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'cups', null, 'seasoning', false, true FROM ingredient_master WHERE name = 'coconut milk'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'cup', null, 'seasoning', false, true FROM ingredient_master WHERE name = 'coconut cream'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.2, 'kg', 'thinly sliced', 'main', true, true FROM ingredient_master WHERE name = 'pork belly'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 4.0, null, 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'red chili'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'head', 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'garlic'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'shrimp paste'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0011-0000-0000-000000000000', 1, 'Layer taro leaves in a wide pan. Do NOT wash them first. Add pork on top, then garlic, onion, chili, and bagoong.'),
  ('bbbbbbbb-0011-0000-0000-000000000000', 2, 'Pour coconut milk over everything. Bring to a boil then lower to a bare simmer. Do NOT stir. Cook 20-25 minutes.'),
  ('bbbbbbbb-0011-0000-0000-000000000000', 3, 'Pour coconut cream over the top. Continue to simmer until the gata is absorbed and oil floats to the surface, about 15 more minutes. Only now may you gently fold.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- =============================================================================
-- PINAKBET
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0006-0000-0000-000000000000',
  'Pinakbet',
  'vegetable dish',
  'Stir-simmered mixed vegetables seasoned with bagoong. '
  'The definitive Ilocano vegetable dish; Tagalog versions use bagoong isda and add more water.'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 12: Ilocano Pinakbet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0012-0000-0000-000000000000',
  'aaaaaaaa-0006-0000-0000-000000000000',
  '11111111-0003-0000-0000-000000000000', '012800000',
  'Ilocano Pinakbet', 4, 30, 'stir-simmer',
  ARRAY['savory', 'earthy', 'funky'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0012-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.2, 'kg', 'thinly sliced', 'main', false, true FROM ingredient_master WHERE name = 'pork belly'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced into chunks', 'main', false, true FROM ingredient_master WHERE name = 'bitter melon'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'main', false, true FROM ingredient_master WHERE name = 'eggplant'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'main', false, true FROM ingredient_master WHERE name = 'okra'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'bundle', null, 'main', false, true FROM ingredient_master WHERE name = 'string beans'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'quartered', 'aromatic', false, true FROM ingredient_master WHERE name = 'tomato'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', 'Ilocano version uses bagoong isda (fermented fish)', 'seasoning', false, false FROM ingredient_master WHERE name = 'shrimp paste'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0012-0000-0000-000000000000', 1, 'Render pork fat in a wok over medium-high heat. Add onion, tomato, and garlic; saute 3 minutes.'),
  ('bbbbbbbb-0012-0000-0000-000000000000', 2, 'Add bagoong and 3 tbsp water. Layer the vegetables: harder ones (bitter melon, squash) first, then eggplant, string beans, okra last.'),
  ('bbbbbbbb-0012-0000-0000-000000000000', 3, 'Cover and cook on medium-low 10 minutes without stirring. Uncover and toss gently. Vegetables should still have some bite.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- â”€â”€ Variant 13: Tagalog Pinakbet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0013-0000-0000-000000000000',
  'aaaaaaaa-0006-0000-0000-000000000000',
  '11111111-0001-0000-0000-000000000000', '041000000',
  'Tagalog Pinakbet', 4, 30, 'simmer',
  ARRAY['savory', 'sweet', 'mild'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0013-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.2, 'kg', 'cubed', 'main', false, true FROM ingredient_master WHERE name = 'pork'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'main', false, true FROM ingredient_master WHERE name = 'bitter melon'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'main', false, true FROM ingredient_master WHERE name = 'eggplant'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'tomato'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'head', 'crushed', 'aromatic', false, true FROM ingredient_master WHERE name = 'garlic'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);

  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', 'bagoong alamang', 'seasoning', false, false FROM ingredient_master WHERE name = 'shrimp paste'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0013-0000-0000-000000000000', 1, 'Saute garlic, onion, and tomato. Add pork and cook until lightly browned.'),
  ('bbbbbbbb-0013-0000-0000-000000000000', 2, 'Stir in bagoong. Add 1/4 cup water and all vegetables. Cover and simmer 10-12 minutes.'),
  ('bbbbbbbb-0013-0000-0000-000000000000', 3, 'Stir gently and serve. The Tagalog version is wetter than the Ilocano original.')
ON CONFLICT (variant_id, step_order) DO NOTHING;
