-- F13 final batch: Bagnet, Paksiw na Isda, Dinengdeng, Mechado, Arroz Caldo, Menudo, Igado
-- Variants 23-29. Dishes 13-19.

-- Dishes

INSERT INTO dishes (id, name, description) VALUES
  ('aaaaaaaa-0013-0000-0000-000000000000', 'Bagnet',
   'Ilocano deep-fried crispy pork, double-fried for crackling skin.'),
  ('aaaaaaaa-0014-0000-0000-000000000000', 'Paksiw na Isda',
   'Fish simmered in vinegar with ginger and aromatics.'),
  ('aaaaaaaa-0015-0000-0000-000000000000', 'Dinengdeng',
   'Ilocano light vegetable stew flavored with fermented fish (bagoong isda).'),
  ('aaaaaaaa-0016-0000-0000-000000000000', 'Mechado',
   'Beef braised in tomato sauce, a Spanish-influenced Filipino stew.'),
  ('aaaaaaaa-0017-0000-0000-000000000000', 'Arroz Caldo',
   'Filipino rice porridge with chicken and ginger, topped with fried garlic.'),
  ('aaaaaaaa-0018-0000-0000-000000000000', 'Menudo',
   'Pork and liver stew in tomato sauce with potatoes and carrots.'),
  ('aaaaaaaa-0019-0000-0000-000000000000', 'Igado',
   'Ilocano pork and liver stir-fry with vinegar and soy sauce.')
ON CONFLICT (id) DO NOTHING;

-- Bagnet (Ilocano)

DO $$
DECLARE vid uuid := 'bbbbbbbb-0023-0000-0000-000000000000';
BEGIN

INSERT INTO variants (id, dish_id, group_id, title, base_servings, time_mins, technique, status, source_url)
SELECT vid,
  'aaaaaaaa-0013-0000-0000-000000000000',
  g.id,
  'Ilocano Bagnet',
  6, 90, 'deep-fry', 'sourced', null
FROM groups g WHERE g.name = 'Ilocano'
ON CONFLICT (id) DO NOTHING;

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, role, optional, scalable, prep_note)
SELECT vid, im.id, vi.qty, vi.unit, vi.role, vi.optional, vi.scalable, vi.prep_note
FROM (VALUES
  ('pork belly',   1.0,  'kg',  'main',      false, true,  'whole slab'),
  ('garlic',       6.0,  null,  'aromatic',  false, true,  'crushed'),
  ('black pepper', 1.0,  'tsp', 'seasoning', false, false, 'whole peppercorns'),
  ('bay leaf',     3.0,  null,  'aromatic',  false, false, null),
  ('salt',         2.0,  'tsp', 'seasoning', false, false, null),
  ('oil',          null, null,  'seasoning', false, false, 'for deep frying')
) AS vi(name, qty, unit, role, optional, scalable, prep_note)
JOIN ingredient_master im ON im.name = vi.name
WHERE NOT EXISTS (
  SELECT 1 FROM variant_ingredients x WHERE x.variant_id = vid AND x.ingredient_id = im.id
);

INSERT INTO steps (variant_id, step_order, body) VALUES
  (vid, 1, 'Boil pork belly in salted water with garlic, peppercorns, and bay leaves for 45 minutes until tender. Drain and cool completely, then refrigerate uncovered for at least 1 hour to dry the skin.'),
  (vid, 2, 'Heat oil to 160C. Deep-fry the pork for 15 minutes until cooked through. Remove and let rest 5 minutes.'),
  (vid, 3, 'Raise oil to 190C. Fry again for 10-15 minutes, splashing hot oil over the skin, until the skin is deeply golden and blistered. Drain on a rack and serve with Ilocano vinegar dip.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

END $$;

-- Paksiw na Isda (Tagalog)

DO $$
DECLARE vid uuid := 'bbbbbbbb-0024-0000-0000-000000000000';
BEGIN

INSERT INTO variants (id, dish_id, group_id, title, base_servings, time_mins, technique, status, source_url)
SELECT vid,
  'aaaaaaaa-0014-0000-0000-000000000000',
  g.id,
  'Tagalog Paksiw na Bangus',
  4, 25, 'simmer', 'sourced', null
FROM groups g WHERE g.name = 'Tagalog'
ON CONFLICT (id) DO NOTHING;

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, role, optional, scalable, prep_note)
SELECT vid, im.id, vi.qty, vi.unit, vi.role, vi.optional, vi.scalable, vi.prep_note
FROM (VALUES
  ('bangus',      1.0, null,  'main',      false, true,  'cut into steaks'),
  ('vinegar',     0.5, 'cup', 'seasoning', false, false, null),
  ('ginger',      3.0, null,  'aromatic',  false, false, 'sliced thin'),
  ('garlic',      4.0, null,  'aromatic',  false, false, 'crushed'),
  ('green chili', 3.0, null,  'aromatic',  true,  false, null),
  ('fish sauce',  2.0, 'tbsp','seasoning', false, false, null),
  ('water',       0.5, 'cup', 'seasoning', false, true,  null)
) AS vi(name, qty, unit, role, optional, scalable, prep_note)
JOIN ingredient_master im ON im.name = vi.name
WHERE NOT EXISTS (
  SELECT 1 FROM variant_ingredients x WHERE x.variant_id = vid AND x.ingredient_id = im.id
);

