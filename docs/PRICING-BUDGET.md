# CHEF: Price Tracking and Budget Picker

Feature spec for ingredient prices, cost per serving, and "I have ₱150, what can I cook?". Read together with `docs/CHEF-PLAN.md` and `docs/DATA-SOURCES.md`.

Numbers marked _(default)_ are starting values you can change. Prices and sources were researched 2026-12-08 and need re-checking before import.

---

## 1. Scope

| ID             | Feature                                             | Phase |
| -------------- | --------------------------------------------------- | ----- |
| F60            | Ingredient price log (your own prices)              | 2C    |
| F52            | Cost per serving (promoted from Phase 4)            | 2C    |
| F63            | Budget filter ("under ₱X") on matcher and browse    | 2C    |
| F65            | Cheapest swap suggestions ("swap X for Y, save ₱Z") | 2C    |
| F61            | Reference price import (DA, PSA)                    | 3     |
| F62            | Price history and stale-price flags                 | 3     |
| F64            | Budget picker (enter budget, get dishes that fit)   | 3     |
| F66            | Shopping list total vs budget                       | 3     |
| F18 (enhanced) | "Buy 1, unlock more" now shows the cost             | 2A    |
| F51 (enhanced) | Weekly meal planner with a weekly budget            | 4     |

Out of scope: store price comparison, price alerts, scraping supermarket sites, receipt scanning, spending tracker over time.

---

## 2. How it works

### Price resolution (per ingredient)

1. Your latest price, 30 days old or less _(default)_
2. Your older price, shown with a "stale" flag
3. Reference price (DA or PSA), shown as "NCR reference"
4. No price: the recipe is marked "partial"

Your own price always overrides a reference price.

### Cost calculation

- Normalize every price to a base unit: per kg, per L, or per piece.
- Convert recipe quantities with `grams_per_unit` (cups, tbsp, cloves, pieces), the same field used for nutrition.
- Cost = quantity in grams ÷ 1000 × price per kg (or the L or piece equivalent).
- **Edible portion:** recipe quantities are treated as _as-purchased_ unless a row is flagged `edible_basis`. Apply `edible_pct` only to flagged rows, so bangus is not double counted. _(default, confirm when you enter your first recipes)_
- Recompute after a swap, and scale by servings (swap first, then scale).
- Show every cost as **estimated**, with price source and date.

### Cost modes

| Mode           | Meaning                                                      |
| -------------- | ------------------------------------------------------------ |
| **Extra cost** | Pantry items cost ₱0, so you see what you would spend today  |
| **Full cost**  | Everything counts, so you see what the dish costs in general |

Staples (salt, oil, water, rice, garlic, onion, soy sauce, vinegar, pepper) are excluded by default and labeled "excl. staples". A toggle includes them when they have a price.

---

## 3. Budget picker logic (F64)

```mermaid
flowchart TD
    A["Enter budget, servings,<br/>cost mode, optional pantry"] --> B["Scope: total for the meal<br/>or per serving"]
    B --> C["For each variant: resolve prices,<br/>convert units, scale to servings"]
    C --> D{"Pantry item<br/>and extra-cost mode?"}
    D -- yes --> E["Item costs 0"]
    D -- no --> F["Item costs quantity x price"]
    E --> G["Sum variant cost"]
    F --> G
    G --> H{"Cost vs budget"}
    H -- "within budget" --> I["Within budget"]
    H -- "up to 20% over" --> J["Slightly over<br/>show cheaper swap (F65)"]
    H -- "more than 20% over" --> K["Over budget<br/>hidden by default"]
    I --> L["Rank: cookable now, pantry match,<br/>groups not yet cooked"]
    J --> L
    L --> M["Cards show what to buy,<br/>price per item, partial flag,<br/>price source and date"]
```

Budget input options:

- **Single amount** (for example ₱150), or a **range** (for example ₱150 to ₱250) so "150+" also surfaces better dishes.
- **Scope:** total for the meal _(default)_ or per serving.
- **Sort:** "Cheapest first" or "Best value" (most dish for the money).
- **Period:** meal now. Day and week budgets come with the meal planner in Phase 4.

---

## 4. Data model additions

