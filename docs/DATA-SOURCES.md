# CHEF: Data Sources

Where to populate the database from. Place at `docs/DATA-SOURCES.md`. Read together with `docs/CHEF-PLAN.md`.

Research date: 2026-12-07. Re-check licenses and links before bulk import. Items marked **(unverified)** were not confirmed.

---

## 1. Rules for importing

1. **Never generate PSGC codes from memory.** Load them from a real file.
2. Every imported row gets `status = draft` (recipes) and a `source_url`. Promote to `sourced` only after checking against the source, and to `tested` only after you cook it.
3. Recipe text is rewritten in your own words. Keep ingredients, quantities, and the basic method as facts. Never copy prose or photos from copyrighted sources.
4. CC BY-SA sources (Wikipedia, Wikibooks, Wiktionary) need attribution. Keep a `source_url` and a license note per row. Share-alike matters if you ever publish the database.
5. Keep loaders idempotent: rerunning a seed must not create duplicates.
6. Nutrition stays labeled "estimated". Store `nutrient_source` per ingredient (`PhilFCT`, `USDA`, `manual`).
7. Not legal advice. When unsure about reuse, keep it personal-use only or ask the owner.

---

## 2. Sources by schema table

### `areas` (PSGC codes)

| Source                                                                     | License / access                                  | Notes                                                                        |
| -------------------------------------------------------------------------- | ------------------------------------------------- | ---------------------------------------------------------------------------- |
| PSA official PSGC release (psa.gov.ph/classification/psgc)                 | Official government data                          | **Primary.** Download the latest publication file and give it to Claude Code |
| CRAN package `psgc`                                                        | MIT. About 42,046 areas, releases through Q1 2026 | Good cross-check or CSV export route                                         |
| Older community repos (jgngo/psgc-data, bkintanar/psgc-api, xemasiv/psgc2) | MIT or unstated                                   | **Stale.** jgngo has only 81 provinces. Avoid                                |

Province level only for the MVP. Keep `parent_code` so towns can be added later.

### Map shapes (static asset, not in the database)

| Source                                 | License / access                                      | Notes                                                                    |
| -------------------------------------- | ----------------------------------------------------- | ------------------------------------------------------------------------ |
| faeldon/philippines-json-maps (GitHub) | MIT. GeoJSON and TopoJSON, high/medium/low resolution | PSGC as of 31 Dec 2023. Use low-resolution TopoJSON for the province map |
| altcoder/philippines-psgc-shapefiles   | Source shapefiles for the above                       | Only if you need to regenerate                                           |

**Check:** diff the PSGC codes in the map files against the latest PSGC release. Boundaries and codes change.

### `dishes` (name skeleton)

| Source                                | License / access                                 | Notes                                                                                                                       |
| ------------------------------------- | ------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------- |
| Wikipedia "List of Philippine dishes" | CC BY-SA. Table: name, region, type, description | Use for dish names and rough origin. Regions are coarse ("Visayas", "Nationwide"). Import as `draft`                        |
| Wikipedia dish pages                  | CC BY-SA                                         | Often describe regional versions (for example Paklay in Visayas vs Mindanao). Use as leads to verify, not as final variants |

### `groups` and `group_areas`

No ready dataset found. Build by hand from Wikipedia ethnolinguistic group pages and PSA census mother-tongue tables **(not searched)**. Keep it editable data. Load Tier A groups first.

### `ingredient_master` (nutrition)

| Source                                              | License / access                                                                          | Notes                                                                                                                                                                                             |
| --------------------------------------------------- | ----------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| PhilFCT, DOST-FNRI (i.fnri.dost.gov.ph/fct/library) | Free online. About 1,600 foods. **No terms, download, or API stated**                     | Best Filipino data: per 100 g, edible portion, local names. **Email FNRI (philfct@fnri.dost.gov.ph) about reuse before bulk-copying.** Until then, enter values by hand for your seed ingredients |
| USDA FoodData Central                               | CC0 (public domain). Free API key, default 1,000 requests/hour/IP. CSV and JSON downloads | Fallback for anything PhilFCT lacks                                                                                                                                                               |
| Open Food Facts                                     | ODbL (derived data must be shared). Free API                                              | Optional, for packaged goods (patis, bagoong, toyo brands) and sodium ranges. Mind share-alike                                                                                                    |

Fields to fill per ingredient: `kcal_per_100g`, `protein_g`, `carbs_g`, `fat_g`, `sodium_mg`, `grams_per_unit`, `edible_pct`, `nutrient_source`.

### `ingredient_aliases`

| Source                                                    | License / access                              | Notes                                                                  |
| --------------------------------------------------------- | --------------------------------------------- | ---------------------------------------------------------------------- |
| kaikki.org Tagalog dictionary (Wiktionary extract, JSONL) | Wiktionary is CC BY-SA **(not re-confirmed)** | First pass for Tagalog/English names                                   |
| PhilFCT "alternate/common names" field                    | See PhilFCT note above                        | Good second source (kamote, bangus, hito...)                           |
| Your own list                                             | n/a                                           | Regional names (Ilocano, Kapampangan, Bikol) will mostly come from you |

