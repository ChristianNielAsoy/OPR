# CHEF: Architecture Decisions

This file logs every deviation from the original `CHEF-PLAN.md` or `CLAUDE.md` spec,
so future sessions have a record of what changed and why.

---

## D01 — `ingredient_aliases` table instead of array column

**Date:** 2026-12-01  
**Affects:** F03.4, `ingredient_master` ERD entry

**What the plan said:**  
`ingredient_master` should have an `aliases text` column (implied array of local and English names).

**What was built:**  
A separate `ingredient_aliases` table:

```sql
CREATE TABLE ingredient_aliases (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ingredient_id uuid NOT NULL REFERENCES ingredient_master (id) ON DELETE CASCADE,
  alias         text NOT NULL,
  UNIQUE (alias)
);
```

**Why:**  
F03.4 requires that "an alias belongs to exactly one ingredient" and that "a duplicate alias is rejected by a database constraint." A `text[]` column on `ingredient_master` cannot enforce uniqueness across rows — the same alias string could appear in multiple rows' arrays. The normalized table with `UNIQUE (alias)` enforces this invariant at the database level without application-layer checks.

**Trade-offs:**

- Alias lookups require a join instead of an array containment check (`@>`).
- The trigram index on `ingredient_aliases.alias` works the same as it would on the array column.
- Seed data must insert aliases as separate rows.

---

## D02 — RLS: `auth.role() = 'authenticated'` for reference table writes

**Date:** 2026-12-01  
**Affects:** All reference tables (areas, groups, dishes, variants, etc.)

**What was built:**  
Reference table write policies use `auth.role() = 'authenticated'` (Option A).

**Why:**  
This is a personal, single-owner app. Only one Supabase Auth account will ever be created. Any authenticated user is effectively the owner. No UUID needs to be hardcoded or looked up.

**Future upgrade path:**  
If a stricter policy is ever needed, upgrade to Option B:

```sql
-- Run once after first sign-in (outside migrations):
ALTER DATABASE postgres SET "app.owner_uid" = '<your-auth-uid>';
-- Then update each write policy to:
-- USING (auth.uid()::text = current_setting('app.owner_uid', true))
```

---

## D03 — `flavor_tags` stored as `text[]`

**Date:** 2026-12-01  
**Affects:** `variants.flavor_tags`

**What the plan said:**  
`text flavor_tags` (ambiguous — could be a delimited string or an array).

**What was built:**  
`text[]` (Postgres native array). Queried with the `&&` (overlaps) operator for multi-tag filtering.

**Why:**  
An array column is the natural Postgres type for a bag of tags. It avoids manual splitting/joining and is supported by GIN indexes for efficient containment queries.

---

## D04 — `groups.tier` stored as `int` (1, 2, 3)

**Date:** 2026-12-01  
**Affects:** `groups.tier`

**What the plan said:**  
`int tier "A, B, C rollout"` — the ERD type is int but the comment uses letter labels.

**What was built:**  
`int NOT NULL CHECK (tier IN (1, 2, 3))`, where 1 = Tier A, 2 = Tier B, 3 = Tier C.

**Why:**  
Integer tiers allow `ORDER BY tier` to work naturally. Application code maps 1→A, 2→B, 3→C for display.

---

## D05 — Linter: ESLint + Prettier (not oxlint)

**Date:** 2026-12-01  
**Affects:** DX toolchain

**What the plan said:**  
CLAUDE.md says `npm run lint`.

**What was built:**  
The `chef/` scaffold was generated with ESLint + Prettier (Quasar CLI default). The existing config was kept rather than replaced with oxlint, since ESLint has better Vue + TypeScript plugin support at this stage.

---

## D06 — `saved_swaps.substitute_id` references `ingredient_master`, not `substitutions`

**Date:** 2026-12-01  
**Affects:** `saved_swaps` table

**What the plan said:**  
ERD shows `substitute_id FK` without specifying the target table.

**What was built:**  
Both `ingredient_id` and `substitute_id` reference `ingredient_master (id)`. This lets the user save a preferred ingredient as a substitute even if no formal `substitutions` row exists for that pair.

**Trade-off:**  
No database-level enforcement that the saved swap is a "valid" substitution pair. Application logic is responsible for surfacing only valid options when the user picks a swap.
