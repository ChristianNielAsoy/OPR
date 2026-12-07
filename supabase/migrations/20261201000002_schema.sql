-- =============================================================
-- CHEF schema — reference tables and personal tables
-- ERD: docs/CHEF-PLAN.md §4
-- Deviation: ingredient_aliases is a separate normalized table
--   instead of a text[] column on ingredient_master (see docs/DECISIONS.md).
-- =============================================================

-- -------------------------------------------------------
-- REFERENCE TABLES
-- -------------------------------------------------------

CREATE TABLE areas (
  psgc_code   text        PRIMARY KEY,
  name        text        NOT NULL,
  level       text        NOT NULL
                          CHECK (level IN ('region', 'province', 'city', 'municipality')),
  parent_code text        REFERENCES areas (psgc_code)
);

CREATE INDEX ON areas (parent_code);

-- ---------------------

CREATE TABLE groups (
  id        uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name      text NOT NULL,
  parent_id uuid REFERENCES groups (id),
  -- 1 = Tier A (load first), 2 = Tier B, 3 = Tier C
  tier      int  NOT NULL CHECK (tier IN (1, 2, 3))
);

CREATE INDEX ON groups (parent_id);

-- ---------------------

CREATE TABLE group_areas (
  group_id   uuid    NOT NULL REFERENCES groups (id) ON DELETE CASCADE,
  area_code  text    NOT NULL REFERENCES areas (psgc_code) ON DELETE CASCADE,
  share      numeric CHECK (share >= 0 AND share <= 1),
  is_primary bool    NOT NULL DEFAULT false,
  PRIMARY KEY (group_id, area_code)
);

-- Index for reverse lookup (which groups live in a given area).
CREATE INDEX ON group_areas (area_code);

-- ---------------------

CREATE TABLE dishes (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name        text NOT NULL,
  category    text,
  description text
);

CREATE INDEX ON dishes USING gin (to_tsvector('simple', name));

-- ---------------------

CREATE TABLE variants (
  id               uuid    PRIMARY KEY DEFAULT gen_random_uuid(),
  dish_id          uuid    NOT NULL REFERENCES dishes (id) ON DELETE CASCADE,
  group_id         uuid    REFERENCES groups (id),
  origin_area_code text    REFERENCES areas (psgc_code),
  title            text    NOT NULL,
  base_servings    int     NOT NULL DEFAULT 4 CHECK (base_servings >= 1),
  time_mins        int     CHECK (time_mins > 0),
  technique        text,
  -- stored as a Postgres array; queried with the && (overlaps) operator
  flavor_tags      text[],
  status           text    NOT NULL DEFAULT 'draft'
                           CHECK (status IN ('draft', 'sourced', 'tested')),
  authenticity     text    CHECK (authenticity IN ('traditional', 'adapted', 'mine')),
  source_url       text,
  -- manual per-serving nutrition override (shape: {kcal, protein_g, carbs_g, fat_g, sodium_mg})
  nutrition_override jsonb
);

CREATE INDEX ON variants (dish_id);
CREATE INDEX ON variants (group_id);
CREATE INDEX ON variants (origin_area_code);
CREATE INDEX ON variants (status);
CREATE INDEX ON variants USING gin (to_tsvector('simple', title));

-- ---------------------

CREATE TABLE ingredient_master (
  id             uuid    PRIMARY KEY DEFAULT gen_random_uuid(),
  name           text    NOT NULL UNIQUE,
  category       text,
  -- NULL = top-level ingredient; non-NULL = child (e.g. chicken thigh → chicken)
  parent_id      uuid    REFERENCES ingredient_master (id),
  is_staple      bool    NOT NULL DEFAULT false,
  kcal_per_100g  numeric CHECK (kcal_per_100g  >= 0),
  protein_g      numeric CHECK (protein_g      >= 0),
  carbs_g        numeric CHECK (carbs_g        >= 0),
  fat_g          numeric CHECK (fat_g          >= 0),
  sodium_mg      numeric CHECK (sodium_mg      >= 0),
  grams_per_unit numeric CHECK (grams_per_unit > 0),
  edible_pct     numeric CHECK (edible_pct     > 0 AND edible_pct <= 100),
  nutrient_source text   CHECK (nutrient_source IN ('PhilFCT', 'USDA', 'manual')),
  where_to_find  text
);

CREATE INDEX ON ingredient_master (parent_id);
CREATE INDEX ON ingredient_master USING gin (name gin_trgm_ops);

-- ---------------------