```mermaid
erDiagram
    ingredient_master {
        uuid id PK
        text base_unit "kg, L, pc"
        numeric grams_per_unit
        numeric edible_pct
        bool is_staple
    }
    ingredient_prices {
        uuid id PK
        uuid user_id
        uuid ingredient_id FK
        numeric price_php
        numeric pack_qty
        text pack_unit
        numeric price_per_base "normalized"
        text store
        text source "manual"
        date observed_on
    }
    price_references {
        uuid id PK
        uuid ingredient_id FK
        numeric price_per_base
        text region_code "PSGC, for example NCR"
        date week_start
        text source "DA, PSA"
        text source_url
    }
    user_settings {
        uuid user_id PK
        numeric default_budget_php
        text budget_scope "meal or serving"
        text cost_mode "extra or full"
        bool include_staples
        int stale_days
    }
    ingredient_master ||--o{ ingredient_prices : "priced"
    ingredient_master ||--o{ price_references : "reference"
```

- `ingredient_prices` and `user_settings` are personal tables (RLS by `user_id`). `price_references` is a reference table.
- Add `edible_basis` (bool) to `variant_ingredients`.
- A Postgres function `recommend_by_budget(budget, scope, servings, cost_mode, pantry_ids)` extends `match_variants`, so ranking stays in the database.

---

## 5. User stories and acceptance criteria

### F60 Ingredient price log

**Story:** As a home cook, I want to log what I paid for an ingredient, so that costs reflect my real prices.

1. I can enter price, quantity, unit, store (optional), and date (defaults to today).
2. The price is normalized to the ingredient's base unit and shown ("₱120 per kg").
3. From the grocery list, checking off an item opens a one-tap price entry.
4. Editing or deleting an entry updates every cost that uses it.
5. Entries are visible only to me (RLS).

### F52 Cost per serving

**Story:** As a home cook, I want to see what a dish costs per serving, so that I can pick affordable meals.

1. Each variant shows an estimated cost per serving and a total.
2. Cost updates when servings change and after a swap.
3. Extra-cost and full-cost modes both work, and the mode is visible on screen.
4. Staples are excluded by default, with a toggle.
5. Any unpriced ingredient shows "partial" and lists the missing prices.
6. The price source and date are shown on tap.

### F63 Budget filter

**Story:** As a home cook, I want to filter results by budget, so that I only see dishes I can afford.

1. Matcher and browse screens have a budget field (total or per serving).
2. Only variants at or under the budget appear. Partial-estimate dishes are labeled and sorted last.
3. Clearing the field restores all results.
4. The last budget is remembered.

### F65 Cheapest swap

**Story:** As a home cook, I want to see a cheaper replacement, so that I can fit a dish into my budget.

1. A dish slightly over budget shows the swap that saves the most ("swap pork for chicken: saves ₱X").
2. Only swaps from the substitution table appear, with their quality label (exact, good, acceptable).
3. Applying the swap updates the cost and flavor note, and can be undone.
4. If no swap brings it under budget, the card says so.

### F61 Reference price import

**Story:** As a home cook, I want fallback prices when I have none, so that costs are never blank.

1. An import script loads weekly reference prices into `price_references` with source, URL, and week.
2. Commodity names map to `ingredient_master` through a reviewed mapping file (for example "Garlic (Native)" vs "Garlic (Imported)").
3. Unmapped rows are listed in a report, not silently dropped.
4. Reference prices are always labeled "NCR reference" and lose to my own prices.
5. The import is safe to rerun.

### F62 Price history and stale flags

**Story:** As a home cook, I want to see how an ingredient's price changed, so that I know when my numbers are old.

1. An ingredient page shows my price entries over time.
2. A price older than the stale limit (30 days _(default)_) shows a "stale" flag in costs.
3. The stale limit is editable in settings.

### F64 Budget picker

**Story:** As a home cook, I want to enter a budget and get dishes that fit, so that I can decide what to cook and buy.

1. I enter a budget (single amount or range), servings, and cost mode.
2. Results are grouped as Within budget and Slightly over (up to 20% _(default)_). Over-budget results are hidden by default.
3. Ranking is cookable now, then pantry match, then groups not yet cooked. Sort can switch to cheapest first or best value.
4. Each card lists what to buy with a price per item.
5. A dish with unpriced ingredients shows "partial estimate".
6. No match shows the closest option and how much more budget it needs.

### F66 Shopping list total

