# CHEF: Filipino Regional Recipe App

Personal, single-user app (Quasar web + Capacitor mobile, Supabase backend).
Recipes are organized as **dish → regional/ethnic variant**. Core goal: _cook from what I have, and explore other regions' cooking._

> Estimates are rough (part-time ≈ 15 hrs/week, 1 dev-day ≈ 6 hrs, +20% buffer).
> Mermaid diagrams render in GitHub, VS Code (Markdown Preview Mermaid Support), and Obsidian.

---

## 1. Decisions

| Area         | Decision                                                                                 |
| ------------ | ---------------------------------------------------------------------------------------- |
| Frontend     | Quasar (Vue 3) for web, Capacitor for mobile                                             |
| Backend      | Supabase (Postgres, Auth, RLS), migrations kept in repo via Supabase CLI                 |
| Search       | Postgres full-text search + `pg_trgm` (typo-tolerant)                                    |
| Map          | Static simplified GeoJSON/TopoJSON in the app. DB stores associations only (no PostGIS)  |
| Locations    | PSGC codes in an `areas` table, province level for MVP, town level later                 |
| Groups       | Luzon ethnolinguistic groups in a parent/child tree, loaded by tier                      |
| Access       | One Supabase Auth user, RLS on every table, `anon` key only in the app                   |
| Offline      | Read-only offline (PWA cache) in Phase 4. No offline writes                              |
| Nutrition    | PhilFCT (DOST-FNRI) first, USDA FoodData Central as fallback. Always labeled "estimated" |
| Out of scope | History, vlogs, social sharing, multi-user, daily calorie tracking                       |

---

## 2. Roadmap

```mermaid
gantt
    title CHEF roadmap (part-time, ~15 hrs/week, adjust the start date)
    dateFormat YYYY-MM-DD
    axisFormat %b %Y

    section Phase 1: MVP (Must)
    Schema, Supabase, RLS, 30 seed recipes   :p1a, 2026-12-07, 4w
    Matcher, swaps, recipe page, variants     :p1b, after p1a, 8w
    Scaler, add/edit form, status labels      :p1c, after p1b, 3w

    section Phase 2: Core+ (Should)
    2A Smarter matching                       :p2a, after p1c, 6w
    2B Exploration and groups                 :p2b, after p2a, 6w
    2C Cooking, cookbook, nutrition           :p2c, after p2b, 10w

    section Phase 3: Extras (Could)
    Map, cook mode, grocery list, collections :p3, after p2c, 7w

    section Phase 4: Nice-to-have (Later)
    Offline, planner, cost, photo scan, voice :p4, after p3, 10w
```

| Phase           | Priority | Features | Dev-days | Part-time   | Full-time   |
| --------------- | -------- | -------- | -------- | ----------- | ----------- |
| 1. MVP          | Must     | 13       | 37       | wks 1-15    | ~7 wks      |
| 2. Core+        | Should   | 27       | 55       | wks 16-37   | ~11 wks     |
| 3. Extras       | Could    | 12       | 18       | wks 38-44   | ~4 wks      |
| 4. Nice-to-have | Later    | 7        | ~25      | wks 45-54   | ~5 wks      |
| **Total**       |          | **59**   | **~135** | **~54 wks** | **~27 wks** |

Recommendation: ship Phase 1 alone first (~3.5 months part-time), cook from it for a few weeks, then decide what in Phase 2 you actually miss.

---

## 3. Feature list

### Phase 1: MVP (Must)

Done when: pick ingredients, get ranked recipes from 30 seeded dishes, swap an item, scale servings, add your own recipe.

