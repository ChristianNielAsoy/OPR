-- Tinola (2) + Nilaga (2) + Bulalo (1) + Caldereta (2) + Sisig (1) + Dinuguan (1) = 9 variants.
-- Running total after this file: 22 variants.

-- =============================================================================
-- TINOLA
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0007-0000-0000-000000000000',
  'Tinola',
  'soup',
  'Ginger-based chicken soup with green papaya and malunggay. '
  'Simple, nourishing, one of the most cooked Filipino soups.'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 14: Tagalog Chicken Tinola â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0014-0000-0000-000000000000',
  'aaaaaaaa-0007-0000-0000-000000000000',
  '11111111-0001-0000-0000-000000000000', '041000000',
  'Tagalog Chicken Tinola', 4, 45, 'boil, simmer',
  ARRAY['savory', 'gingery', 'light'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0014-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.75, 'kg', 'cut into serving pieces', 'main', false, true FROM ingredient_master WHERE name = 'chicken'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'wedged', 'main', false, true FROM ingredient_master WHERE name = 'green papaya'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'cup', 'leaves only', 'main', false, true FROM ingredient_master WHERE name = 'malunggay'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'thumb', 'julienned', 'aromatic', false, true FROM ingredient_master WHERE name = 'ginger'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'head', 'crushed', 'aromatic', false, true FROM ingredient_master WHERE name = 'garlic'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'fish sauce'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0014-0000-0000-000000000000', 1, 'Saute ginger, onion, and garlic until fragrant. Add chicken and cook until no longer pink.'),
  ('bbbbbbbb-0014-0000-0000-000000000000', 2, 'Pour in 4 cups water. Season with fish sauce. Simmer 20 minutes.'),
  ('bbbbbbbb-0014-0000-0000-000000000000', 3, 'Add green papaya and cook 8 minutes. Drop in malunggay leaves, stir, and serve.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- â”€â”€ Variant 15: Ilocano Tinola with Lemongrass â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0015-0000-0000-000000000000',
  'aaaaaaaa-0007-0000-0000-000000000000',
  '11111111-0003-0000-0000-000000000000', '012800000',
  'Ilocano Tinola', 4, 45, 'boil, simmer',
  ARRAY['savory', 'gingery', 'citrusy'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0015-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.75, 'kg', 'cut into pieces', 'main', false, true FROM ingredient_master WHERE name = 'chicken'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'wedged', 'main', false, true FROM ingredient_master WHERE name = 'green papaya'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'stalks', 'bruised', 'aromatic', false, false FROM ingredient_master WHERE name = 'lemongrass'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'thumb', 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'ginger'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'fish sauce'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'cup', 'leaves only', 'main', true, true FROM ingredient_master WHERE name = 'malunggay'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0015-0000-0000-000000000000', 1, 'Simmer chicken with ginger and lemongrass in 4 cups water for 20 minutes.'),
  ('bbbbbbbb-0015-0000-0000-000000000000', 2, 'Remove lemongrass. Add papaya; cook 8 minutes. Season with fish sauce.'),
  ('bbbbbbbb-0015-0000-0000-000000000000', 3, 'Add malunggay if using; serve hot.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- =============================================================================
-- NILAGA (Boiled soup)
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0008-0000-0000-000000000000',
  'Nilaga',
  'soup',
  'A simple boiled soup of pork or beef with vegetables. '
  'The word means "boiled" -- minimal seasoning lets the meat and vegetables speak.'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 16: Tagalog Pork Nilaga â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0016-0000-0000-000000000000',
  'aaaaaaaa-0008-0000-0000-000000000000',
  '11111111-0001-0000-0000-000000000000', '041000000',
  'Pork Nilaga', 4, 60, 'boil, simmer',
  ARRAY['savory', 'light', 'homey'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0016-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'kg', 'bone-in chunks', 'main', false, true FROM ingredient_master WHERE name = 'pork ribs'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, null, 'quartered', 'main', false, true FROM ingredient_master WHERE name = 'potato'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.25, 'head', 'wedged', 'main', false, true FROM ingredient_master WHERE name = 'cabbage'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'quartered', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'tsp', 'whole', 'seasoning', false, false FROM ingredient_master WHERE name = 'black pepper'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'fish sauce'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0016-0000-0000-000000000000', 1, 'Boil pork in 6 cups water. Skim scum, then add onion and peppercorns. Simmer 35-40 minutes until tender.'),
  ('bbbbbbbb-0016-0000-0000-000000000000', 2, 'Add potato and cook 10 minutes. Season with fish sauce.'),
  ('bbbbbbbb-0016-0000-0000-000000000000', 3, 'Add cabbage, cook 2 minutes, and serve.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- â”€â”€ Variant 17: Beef Nilaga â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0017-0000-0000-000000000000',
  'aaaaaaaa-0008-0000-0000-000000000000',
  '11111111-0001-0000-0000-000000000000', '041000000',
  'Beef Nilaga', 4, 90, 'boil, simmer',
  ARRAY['savory', 'beefy', 'homey'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0017-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'kg', 'bone-in short ribs', 'main', false, true FROM ingredient_master WHERE name = 'beef short ribs'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, null, 'quartered', 'main', false, true FROM ingredient_master WHERE name = 'potato'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'quartered', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.25, 'head', 'wedged', 'main', false, true FROM ingredient_master WHERE name = 'cabbage'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'tsp', 'whole', 'seasoning', false, false FROM ingredient_master WHERE name = 'black pepper'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'fish sauce'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0017-0000-0000-000000000000', 1, 'Boil beef in 6 cups water; skim thoroughly. Add onion and peppercorns. Simmer 1 hour until meat pulls easily from bone.'),
  ('bbbbbbbb-0017-0000-0000-000000000000', 2, 'Add potato; cook 12 minutes. Season with fish sauce.'),
  ('bbbbbbbb-0017-0000-0000-000000000000', 3, 'Add cabbage, cook 2 minutes, and serve with rice and patis on the side.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- =============================================================================
-- BULALO
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0009-0000-0000-000000000000',
  'Bulalo',
  'soup',
  'Beef shank soup prized for the bone marrow that melts into the broth. '
  'A specialty of Batangas; best eaten when the marrow is still molten.'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 18: Batangas Bulalo â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0018-0000-0000-000000000000',
  'aaaaaaaa-0009-0000-0000-000000000000',
  '11111111-0001-0000-0000-000000000000', '041000000',
  'Batangas Bulalo', 4, 150, 'boil, low simmer',
  ARRAY['rich', 'beefy', 'fatty'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0018-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'kg', 'bone-in shank, cross-cut to expose marrow', 'main', false, true FROM ingredient_master WHERE name = 'beef short ribs'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, null, 'quartered', 'main', false, true FROM ingredient_master WHERE name = 'potato'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'quartered', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'tsp', 'whole', 'seasoning', false, false FROM ingredient_master WHERE name = 'black pepper'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'tbsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'fish sauce'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.25, 'head', 'wedged', 'main', false, true FROM ingredient_master WHERE name = 'cabbage'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0018-0000-0000-000000000000', 1, 'Blanch beef shank in boiling water 5 minutes; discard water and rinse. This removes excess scum.'),
  ('bbbbbbbb-0018-0000-0000-000000000000', 2, 'Cover shanks with fresh water (8 cups). Add onion and peppercorns. Simmer on the lowest heat 2-2.5 hours until meat falls off the bone and marrow is molten.'),
  ('bbbbbbbb-0018-0000-0000-000000000000', 3, 'Add potato; cook 12 minutes. Add cabbage and cook 2 more minutes. Season, serve immediately so the marrow stays runny.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- =============================================================================
-- CALDERETA
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0010-0000-0000-000000000000',
  'Caldereta',
  'main dish',
  'A Spanish-influenced tomato and liver spread stew. '
  'Richer and more assertive than the other Tagalog braises.'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 19: Tagalog Beef Caldereta â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0019-0000-0000-000000000000',
  'aaaaaaaa-0010-0000-0000-000000000000',
  '11111111-0001-0000-0000-000000000000', '041000000',
  'Tagalog Beef Caldereta', 6, 90, 'braise',
  ARRAY['savory', 'tomatoey', 'rich'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0019-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.75, 'kg', 'cubed', 'main', false, true FROM ingredient_master WHERE name = 'beef'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'cup', null, 'seasoning', false, true FROM ingredient_master WHERE name = 'tomato paste'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'head', 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'garlic'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, null, 'quartered', 'main', false, true FROM ingredient_master WHERE name = 'potato'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'main', false, true FROM ingredient_master WHERE name = 'carrot'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 50.0, 'g', 'mashed with a fork', 'seasoning', false, false FROM ingredient_master WHERE name = 'pork liver'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, null, 'sliced', 'aromatic', true, true FROM ingredient_master WHERE name = 'red chili'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0019-0000-0000-000000000000', 1, 'Marinate beef in soy sauce 30 minutes. Brown in oil, then set aside. Saute garlic and onion in the same pan.'),
  ('bbbbbbbb-0019-0000-0000-000000000000', 2, 'Return beef. Add tomato paste and 2 cups water. Simmer covered 50 minutes until beef is tender.'),
  ('bbbbbbbb-0019-0000-0000-000000000000', 3, 'Add potato and carrot; cook 10 minutes. Stir in mashed liver. Simmer 5 more minutes; adjust seasoning.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- â”€â”€ Variant 20: Kapampangan Goat Caldereta â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0020-0000-0000-000000000000',
  'aaaaaaaa-0010-0000-0000-000000000000',
  '11111111-0002-0000-0000-000000000000', '035400000',
  'Kapampangan Calderetang Kambing', 6, 90, 'braise',
  ARRAY['savory', 'gamey', 'rich'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0020-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.75, 'kg', 'cubed, pre-marinated in vinegar', 'main', false, true FROM ingredient_master WHERE name = 'beef'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'cup', null, 'seasoning', false, true FROM ingredient_master WHERE name = 'tomato paste'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'cup', null, 'seasoning', false, true FROM ingredient_master WHERE name = 'vinegar'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'sliced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'head', 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'garlic'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, null, 'quartered', 'main', false, true FROM ingredient_master WHERE name = 'potato'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 50.0, 'g', 'mashed', 'seasoning', false, false FROM ingredient_master WHERE name = 'pork liver'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0020-0000-0000-000000000000', 1, 'Marinate meat in vinegar and garlic 1 hour to tame the gamey note. Drain.'),
  ('bbbbbbbb-0020-0000-0000-000000000000', 2, 'Brown meat in oil. Saute garlic and onion. Add tomato paste and water; braise 60 minutes.'),
  ('bbbbbbbb-0020-0000-0000-000000000000', 3, 'Add potato; cook 10 minutes. Stir in liver spread and chili. Adjust seasoning.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- =============================================================================
-- SISIG (Kapampangan)
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0011-0000-0000-000000000000',
  'Sisig',
  'main dish',
  'Chopped pork face, ears, and liver with onion and chili, served sizzling. '
  'A Kapampangan invention that became a national obsession.'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 21: Kapampangan Sisig â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0021-0000-0000-000000000000',
  'aaaaaaaa-0011-0000-0000-000000000000',
  '11111111-0002-0000-0000-000000000000', '035400000',
  'Kapampangan Sisig', 4, 90, 'boil, grill, chop',
  ARRAY['savory', 'sour', 'fatty', 'spicy'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0021-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'kg', 'boiled and grilled', 'main', false, true FROM ingredient_master WHERE name = 'pork face'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 100.0, 'g', 'boiled and grilled', 'main', false, true FROM ingredient_master WHERE name = 'pork liver'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 4.0, null, 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'red chili'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 3.0, null, 'juice only', 'seasoning', false, false FROM ingredient_master WHERE name = 'calamansi'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'tsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'black pepper'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 2.0, null, 'fried sunny-side up', 'garnish', true, true FROM ingredient_master WHERE name = 'eggs'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0021-0000-0000-000000000000', 1, 'Boil pork face and liver until tender. Grill or broil until charred and crispy on the outside. Chop finely.'),
  ('bbbbbbbb-0021-0000-0000-000000000000', 2, 'Mix chopped meat with onion and chili in a sizzling plate or cast iron pan. Season with calamansi and pepper.'),
  ('bbbbbbbb-0021-0000-0000-000000000000', 3, 'Heat on stove until sizzling. Top with a fried egg if desired. Serve immediately.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

-- =============================================================================
-- DINUGUAN (Tagalog)
-- =============================================================================
INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0012-0000-0000-000000000000',
  'Dinuguan',
  'main dish',
  'Pork cooked in vinegar and pig blood. Dark, funky, and deeply comforting. '
  'Often paired with puto (steamed rice cakes).'
) ON CONFLICT (id) DO NOTHING;

-- â”€â”€ Variant 22: Tagalog Dinuguan â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
INSERT INTO variants (id, dish_id, group_id, origin_area_code, title, base_servings, time_mins, technique, flavor_tags, status, authenticity)
VALUES (
  'bbbbbbbb-0022-0000-0000-000000000000',
  'aaaaaaaa-0012-0000-0000-000000000000',
  '11111111-0001-0000-0000-000000000000', '041000000',
  'Tagalog Dinuguan', 4, 50, 'simmer',
  ARRAY['savory', 'sour', 'funky', 'rich'], 'draft', 'traditional'
) ON CONFLICT (id) DO NOTHING;

DO $$ DECLARE vid uuid := 'bbbbbbbb-0022-0000-0000-000000000000'; BEGIN
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'kg', 'cubed', 'main', false, true FROM ingredient_master WHERE name = 'pork'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'cup', 'fresh, stirred', 'main', false, true FROM ingredient_master WHERE name = 'pork blood'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 0.5, 'cup', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'vinegar'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, null, 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'onion'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'head', 'minced', 'aromatic', false, true FROM ingredient_master WHERE name = 'garlic'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 3.0, null, 'whole', 'aromatic', false, true FROM ingredient_master WHERE name = 'green chili'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
  INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, prep_note, role, optional, scalable)
  SELECT vid, id, 1.0, 'tsp', null, 'seasoning', false, false FROM ingredient_master WHERE name = 'sugar'
  AND NOT EXISTS (SELECT 1 FROM variant_ingredients WHERE variant_id = vid AND ingredient_id = ingredient_master.id);
END $$;

INSERT INTO steps (variant_id, step_order, body) VALUES
  ('bbbbbbbb-0022-0000-0000-000000000000', 1, 'Saute garlic and onion. Add pork; cook until lightly browned.'),
  ('bbbbbbbb-0022-0000-0000-000000000000', 2, 'Add vinegar. Do NOT stir; let it cook for 2 minutes. Then stir in sugar and chili.'),
  ('bbbbbbbb-0022-0000-0000-000000000000', 3, 'Pour in blood slowly, stirring constantly. Simmer on low heat 15-20 minutes until thick and cooked through. Adjust sourness.')
ON CONFLICT (variant_id, step_order) DO NOTHING;