**Story:** As a home cook, I want the list total against my budget, so that I do not overspend at the market.

1. The grocery list shows an estimated total using the price rules above.
2. The total is compared to the budget, and items that push it over are highlighted.
3. Unpriced items are counted separately ("3 items unpriced").

---

## 6. Price sources

| Source                                | What it offers                                                                                                                                                                                           | Caveats                                                                                                                                                                                                         |
| ------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **DA Bantay Presyo weekly PDFs**      | Weekly average retail prices of selected agri-fishery commodities in NCR markets (29 markets). Includes onion, garlic, ginger, calamansi, potato, chayote, fish, pork, chicken, eggs, sugar, cooking oil | PDF only as far as found. Parsing is brittle. NCR only. Did not see vinegar, soy sauce, patis, or bagoong. A DA regional site says its content is public domain unless stated, so confirm for the national PDFs |
| **PSA OpenStat retail prices**        | Monthly retail price tables by category (root crops, condiments, meat, poultry, fish), with file-format output                                                                                           | Monthly. Based on the CPI retail price survey. The old series was discontinued in February 2021, so use the 2018-based tables                                                                                   |
| **WFP Philippines food prices (HDX)** | CSV sourced from the Bureau of Agricultural Statistics                                                                                                                                                   | Copy seen was last modified July 2024. License not checked                                                                                                                                                      |
| **Your own log (F60)**                | Prices where you actually shop                                                                                                                                                                           | Most accurate. Requires entering them                                                                                                                                                                           |

Reference data is Metro Manila or national, so it can be off for Pampanga. Treat it as a fallback only.

---

## 7. Timeline

Same assumptions as the plan: about 15 hrs/week part-time, 1 dev-day is about 6 hrs, 20% buffer. Rough estimates.

| Part                          | Features                           | Dev-days | Phase |
| ----------------------------- | ---------------------------------- | -------- | ----- |
| Manual prices and cost        | F60 (3), F52 (5), F63 (2), F65 (2) | 12       | 2C    |
| Reference prices and the rest | F61 (5), F62 (2), F64 (4), F66 (3) | 14       | 3     |

F52 was already in Phase 4 (~4 days). F67 and F68 add ~5 more days to Phase 2C. Net increase from the original plan: about 27 dev-days.

| Phase           | Features | Dev-days | Part-time   | Full-time   |
| --------------- | -------- | -------- | ----------- | ----------- |
| 1. MVP          | 14       | 39       | wks 1–16    | ~8 wks      |
| 2. Core+        | 32       | 70       | wks 17–44   | ~14 wks     |
| 3. Extras       | 16       | 32       | wks 45–57   | ~7 wks      |
| 4. Nice-to-have | 6        | ~21      | wks 58–66   | ~4 wks      |
| **Total**       | **68**   | **~162** | **~66 wks** | **~33 wks** |

Recommendation: build the manual tier first (F60, F52, F63, F65), cook with it for a few weeks, then decide whether the reference import (F61) is worth the parsing effort.

---

## 8. Risks

| Risk                                                                      | Mitigation                                                                     |
| ------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| Unit conversion ("3 cloves" to grams to ₱)                                | Reuse `grams_per_unit` from the nutrition work. Enter both in the same pass    |
| Name mapping between DA/PSA commodities and `ingredient_master`           | Reviewed mapping file and an unmapped-rows report                              |
| Brand-based items (patis, bagoong, toyo, vinegar) have no reference price | Rely on your own log. Show "partial"                                           |
| Prices drift weekly                                                       | Stale flags, and your own log overrides reference                              |
| Edible portion double counting                                            | `edible_basis` flag, default as-purchased                                      |
| PDF layout changes break the DA import                                    | Prefer PSA CSV where possible. Keep the importer's mapping and parser separate |
| False precision                                                           | Always label "estimated" with source and date                                  |

---

## 9. Open decisions

1. **Budget scope:** total for the meal _(default)_ or per serving. Both are supported, but one is the default.
2. **"150+":** single amount or range. The picker supports ranges.
3. **Default sort:** cheapest first or best value.
4. **Edible portion rule:** as-purchased by default. Confirm after entering the first recipes.
5. **Staples in cost:** excluded by default.
6. **Is the reference import worth it** (F61), or is your own price log enough?