| ID  | Feature                                                |
| --- | ------------------------------------------------------ |
| F01 | Pantry matcher                                         |
| F02 | Cook now / Missing 1-2 / Needs a swap results          |
| F03 | Ingredient name matching (aliases, parent ingredients) |
| F04 | Assumed staples                                        |
| F05 | "Why it matched" card                                  |
| F06 | Search by name                                         |
| F07 | Dish with regional variants                            |
| F08 | Servings adjuster                                      |
| F09 | Ingredient swaps                                       |
| F10 | Swap-aware matching                                    |
| F11 | Add/edit/delete recipes                                |
| F12 | Recipe status label (draft, sourced, tested)           |
| F13 | Starter recipe set (30 recipes, 5-6 Tier A groups)     |

### Phase 2: Core+ (Should)

**2A. Smarter matching**

| ID  | Feature                                            |
| --- | -------------------------------------------------- |
| F14 | Pantry with quantities and expiry (use-it-up mode) |
| F15 | Rank by pantry usage, not just percentage          |
| F16 | Cuisine-aware swaps                                |
| F17 | "I have it" toggle per ingredient                  |
| F18 | Buy 1, unlock more                                 |
| F19 | Same ingredients, different culture                |

**2B. Exploration**

| ID  | Feature                                            |
| --- | -------------------------------------------------- |
| F20 | Filters (category, group, technique, flavor, time) |
| F21 | Group browse                                       |
| F22 | Try something new (groups you haven't cooked)      |
| F23 | Similar recipes                                    |
| F24 | Tier A/B/C group rollout                           |
| F25 | Approximate-region note                            |
| F26 | Signature ingredients per group                    |
| F27 | "Where to find it" notes                           |

**2C. Cooking, personal cookbook, nutrition**

| ID  | Feature                                                                            |
| --- | ---------------------------------------------------------------------------------- |
| F28 | Prep checklist                                                                     |
| F29 | Add missing to grocery list                                                        |
| F30 | Saved personal swaps                                                               |
| F31 | Favorites                                                                          |
| F32 | Notes (shown up front on next cook)                                                |
| F33 | Cooked log (date and rating)                                                       |
| F34 | Authenticity label (traditional, adapted, my version)                              |
| F35 | Source link                                                                        |
| F36 | JSON export/backup                                                                 |
| F37 | Import from link, text, or paste (saved as draft)                                  |
| F57 | Nutrition per serving: calories, protein, carbs, fat, sodium (labeled "estimated") |
| F58 | Nutrition filters ("under X kcal", "low sodium") and variant side-by-side compare  |
| F59 | Swap nutrition change ("swap adds ~40 kcal, -300 mg sodium per serving")           |

### Phase 3: Extras (Could)

| ID  | Feature                                                    |
| --- | ---------------------------------------------------------- |
| F38 | Province map (browse groups, dishes, variants)             |
| F39 | Cook mode (big text, screen on, timers)                    |
| F40 | Grocery list from selected recipes                         |
| F41 | Unit conversion                                            |
| F42 | Surprise me                                                |
| F43 | Allergy/diet filters (no-pork, vegetarian, halal-friendly) |
| F44 | Collections (Handaan, Merienda...)                         |
| F45 | Recent and meal-type filters                               |
| F46 | PDF/Markdown export                                        |
| F47 | Cultural context note (1-2 lines per variant)              |
| F48 | Budget/carinderia mode                                     |
| F49 | Cook-the-region progress                                   |

### Phase 4: Nice-to-have (Later)

| ID  | Feature                         |
| --- | ------------------------------- |
| F50 | Offline reading                 |
| F51 | Weekly meal planner             |
| F52 | Cost per serving (PHP)          |
| F53 | Map views (group, dish, cooked) |
| F54 | Daily pick                      |
| F55 | Photo scan of ingredients       |
| F56 | Voice add to pantry             |

---

## 4. Data model (ERD)

```mermaid
erDiagram
    areas {
        text psgc_code PK
        text name
        text level "region, province, city, municipality"
        text parent_code FK
    }
    groups {
        uuid id PK
        text name
        uuid parent_id FK
        int tier "A, B, C rollout"
    }
    group_areas {
        uuid group_id PK
        text area_code PK
        numeric share "0 to 1, nullable"
        bool is_primary
    }
    dishes {
        uuid id PK
        text name
        text category
        text description
    }
    variants {
        uuid id PK
        uuid dish_id FK
        uuid group_id FK
        text origin_area_code FK
        text title
        int base_servings
        int time_mins
        text technique
        text flavor_tags
        text status "draft, sourced, tested"
        text authenticity "traditional, adapted, mine"
        text source_url
        jsonb nutrition_override
    }
    ingredient_master {
        uuid id PK
        text name
        text aliases "array of local and English names"
        text category
        uuid parent_id FK
        bool is_staple
        numeric kcal_per_100g
        numeric protein_g
        numeric carbs_g
        numeric fat_g
        numeric sodium_mg
        numeric grams_per_unit
        numeric edible_pct
        text nutrient_source "PhilFCT, USDA, manual"
        text where_to_find
    }
    variant_ingredients {
        uuid id PK
        uuid variant_id FK
        uuid ingredient_id FK
        numeric qty "null means to taste"
        text unit
        text prep_note
        text section "marinade, sauce"
        text role "main, aromatic, seasoning, garnish"
        bool optional
        bool scalable
    }
    steps {
        uuid id PK
        uuid variant_id FK
        int step_order
        text body
    }
    substitutions {
        uuid id PK
        uuid ingredient_id FK
        uuid substitute_id FK
        numeric ratio
        text quality "exact, good, acceptable"
        text effect_note
        text context "dish or technique where it works"
    }
    pantry_items {
        uuid id PK
        uuid user_id
        uuid ingredient_id FK
        numeric qty
        text unit
        date expires_on
    }
    favorites {
        uuid user_id PK
        uuid variant_id PK
    }
    variant_notes {
        uuid id PK
        uuid user_id
        uuid variant_id FK
        text body
    }
    cooked_log {
        uuid id PK
        uuid user_id
        uuid variant_id FK
        date cooked_on
        int rating
        text note
    }
    saved_swaps {
        uuid user_id PK
        uuid ingredient_id PK
        uuid substitute_id FK
    }

    areas ||--o{ areas : "parent of"
    groups ||--o{ groups : "parent of"
    groups ||--o{ group_areas : "lives in"
    areas ||--o{ group_areas : "home of"
    dishes ||--o{ variants : "has"
    groups ||--o{ variants : "cooked by"
    areas ||--o{ variants : "origin"
    variants ||--o{ variant_ingredients : "uses"
    ingredient_master ||--o{ variant_ingredients : "used in"
    variants ||--o{ steps : "has"
    ingredient_master ||--o{ substitutions : "original"
    ingredient_master ||--o{ substitutions : "replacement"
    ingredient_master ||--o{ pantry_items : "stocked"
    variants ||--o{ favorites : "saved"
    variants ||--o{ variant_notes : "noted"
    variants ||--o{ cooked_log : "cooked"
    ingredient_master ||--o{ saved_swaps : "swapped"
```

**Reference tables:** `areas`, `groups`, `group_areas`, `dishes`, `variants`, `ingredient_master`, `variant_ingredients`, `steps`, `substitutions`.
**Personal tables (filtered by `user_id` via RLS):** `pantry_items`, `favorites`, `variant_notes`, `cooked_log`, `saved_swaps`.

**Rollup rule:** a variant's `origin_area_code` can be at any PSGC level. A municipality code counts for its province and region.

---

## 5. Pantry matcher logic (F01-F05, F10, F15)

```mermaid
flowchart TD
    A["Pick ingredients you have"] --> B["Normalize names via aliases<br/>patatas = papas = potato"]
    B --> C["Expand to parent ingredients<br/>chicken thigh counts as chicken"]
    C --> D{"Staples toggle on?"}
    D -- yes --> E["Add staples to pantry<br/>salt, oil, water, rice, garlic,<br/>onion, soy sauce, vinegar, pepper"]
    D -- no --> F["Use pantry as selected"]
    E --> G["For each variant, compare<br/>ingredients to pantry<br/>(optional items ignored)"]
    F --> G
    G --> H{"Missing item has a<br/>swap in pantry?"}
    H -- yes --> I["Count as swap match<br/>(about 70% weight, labeled)"]
    H -- no --> J["Count as missing"]
    I --> K["Score by weighted coverage<br/>main 3, aromatic 2,<br/>seasoning 1, garnish 0.5"]
    J --> K
    K --> L["Rank: fewest missing main items,<br/>then score, then pantry usage,<br/>then cooked history"]
    L --> M["Results:<br/>Cook now / Missing 1-2 / Needs a swap"]
    M --> N["Each card says why:<br/>Have 5/6 main, missing sayote (swap: potato)"]
```

Implementation: a Postgres function `match_variants(pantry_ids, staples_on, max_missing)` so ranking runs in one database call.

---

## 6. Feature dependencies

```mermaid
flowchart LR
    F03["F03 Ingredient matching"] --> F01["F01 Pantry matcher"]
    F03 --> F14["F14 Pantry + expiry"]
    F03 --> F37["F37 Import by link/paste"]
    F03 --> F57["F57 Nutrition per serving"]
    F07["F07 Variants"] --> F01
    F09["F09 Swaps"] --> F10["F10 Swap-aware matching"]
    F10 --> F16["F16 Cuisine-aware swaps"]
    F09 --> F59["F59 Swap nutrition change"]
    F57 --> F58["F58 Nutrition filters and compare"]
    F57 --> F59
    F08["F08 Servings adjuster"] --> F28["F28 Prep checklist"]
    F28 --> F29["F29 Add missing to grocery list"]
    F29 --> F40["F40 Grocery list"]
    F33["F33 Cooked log"] --> F22["F22 Try something new"]
    F33 --> F49["F49 Cook-the-region progress"]
    F24["F24 Group rollout"] --> F38["F38 Province map"]
    F38 --> F53["F53 Map views"]
```

Build notes:

- Ingredient aliases (F03) are the foundation. Get them right before Phase 2.
- Start ingredient nutrition data entry during Phase 1 seeding, so each ingredient is mapped once.
- F55 to F56 are last: weakest accuracy for Filipino ingredients.

---

## 7. Business rules

- Salt, oil, water, rice, garlic, onion, soy sauce, vinegar, and pepper are assumed available by default (toggleable).
- A swap counts as a match but is always labeled, never hidden.
- Every recipe shows a status label (draft, sourced, tested). AI-drafted content is never marked as verified.
- Regional attribution is approximate where cultures overlap, and says so.
- Nutrition values are estimates. Show "partial" when any ingredient is unmapped, and allow a manual override.
- Imported recipes are saved as `draft`, with the source link kept and the text rewritten in your own words.
- Scaling: salt, spices, cook time, and pot size do not scale linearly, so show a warning.
- Swap first, then scale.

### Luzon group rollout

| Tier               | Groups                                                                          | Target recipes each                        |
| ------------------ | ------------------------------------------------------------------------------- | ------------------------------------------ |
| **A (load first)** | Tagalog, Kapampangan, Ilocano, Pangasinense, Bikolano, Ivatan, Kankanaey/Ibaloi | ~5                                         |
| **B**              | Ibanag, Sambal, Ifugao, Kalinga, Bontoc, Cuyonon and others                     | 1-3                                        |
| **C**              | Indigenous groups with sparse documentation                                     | Only from reliable sources, never invented |

MIMAROPA groups are deferred.

---

## 8. Risks

| Risk                                                 | Mitigation                                                                  |
| ---------------------------------------------------- | --------------------------------------------------------------------------- |
| Content volume ("empty app")                         | Start with 30 recipes, add as you cook. Budget extra days if you want 100+  |
| Ingredient matching complexity                       | Build aliases and parent ingredients first. Test with the adobo ×3 variants |
| Nutrition data entry (~120 ingredients, ~10-20 hrs)  | Map during seeding. Check PhilFCT reuse terms with FNRI                     |
| Sodium accuracy (patis, bagoong, toyo vary by brand) | Show approximate or ranged                                                  |
| Supabase offline is online-first                     | Read-only PWA cache in Phase 4                                              |
| Free-tier limits and project pausing                 | Regular JSON export (F36). Check current Supabase terms                     |
| Regional attribution disputes                        | Approximate-region note (F25), editable mappings                            |
| Part-time schedule slips                             | Treat the part-time timeline as best case                                   |

---

## 9. Phase 1 user stories and acceptance criteria

Format: each story has a one-line statement, then yes/no checks. A story is done when all its checks pass. Numbers marked _(default)_ are starting values you can change.

**Phase 1 done when:** F01 to F13 pass, the adobo ×3 fixture returns correct results for the sample pantries below, and you can add your own recipe and cook from it.

**Sample pantries for testing:**

- A: chicken, potato, tomato, garlic, onion
- B: pork, vinegar, soy sauce, garlic, peppercorn
- C: only rice and egg

### F01 Pantry matcher

**Story:** As a home cook, I want to pick the ingredients I have, so that I can see which dishes I can cook now.

1. Given I type 2+ letters, when the search runs, then ingredient suggestions appear, in Tagalog or English.
2. Given I select an ingredient, then it shows as a removable chip.
3. Given nothing is selected, then "Find recipes" is disabled.
4. Given at least one ingredient is selected, when I tap "Find recipes", then results come from one `match_variants` call.
5. Given no recipe matches, then I see "No matches. Try adding an ingredient."

### F02 Cook now / Missing 1-2 / Needs a swap

**Story:** As a home cook, I want results split by how cookable they are, so that I know what to cook tonight and what needs a shopping trip.

1. Results show three sections: **Cook now** (0 missing), **Missing 1-2**, **Needs a swap** (cookable only if swaps are used).
2. Optional ingredients and staples (when staples are on) never count as missing.
3. Empty sections are hidden.
4. Within a section, order by fewest missing main ingredients, then score.
5. Max missing is adjustable, default 2 _(default)_.
6. Each card shows dish, variant title, and group.

### F03 Ingredient name matching

**Story:** As a home cook, I want different names for one ingredient to be understood, so that I don't have to guess what the app calls it.

1. "patatas", "papas", and "potato" resolve to the same ingredient.
2. Search ignores case and accents and tolerates a 1-character typo.
3. Selecting a parent (chicken) matches variants that use a child (chicken thigh), and the reverse.
4. An alias belongs to exactly one ingredient. A duplicate alias is rejected by a database constraint.
5. Text with no match shows "Not found" instead of silently returning nothing.

### F04 Assumed staples

**Story:** As a home cook, I want common staples assumed, so that salt and oil don't clutter the missing list.

1. The staples toggle is on by default.
2. Default staples: salt, oil, water, rice, garlic, onion, soy sauce, vinegar, pepper.
3. When on, staples never count as missing. When off, they do.
4. The staples list is editable in settings and persists after reload.
5. Staples never appear in a card's "missing" list while the toggle is on.

### F05 "Why it matched" card

**Story:** As a home cook, I want to see why a recipe matched, so that I can trust the ranking.

1. The card shows "Have X of Y main ingredients".
2. Missing items are listed by name.
3. A missing item with a swap in my pantry shows "swap: [item]".
4. Optional ingredients are excluded from the counts.
5. Tapping the card opens the variant's recipe page.

### F06 Search by name

**Story:** As a home cook, I want to search by dish, variant, or ingredient, so that I can find a recipe quickly.

1. "kare" finds Kare-kare.
2. "karekare" and "kare-kare" return the same result.
3. Searching an ingredient name returns variants that use it.
4. Results are labeled as dish or variant.
5. No results shows a helpful empty message.

### F07 Dish with regional variants

**Story:** As a home cook, I want one dish with several regional versions, so that I can compare how each group cooks it.

1. The dish page lists its variants as tabs or chips labeled by group.
2. Switching variant updates ingredients, steps, time, and servings without a page reload.
3. The default variant is the last one I cooked, otherwise the first Tier A group.
4. Each variant shows its group and origin area.
5. A dish with one variant hides the switcher.

### F08 Servings adjuster

**Story:** As a home cook, I want to change servings and have amounts recalculated, so that I don't do the math.

1. Scalable ingredients are multiplied by target servings ÷ base servings.
2. Amounts round to cooking fractions (¼, ⅓, ½, ⅔, ¾), and units convert when sensible (16 tbsp shows as 1 cup).
3. "To taste" ingredients (no quantity) stay unchanged.
4. Non-scalable ingredients stay unchanged.
5. Salt, spices, and cook time show a "may not scale linearly" note when the multiplier is outside 0.5× to 2× _(default)_.
6. The stepper minimum is 1, and servings reset to base when I reopen the recipe.

### F09 Ingredient swaps

**Story:** As a home cook, I want to replace an ingredient I'm missing, so that I can still cook the dish.

1. An ingredient that has swaps shows a swap icon.
2. The swap sheet lists options with ratio, quality (exact, good, acceptable), and effect note.
3. Choosing a swap replaces the ingredient, adjusts the quantity by the ratio, and marks it "swapped" with the original still visible.
4. Swap is applied before scaling.
5. Undo restores the original.

### F10 Swap-aware matching

**Story:** As a home cook, I want a missing item to count as covered if I have a good replacement, so that I see more cookable dishes.

1. A missing item with a swap available in my pantry counts as a swap match.
2. A swap match scores at about 70% of the original item _(default)_.
3. The card labels it "swap" and never hides it.
4. The recipe moves from Missing 1-2 into **Needs a swap**.
5. Swap quality is visible on the card.

### F11 Add/edit/delete recipes

**Story:** As a home cook, I want to enter and edit my own recipes, so that the app grows as I cook.

1. The form covers dish, group, variant title, base servings, time, and status (default draft).
2. Ingredient rows take quantity, unit, prep note, section, role, and optional, using the ingredient master list for names.
3. Steps can be added and reordered.
4. Delete asks for confirmation.
5. Validation: at least 1 ingredient, at least 1 step, base servings at least 1.
6. Only the logged-in owner can write (enforced by RLS).

### F12 Recipe status label

**Story:** As a home cook, I want every recipe labeled draft, sourced, or tested, so that I know how much to trust it.

1. The status badge shows on every card and recipe page.
2. New recipes default to draft.
3. "Sourced" requires a source URL or source note.
4. Only I can change a status.
5. Draft recipes look visibly different from tested ones.

### F13 Starter recipe set

**Story:** As a home cook, I want about 30 recipes ready at launch, so that the app isn't empty.

1. 30 variants across 5 to 6 Tier A groups, at least 3 per group.
2. Each recipe has ingredients with roles, steps, servings, time, status, and a source.
3. Adobo ×3 (Tagalog, Kapampangan, Ilocano) exists as the test fixture.
4. The seed loads from JSON with one command and is safe to rerun (no duplicates).
5. No recipe text is copied verbatim. Source links are kept and wording is original.

---

## 10. Next steps

1. Create `CLAUDE.md` at the repo root and this file at `docs/CHEF-PLAN.md`.
2. Session 1 (plan mode): scaffold Quasar, then write the first SQL migration from the ERD. Review it before applying.
3. Session 2: seed data (Tier A groups, PSGC provinces, adobo ×3), then F03 and F01 with tests first.
4. Continue one story at a time in Phase 1 order, then cook from it for a few weeks before starting Phase 2.