INSERT INTO steps (variant_id, step_order, body) VALUES
  (vid, 1, 'Arrange ginger and garlic in a wide pan. Lay fish steaks on top. Add vinegar, fish sauce, water, and green chilies.'),
  (vid, 2, 'Cover and simmer over medium-low heat for 15-20 minutes without stirring, until fish is cooked and sauce is slightly reduced.'),
  (vid, 3, 'Taste and adjust salt. Serve hot with rice.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

END $$;

-- Dinengdeng (Ilocano)

DO $$
DECLARE vid uuid := 'bbbbbbbb-0025-0000-0000-000000000000';
BEGIN

INSERT INTO variants (id, dish_id, group_id, title, base_servings, time_mins, technique, status, source_url)
SELECT vid,
  'aaaaaaaa-0015-0000-0000-000000000000',
  g.id,
  'Ilocano Dinengdeng',
  4, 30, 'simmer', 'sourced', null
FROM groups g WHERE g.name = 'Ilocano'
ON CONFLICT (id) DO NOTHING;

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, role, optional, scalable, prep_note)
SELECT vid, im.id, vi.qty, vi.unit, vi.role, vi.optional, vi.scalable, vi.prep_note
FROM (VALUES
  ('bangus',       1.0,   null,  'main',      false, true,  'grilled, flaked'),
  ('shrimp paste', 3.0,   'tbsp','seasoning', false, false, 'bagoong isda'),
  ('okra',         200.0, 'g',   'main',      false, true,  'halved'),
  ('eggplant',     2.0,   null,  'main',      false, true,  'sliced'),
  ('bitter melon', 1.0,   null,  'main',      true,  true,  'sliced'),
  ('tomato',       2.0,   null,  'aromatic',  false, true,  'quartered'),
  ('onion',        1.0,   null,  'aromatic',  false, false, 'quartered'),
  ('water',        3.0,   'cup', 'seasoning', false, true,  null)
) AS vi(name, qty, unit, role, optional, scalable, prep_note)
JOIN ingredient_master im ON im.name = vi.name
WHERE NOT EXISTS (
  SELECT 1 FROM variant_ingredients x WHERE x.variant_id = vid AND x.ingredient_id = im.id
);

INSERT INTO steps (variant_id, step_order, body) VALUES
  (vid, 1, 'Bring water to a boil with onion and tomato. Add bagoong isda and stir. Simmer 5 minutes.'),
  (vid, 2, 'Add harder vegetables (bitter melon, eggplant) first; cook 5 minutes. Add okra and cook 3 minutes more.'),
  (vid, 3, 'Add grilled flaked bangus last, stir gently, and simmer 2 minutes. Adjust salt with more bagoong isda. Serve with rice.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

END $$;

-- Mechado (Tagalog Beef)

DO $$
DECLARE vid uuid := 'bbbbbbbb-0026-0000-0000-000000000000';
BEGIN

INSERT INTO variants (id, dish_id, group_id, title, base_servings, time_mins, technique, status, source_url)
SELECT vid,
  'aaaaaaaa-0016-0000-0000-000000000000',
  g.id,
  'Tagalog Beef Mechado',
  6, 90, 'braise', 'sourced', null
FROM groups g WHERE g.name = 'Tagalog'
ON CONFLICT (id) DO NOTHING;

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, role, optional, scalable, prep_note)
SELECT vid, im.id, vi.qty, vi.unit, vi.role, vi.optional, vi.scalable, vi.prep_note
FROM (VALUES
  ('beef sirloin', 1.0, 'kg',  'main',      false, true,  'cut into 2-inch cubes'),
  ('tomato',       4.0, null,  'aromatic',  false, true,  'quartered'),
  ('onion',        2.0, null,  'aromatic',  false, true,  'sliced'),
  ('garlic',       6.0, null,  'aromatic',  false, false, 'minced'),
  ('tomato paste', 2.0, 'tbsp','seasoning', false, false, null),
  ('soy sauce',    3.0, 'tbsp','seasoning', false, false, null),
  ('calamansi',    2.0, 'tbsp','seasoning', false, false, 'juiced'),
  ('bay leaf',     3.0, null,  'aromatic',  false, false, null),
  ('potato',       2.0, null,  'main',      false, true,  'quartered'),
  ('carrot',       2.0, null,  'main',      false, true,  'chunked'),
  ('oil',          2.0, 'tbsp','seasoning', false, false, null)
) AS vi(name, qty, unit, role, optional, scalable, prep_note)
JOIN ingredient_master im ON im.name = vi.name
WHERE NOT EXISTS (
  SELECT 1 FROM variant_ingredients x WHERE x.variant_id = vid AND x.ingredient_id = im.id
);