-- Normalized alias table (replaces text[] column).
-- UNIQUE (alias) enforces F03.4: one alias belongs to exactly one ingredient.
CREATE TABLE ingredient_aliases (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ingredient_id uuid NOT NULL REFERENCES ingredient_master (id) ON DELETE CASCADE,
  alias         text NOT NULL,
  UNIQUE (alias)
);

CREATE INDEX ON ingredient_aliases (ingredient_id);
CREATE INDEX ON ingredient_aliases USING gin (alias gin_trgm_ops);

-- ---------------------

CREATE TABLE variant_ingredients (
  id            uuid    PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id    uuid    NOT NULL REFERENCES variants (id) ON DELETE CASCADE,
  ingredient_id uuid    NOT NULL REFERENCES ingredient_master (id),
  -- NULL means "to taste"
  qty           numeric CHECK (qty > 0),
  unit          text,
  prep_note     text,
  section       text,
  role          text    NOT NULL DEFAULT 'main'
                        CHECK (role IN ('main', 'aromatic', 'seasoning', 'garnish')),
  optional      bool    NOT NULL DEFAULT false,
  scalable      bool    NOT NULL DEFAULT true
);

CREATE INDEX ON variant_ingredients (variant_id);
CREATE INDEX ON variant_ingredients (ingredient_id);

-- ---------------------

CREATE TABLE steps (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id uuid NOT NULL REFERENCES variants (id) ON DELETE CASCADE,
  step_order int  NOT NULL CHECK (step_order >= 1),
  body       text NOT NULL,
  UNIQUE (variant_id, step_order)
);

CREATE INDEX ON steps (variant_id);

-- ---------------------

CREATE TABLE substitutions (
  id            uuid    PRIMARY KEY DEFAULT gen_random_uuid(),
  ingredient_id uuid    NOT NULL REFERENCES ingredient_master (id),
  substitute_id uuid    NOT NULL REFERENCES ingredient_master (id),
  ratio         numeric NOT NULL DEFAULT 1 CHECK (ratio > 0),
  quality       text    NOT NULL CHECK (quality IN ('exact', 'good', 'acceptable')),
  effect_note   text,
  context       text,
  -- a substitution must be between two different ingredients
  CHECK (ingredient_id <> substitute_id),
  UNIQUE (ingredient_id, substitute_id)
);

CREATE INDEX ON substitutions (ingredient_id);
CREATE INDEX ON substitutions (substitute_id);

-- -------------------------------------------------------
-- PERSONAL TABLES (all filtered by user_id via RLS)
-- -------------------------------------------------------

CREATE TABLE pantry_items (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       uuid NOT NULL,
  ingredient_id uuid NOT NULL REFERENCES ingredient_master (id),
  qty           numeric CHECK (qty > 0),
  unit          text,
  expires_on    date
);

CREATE INDEX ON pantry_items (user_id);
CREATE INDEX ON pantry_items (ingredient_id);

-- ---------------------

CREATE TABLE favorites (
  user_id    uuid NOT NULL,
  variant_id uuid NOT NULL REFERENCES variants (id) ON DELETE CASCADE,
  PRIMARY KEY (user_id, variant_id)
);

-- Index for "how many people favorited this variant" queries.
CREATE INDEX ON favorites (variant_id);

-- ---------------------

CREATE TABLE variant_notes (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    uuid NOT NULL,
  variant_id uuid NOT NULL REFERENCES variants (id) ON DELETE CASCADE,
  body       text NOT NULL
);

CREATE INDEX ON variant_notes (user_id);
CREATE INDEX ON variant_notes (variant_id);

-- ---------------------

CREATE TABLE cooked_log (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    uuid NOT NULL,
  variant_id uuid NOT NULL REFERENCES variants (id),
  cooked_on  date NOT NULL DEFAULT CURRENT_DATE,
  rating     int  CHECK (rating >= 1 AND rating <= 5),
  note       text
);

CREATE INDEX ON cooked_log (user_id);
CREATE INDEX ON cooked_log (variant_id);

-- ---------------------

-- Stores the user's preferred substitute for a given ingredient.
-- substitute_id references ingredient_master (not substitutions table)
-- so the preference can point to any ingredient the user wants.
CREATE TABLE saved_swaps (
  user_id       uuid NOT NULL,
  ingredient_id uuid NOT NULL REFERENCES ingredient_master (id),
  substitute_id uuid NOT NULL REFERENCES ingredient_master (id),
  PRIMARY KEY (user_id, ingredient_id)
);

CREATE INDEX ON saved_swaps (substitute_id);
