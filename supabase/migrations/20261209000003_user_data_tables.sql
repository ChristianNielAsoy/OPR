-- =============================================================
-- User data tables: settings, collections, grocery, planner
-- Replaces localStorage for all personal, non-pantry data.
-- =============================================================

-- ── user_settings ─────────────────────────────────────────────
-- One row per user. Holds all toggleable pantry preferences.

CREATE TABLE user_settings (
  user_id              uuid    PRIMARY KEY,
  staples_on           bool    NOT NULL DEFAULT true,
  excluded_staple_ids  uuid[]  NOT NULL DEFAULT '{}',
  use_it_up            bool    NOT NULL DEFAULT false
);

ALTER TABLE user_settings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own_data" ON user_settings
  FOR ALL USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- ── collections ───────────────────────────────────────────────
-- Named recipe lists (Handaan, Merienda, etc.).

CREATE TABLE collections (
  id         uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    uuid        NOT NULL,
  name       text        NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX ON collections (user_id);

ALTER TABLE collections ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own_data" ON collections
  FOR ALL USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- ── collection_variants ───────────────────────────────────────
-- Many-to-many between collections and variants.
-- Cascade-deletes when the collection or variant is removed.

CREATE TABLE collection_variants (
  collection_id uuid NOT NULL REFERENCES collections (id) ON DELETE CASCADE,
  variant_id    uuid NOT NULL REFERENCES variants (id)   ON DELETE CASCADE,
  PRIMARY KEY (collection_id, variant_id)
);

CREATE INDEX ON collection_variants (variant_id);

ALTER TABLE collection_variants ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own_data" ON collection_variants
  FOR ALL
  USING (EXISTS (
    SELECT 1 FROM collections c
    WHERE c.id = collection_id AND c.user_id = auth.uid()
  ))
  WITH CHECK (EXISTS (
    SELECT 1 FROM collections c
    WHERE c.id = collection_id AND c.user_id = auth.uid()
  ));

-- ── grocery_items ─────────────────────────────────────────────
-- Persistent shopping list. UNIQUE (user_id, name) prevents
-- duplicates and allows safe upsert-based addMany.

CREATE TABLE grocery_items (
  id           uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      uuid        NOT NULL,
  name         text        NOT NULL,
  from_variant text,
  created_at   timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, name)
);

CREATE INDEX ON grocery_items (user_id);

ALTER TABLE grocery_items ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own_data" ON grocery_items
  FOR ALL USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- ── meal_plan_meals ───────────────────────────────────────────
-- Weekly planner entries. week_iso stores ISO week strings
-- (e.g. "2026-W49"). day_of_week: 0=Mon … 6=Sun.

CREATE TABLE meal_plan_meals (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       uuid NOT NULL,
  week_iso      text NOT NULL,
  day_of_week   int  NOT NULL CHECK (day_of_week BETWEEN 0 AND 6),
  variant_id    uuid NOT NULL REFERENCES variants (id) ON DELETE CASCADE,
  dish_name     text NOT NULL,
  variant_title text NOT NULL
);

CREATE INDEX ON meal_plan_meals (user_id, week_iso);

ALTER TABLE meal_plan_meals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own_data" ON meal_plan_meals
  FOR ALL USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