INSERT INTO steps (variant_id, step_order, body) VALUES
  (vid, 1, 'Marinate beef in soy sauce and calamansi juice for 30 minutes. Saute garlic and onion in oil, then brown the beef. Add tomatoes and cook until softened.'),
  (vid, 2, 'Add tomato paste, bay leaves, and enough water to cover. Bring to a boil, reduce heat, cover and simmer 45-60 minutes until beef is nearly tender.'),
  (vid, 3, 'Add potatoes and carrots; simmer 15 minutes more until vegetables are cooked. Adjust seasoning and serve.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

END $$;

-- Arroz Caldo (Tagalog)

DO $$
DECLARE vid uuid := 'bbbbbbbb-0027-0000-0000-000000000000';
BEGIN

INSERT INTO variants (id, dish_id, group_id, title, base_servings, time_mins, technique, status, source_url)
SELECT vid,
  'aaaaaaaa-0017-0000-0000-000000000000',
  g.id,
  'Tagalog Arroz Caldo',
  4, 50, 'simmer', 'sourced', null
FROM groups g WHERE g.name = 'Tagalog'
ON CONFLICT (id) DO NOTHING;

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, role, optional, scalable, prep_note)
SELECT vid, im.id, vi.qty, vi.unit, vi.role, vi.optional, vi.scalable, vi.prep_note
FROM (VALUES
  ('chicken',     700.0, 'g',   'main',      false, true,  'bone-in pieces'),
  ('rice',        1.0,   'cup', 'main',      false, true,  'malagkit or regular'),
  ('ginger',      4.0,   null,  'aromatic',  false, false, 'julienned'),
  ('garlic',      6.0,   null,  'aromatic',  false, false, '4 minced, 2 fried for topping'),
  ('onion',       1.0,   null,  'aromatic',  false, false, 'diced'),
  ('fish sauce',  3.0,   'tbsp','seasoning', false, false, null),
  ('black pepper',0.5,   'tsp', 'seasoning', false, false, 'ground'),
  ('oil',         2.0,   'tbsp','seasoning', false, false, null),
  ('green onion', 3.0,   null,  'garnish',   true,  false, 'sliced'),
  ('calamansi',   2.0,   'tbsp','seasoning', true,  false, 'juiced, for serving')
) AS vi(name, qty, unit, role, optional, scalable, prep_note)
JOIN ingredient_master im ON im.name = vi.name
WHERE NOT EXISTS (
  SELECT 1 FROM variant_ingredients x WHERE x.variant_id = vid AND x.ingredient_id = im.id
);