Each alias belongs to exactly one ingredient (database constraint).

### Recipes (`variants`, `variant_ingredients`, `steps`)

| Source                                                               | License / access                                                                                | Notes                                                                                                                                                            |
| -------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Your own and family recipes                                          | Yours                                                                                           | Best quality. Mark `tested` once cooked                                                                                                                          |
| Wikibooks Cookbook, Filipino recipes                                 | CC BY-SA                                                                                        | Import as `sourced` with attribution. Count not checked                                                                                                          |
| _The Manila Cook Book_ (1919), Internet Archive (`cu31924059639215`) | Published 1919. Page states no rights. Likely US public domain, **Philippine rules unverified** | Full text, PDF, and EPUB available. Expect American/Spanish-era dishes with weak regional labeling                                                               |
| Internet Archive "Cooking, Philippine" collection                    | Mixed. Only the oldest works are likely public domain                                           | Browse: `archive.org/search?query=subject%3A%22Cooking%2C%20Philippine%22`. Books from about 1949 to 1975 may still be under copyright, so use as reference only |
| _La Cocina Filipina_ (1913), _Kusinang Tagalog_ (1916)               | Old enough to likely be public domain **(unverified)**                                          | First published cookbook, and a Tagalog cookbook reported as digitized in April 2026. No confirmed download link found                                           |
| National Library of the Philippines cuisine bibliography (PDF)       | Reading list                                                                                    | Use to find more titles. Not a data source itself                                                                                                                |

### Photos (optional)

Wikimedia Commons "Wiki Loves Food 2024 in the Philippines" has CC BY-SA 4.0 photos. Keep the photographer credit.

---

## 3. Test-only or skip

| Item                                                                         | Why                                                                                                           |
| ---------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| Hugging Face `jomarie04/Filipino_Recipes_Dataset`                            | Apache-2.0 tag and a `region_origin` column, but no provenance. Good for testing the matcher, not for content |
| Hugging Face `joackimagno/FILIPINO_RECIPES_*` (1K, 2K, 2K_V2)                | No license or source stated, likely scraped. Test data only                                                   |
| Kaggle "What's Cooking" Filipino subset                                      | Ingredient lists only. License not checked. Useful for ingredient co-occurrence checks                        |
| Scribd and ebook copies of modern cookbooks                                  | Rights unclear. Do not ingest                                                                                 |
| Commercial cookbooks (for example _Filipino Cookbook: 85 Homestyle Recipes_) | Copyrighted. Reference only                                                                                   |
| Scraping recipe sites                                                        | Copyright and terms-of-service risk                                                                           |

---

## 4. Known gaps

1. **Variants by group** (Kapampangan vs Ilocano adobo): no dataset. Source from your cooking, family, trusted books, and Wikipedia leads.
2. **Group-to-province mapping:** build by hand and keep it editable.
3. **Nutrition for regional ingredients** (labuyo, alugbati and similar): may be missing from every database. Show "partial" and allow a manual override.
4. **Sodium for patis, bagoong, toyo:** varies by brand. Show approximate or ranged.

---

## 5. Import order

| Step | What                                   | Source                                           | Table(s)                                   |
| ---- | -------------------------------------- | ------------------------------------------------ | ------------------------------------------ |
| 1    | Regions and provinces                  | PSA PSGC (cross-check CRAN `psgc`)               | `areas`                                    |
| 2    | Province map                           | faeldon TopoJSON, with code diff                 | static asset                               |
| 3    | Tier A groups and their provinces      | By hand                                          | `groups`, `group_areas`                    |
| 4    | Staples and about 120 seed ingredients | PhilFCT by hand, USDA fallback                   | `ingredient_master`                        |
| 5    | Aliases                                | kaikki, PhilFCT local names, your list           | `ingredient_aliases`                       |
| 6    | Dish skeleton                          | Wikipedia list (`draft`)                         | `dishes`                                   |
| 7    | Adobo ×3 test fixture                  | Your recipes                                     | `variants`, `variant_ingredients`, `steps` |
| 8    | Starter set of 30 recipes              | Your own, then Wikibooks and _Manila Cook Book_  | recipe tables                              |
| 9    | Ongoing                                | In-app form, and import by link as `draft` (F37) | recipe tables                              |

Put loaders in `supabase/seed/` and raw downloaded files in a git-ignored `data/raw/` folder, with the source URL and download date recorded in a small `data/raw/SOURCES.txt`.

---

## 6. Attribution (keep in the app's About screen)

- PSA, Philippine Standard Geographic Code
- faeldon/philippines-json-maps (MIT)
- DOST-FNRI PhilFCT (if used, with permission)
- USDA FoodData Central (CC0, citation requested)
- Wikipedia, Wikibooks, Wiktionary contributors (CC BY-SA)
- Open Food Facts (ODbL), if used
