-- =============================================================
-- F60 / F52: ingredient prices and cost-per-serving support.
--
-- ingredient_prices — user's own observed prices.
-- price_references  — DA/PSA reference prices (read-only from app).
-- user_settings     — extended with budget and cost-mode columns.
-- =============================================================

-- ── ingredient_prices ─────────────────────────────────────────────────────────
-- User's personal price log. price_per_base is the normalized price per 1 of
-- the ingredient's base_unit (kg, L, or pc) so cost functions don't need to
-- re-convert per query.
-- A partial unique index ensures only one "current" price per ingredient/store
-- by enforcing uniqueness on (user_id, ingredient_id, store, observed_on).

CREATE TABLE ingredient_prices (
  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id        uuid        NOT NULL,
  ingredient_id  uuid        NOT NULL REFERENCES ingredient_master (id),
  price_php      numeric     NOT NULL CHECK (price_php > 0),
  pack_qty       numeric     CHECK (pack_qty > 0),
  pack_unit      text,
  -- price per ingredient_master base unit (kg / L / pc), computed on insert
  price_per_base numeric     CHECK (price_per_base > 0),
  store          text,
  observed_on    date        NOT NULL DEFAULT CURRENT_DATE,
  created_at     timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX ON ingredient_prices (user_id, ingredient_id, observed_on DESC);

ALTER TABLE ingredient_prices ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own_data" ON ingredient_prices
  FOR ALL
  USING  (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- ── price_references ──────────────────────────────────────────────────────────
-- DA/PSA weekly reference prices. Read-only from the app (no INSERT policy).
-- Loaded via seed or admin import only.

CREATE TABLE price_references (
  id             uuid    PRIMARY KEY DEFAULT gen_random_uuid(),
  ingredient_id  uuid    NOT NULL REFERENCES ingredient_master (id),
  price_per_base numeric NOT NULL CHECK (price_per_base > 0),
  -- PSGC region code, e.g. '13' = NCR. NULL means national average.
  region_code    text,
  week_start     date    NOT NULL,
  source         text    NOT NULL CHECK (source IN ('DA', 'PSA')),
  source_url     text
);

CREATE INDEX ON price_references (ingredient_id, week_start DESC);
CREATE INDEX ON price_references (region_code);

ALTER TABLE price_references ENABLE ROW LEVEL SECURITY;
-- Public read; no write from the app.
CREATE POLICY "public_read" ON price_references
  FOR SELECT USING (true);

-- ── user_settings — budget / cost columns ─────────────────────────────────────
-- default_budget_php : spending target per session (NULL = no budget set)
-- budget_scope       : 'meal' (whole dish) or 'serving'
-- cost_mode          : 'extra'  → pantry items cost ₱0 (only what to buy)
--                      'full'   → all ingredients counted regardless of pantry
-- include_staples    : whether staples are priced into cost (default false)
-- stale_days         : after this many days, a user price is considered stale

ALTER TABLE user_settings
  ADD COLUMN IF NOT EXISTS default_budget_php numeric  CHECK (default_budget_php > 0),
  ADD COLUMN IF NOT EXISTS budget_scope       text     NOT NULL DEFAULT 'meal'
                                              CHECK (budget_scope IN ('meal', 'serving')),
  ADD COLUMN IF NOT EXISTS cost_mode          text     NOT NULL DEFAULT 'extra'
                                              CHECK (cost_mode IN ('extra', 'full')),
  ADD COLUMN IF NOT EXISTS include_staples    bool     NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS stale_days         int      NOT NULL DEFAULT 30
                                              CHECK (stale_days > 0);