INSERT INTO steps (variant_id, step_order, body) VALUES
  (vid, 1, 'Saute garlic, ginger, and onion in oil until softened. Add chicken pieces and brown lightly. Season with fish sauce.'),
  (vid, 2, 'Add rice and stir to coat. Pour in 6-7 cups water. Bring to a boil, then reduce heat and simmer, stirring occasionally, for 30-35 minutes until rice breaks down into a thick porridge and chicken is cooked through.'),
  (vid, 3, 'Adjust salt and pepper. Serve topped with fried garlic, sliced green onion, and a squeeze of calamansi.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

END $$;

-- Menudo (Tagalog)

DO $$
DECLARE vid uuid := 'bbbbbbbb-0028-0000-0000-000000000000';
BEGIN

INSERT INTO variants (id, dish_id, group_id, title, base_servings, time_mins, technique, status, source_url)
SELECT vid,
  'aaaaaaaa-0018-0000-0000-000000000000',
  g.id,
  'Tagalog Pork Menudo',
  6, 45, 'saute', 'sourced', null
FROM groups g WHERE g.name = 'Tagalog'
ON CONFLICT (id) DO NOTHING;

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, role, optional, scalable, prep_note)
SELECT vid, im.id, vi.qty, vi.unit, vi.role, vi.optional, vi.scalable, vi.prep_note
FROM (VALUES
  ('pork shoulder',600.0, 'g',   'main',      false, true,  'cut into 1-inch cubes'),
  ('pork liver',   200.0, 'g',   'main',      false, true,  'sliced, added last'),
  ('tomato',       3.0,   null,  'aromatic',  false, true,  'diced'),
  ('onion',        1.0,   null,  'aromatic',  false, false, 'diced'),
  ('garlic',       5.0,   null,  'aromatic',  false, false, 'minced'),
  ('tomato paste', 2.0,   'tbsp','seasoning', false, false, null),
  ('soy sauce',    2.0,   'tbsp','seasoning', false, false, null),
  ('potato',       2.0,   null,  'main',      false, true,  'cubed'),
  ('carrot',       1.0,   null,  'main',      false, true,  'cubed'),
  ('oil',          2.0,   'tbsp','seasoning', false, false, null)
) AS vi(name, qty, unit, role, optional, scalable, prep_note)
JOIN ingredient_master im ON im.name = vi.name
WHERE NOT EXISTS (
  SELECT 1 FROM variant_ingredients x WHERE x.variant_id = vid AND x.ingredient_id = im.id
);

INSERT INTO steps (variant_id, step_order, body) VALUES
  (vid, 1, 'Saute garlic and onion until soft. Add pork shoulder and cook until lightly browned. Add soy sauce, tomato, and tomato paste; stir well.'),
  (vid, 2, 'Add 1 cup water, potatoes, and carrots. Cover and simmer 20-25 minutes until pork is tender and vegetables are cooked.'),
  (vid, 3, 'Add liver in the last 5 minutes of cooking -- overcooking makes it tough. Adjust seasoning and serve.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

END $$;

-- Igado (Ilocano)

DO $$
DECLARE vid uuid := 'bbbbbbbb-0029-0000-0000-000000000000';
BEGIN

INSERT INTO variants (id, dish_id, group_id, title, base_servings, time_mins, technique, status, source_url)
SELECT vid,
  'aaaaaaaa-0019-0000-0000-000000000000',
  g.id,
  'Ilocano Igado',
  4, 40, 'saute', 'sourced', null
FROM groups g WHERE g.name = 'Ilocano'
ON CONFLICT (id) DO NOTHING;

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, role, optional, scalable, prep_note)
SELECT vid, im.id, vi.qty, vi.unit, vi.role, vi.optional, vi.scalable, vi.prep_note
FROM (VALUES
  ('pork face',    400.0, 'g',   'main',      false, true,  'ears and snout, sliced thin'),
  ('pork liver',   300.0, 'g',   'main',      false, true,  'sliced thin'),
  ('vinegar',      0.25,  'cup', 'seasoning', false, false, null),
  ('soy sauce',    3.0,   'tbsp','seasoning', false, false, null),
  ('garlic',       6.0,   null,  'aromatic',  false, false, 'minced'),
  ('onion',        1.0,   null,  'aromatic',  false, false, 'sliced'),
  ('bay leaf',     2.0,   null,  'aromatic',  false, false, null),
  ('black pepper', 0.5,   'tsp', 'seasoning', false, false, 'cracked'),
  ('green chili',  3.0,   null,  'aromatic',  true,  false, null),
  ('oil',          2.0,   'tbsp','seasoning', false, false, null)
) AS vi(name, qty, unit, role, optional, scalable, prep_note)
JOIN ingredient_master im ON im.name = vi.name
WHERE NOT EXISTS (
  SELECT 1 FROM variant_ingredients x WHERE x.variant_id = vid AND x.ingredient_id = im.id
);

INSERT INTO steps (variant_id, step_order, body) VALUES
  (vid, 1, 'Saute garlic and onion in oil. Add pork face and stir-fry over high heat for 5 minutes. Add soy sauce, vinegar (do not stir), bay leaf, and pepper. Let it boil, then stir and cook until most liquid evaporates.'),
  (vid, 2, 'Add a splash of water if needed and simmer 15 minutes until pork is tender.'),
  (vid, 3, 'Add liver and green chilies. Cook 3-5 minutes -- just until liver is no longer pink. Adjust seasoning and serve hot with rice.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

END $$;
