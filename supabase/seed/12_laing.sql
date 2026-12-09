-- F13 final variant: Bikolano Laing (variant 30, dish 20).
-- Brings the starter set to exactly 30 variants and gives Bikolano its third recipe.

INSERT INTO dishes (id, name, category, description) VALUES (
  'aaaaaaaa-0020-0000-0000-000000000000',
  'Laing',
  'main dish',
  'Bikolano dried taro-leaf stew cooked entirely in coconut milk with chili and your '
  'choice of protein. Richer and spicier than other coconut-milk dishes because the '
  'leaves are never stirred until the first coconut milk has been absorbed.'
) ON CONFLICT (id) DO NOTHING;

-- Variant 30: Bikolano Laing

DO $$
DECLARE vid uuid := 'bbbbbbbb-0030-0000-0000-000000000000';
BEGIN

INSERT INTO variants (id, dish_id, group_id, title, base_servings, time_mins,
                      technique, flavor_tags, status, authenticity)
SELECT vid,
  'aaaaaaaa-0020-0000-0000-000000000000',
  g.id,
  'Bikolano Laing',
  6, 60, 'simmer',
  ARRAY['spicy', 'rich', 'coconutty'],
  'sourced', 'traditional'
FROM groups g WHERE g.name = 'Bikolano'
ON CONFLICT (id) DO NOTHING;

INSERT INTO variant_ingredients (variant_id, ingredient_id, qty, unit, role,
                                  optional, scalable, prep_note)
SELECT vid, im.id, vi.qty, vi.unit, vi.role, vi.optional, vi.scalable, vi.prep_note
FROM (VALUES
  ('taro leaves',  200.0, 'g',   'main',      false, true,  'dried, loosely packed'),
  ('coconut milk', 400.0, 'ml',  'main',      false, true,  'first extraction, do not stir'),
  ('coconut cream',200.0, 'ml',  'main',      false, true,  'second extraction, added later'),
  ('pork belly',   200.0, 'g',   'main',      true,  true,  'cut into small pieces'),
  ('shrimp paste',   2.0, 'tbsp','seasoning', false, false, 'bagoong alamang'),
  ('green chili',    6.0, null,  'aromatic',  false, false, 'siling haba, left whole'),
  ('garlic',         5.0, null,  'aromatic',  false, false, 'crushed'),
  ('onion',          1.0, null,  'aromatic',  false, false, 'thinly sliced'),
  ('ginger',         2.0, null,  'aromatic',  false, false, 'sliced thin')
) AS vi(name, qty, unit, role, optional, scalable, prep_note)
JOIN ingredient_master im ON im.name = vi.name
WHERE NOT EXISTS (
  SELECT 1 FROM variant_ingredients x
  WHERE x.variant_id = vid AND x.ingredient_id = im.id
);

INSERT INTO steps (variant_id, step_order, body) VALUES
  (vid, 1, 'Spread the dried taro leaves in a wide pot. Scatter garlic, onion, ginger, '
            'green chilies, shrimp paste, and pork belly over and between the leaves. '
            'Do not stir yet.'),
  (vid, 2, 'Pour the first coconut milk over everything. Cook uncovered over medium heat '
            'until the coconut milk is fully absorbed, about 20 minutes. Resist stirring '
            'during this stage or the leaves will become slimy.'),
  (vid, 3, 'Once the first milk is absorbed and the oil from the coconut begins to '
            'render, add the second coconut milk. Stir gently now. Simmer uncovered '
            'another 20-25 minutes, stirring occasionally, until the sauce thickens and '
            'coats the leaves. Season with more shrimp paste if needed. Serve with rice.')
ON CONFLICT (variant_id, step_order) DO NOTHING;

END $$;
