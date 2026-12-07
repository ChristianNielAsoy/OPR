import { ref, computed } from 'vue'

// ── Types ────────────────────────────────────────────────────────────────────

export interface ScalableIngredient {
  id: string
  name: string
  role: 'main' | 'aromatic' | 'seasoning' | 'garnish'
  qty: number | null // null = "to taste"
  unit: string | null
  scalable: boolean
}

export interface ScaledIngredient extends ScalableIngredient {
  scaled_qty: number | null
  scaled_unit: string | null
  display: string // human-readable: "1½ cups", "to taste", "2 tbsp"
  warn_linear: boolean
}

// ── Constants ────────────────────────────────────────────────────────────────

// Roles whose quantities may not scale linearly (salt, spices, aromatics)
const NON_LINEAR_ROLES = new Set<string>(['seasoning', 'aromatic'])

// Warn when multiplier is outside this range (F08.5)
const LINEAR_RANGE = { min: 0.5, max: 2 }

// Decimal → fraction snap table (closest cooking fraction wins)
const FRAC_SNAPS = [
  { value: 0, display: '' },
  { value: 0.125, display: '⅛' },
  { value: 0.25, display: '¼' },
  { value: 0.333, display: '⅓' },
  { value: 0.5, display: '½' },
  { value: 0.667, display: '⅔' },
  { value: 0.75, display: '¾' },
  { value: 1.0, display: '' }, // rounds up to next whole number
]

// ── Pure helpers (exported for testing) ──────────────────────────────────────

/** Snap a decimal 0–<1 to the nearest cooking fraction string. */
export function snapFraction(decimal: number): { display: string; roundUp: boolean } {
  let best = FRAC_SNAPS[0]!
  let bestDist = Math.abs(decimal - best.value)
  for (const snap of FRAC_SNAPS) {
    const dist = Math.abs(decimal - snap.value)
    if (dist < bestDist) {
      bestDist = dist
      best = snap
    }
  }
  return { display: best.display, roundUp: best.value === 1.0 }
}

/** Format a quantity as a human-readable cooking string, e.g. 1.5 → "1½". */
export function formatQty(qty: number): string {
  if (qty <= 0) return '0'
  const whole = Math.floor(qty)
  const { display, roundUp } = snapFraction(qty - whole)
  if (roundUp) return String(whole + 1)
  if (whole === 0) return display || '0'
  return String(whole) + display
}

/**
 * Convert a quantity+unit to a more natural unit when sensible.
 *   3+ tsp  → tbsp   (3 tsp = 1 tbsp)
 *   4+ tbsp → cups   (16 tbsp = 1 cup; show ¼ cup upward)
 */
export function convertUnit(qty: number, unit: string): { qty: number; unit: string } {
  const u = unit.toLowerCase().trim()
  if (u === 'tsp' && qty >= 3) {
    const tbsp = qty / 3
    if (tbsp >= 4) return convertUnit(tbsp, 'tbsp')
    return { qty: tbsp, unit: 'tbsp' }
  }
  if ((u === 'tbsp' || u === 'tablespoon' || u === 'tablespoons') && qty >= 4) {
    return { qty: qty / 16, unit: 'cup' }
  }
  return { qty, unit }
}

/** Scale one ingredient and produce its display string. */
export function scaleIngredient(
  ingredient: ScalableIngredient,
  multiplier: number,
  warnOutOfRange: boolean,
): ScaledIngredient {
  if (ingredient.qty === null) {
    return {
      ...ingredient,
      scaled_qty: null,
      scaled_unit: ingredient.unit,
      display: 'to taste',
      warn_linear: false,
    }
  }

  if (!ingredient.scalable) {
    return {
      ...ingredient,
      scaled_qty: ingredient.qty,
      scaled_unit: ingredient.unit,
      display: formatDisplay(ingredient.qty, ingredient.unit),
      warn_linear: false,
    }
  }

  const rawQty = ingredient.qty * multiplier
  const { qty: convertedQty, unit: convertedUnit } = ingredient.unit
    ? convertUnit(rawQty, ingredient.unit)
    : { qty: rawQty, unit: ingredient.unit }

  return {
    ...ingredient,
    scaled_qty: convertedQty,
    scaled_unit: convertedUnit,
    display: formatDisplay(convertedQty, convertedUnit),
    warn_linear: warnOutOfRange && NON_LINEAR_ROLES.has(ingredient.role),
  }
}

function formatDisplay(qty: number, unit: string | null): string {
  const qtyStr = formatQty(qty)
  return unit ? `${qtyStr} ${unit}` : qtyStr
}

// ── Composable ───────────────────────────────────────────────────────────────

export function useServingsScaler(baseServings: number) {
  const targetServings = ref(baseServings)

  const multiplier = computed(() => targetServings.value / baseServings)

  const outOfLinearRange = computed(
    () => multiplier.value < LINEAR_RANGE.min || multiplier.value > LINEAR_RANGE.max,
  )

  function scale(ingredients: ScalableIngredient[]): ScaledIngredient[] {
    return ingredients.map((ing) => scaleIngredient(ing, multiplier.value, outOfLinearRange.value))
  }

  function increment(): void {
    targetServings.value++
  }

  function decrement(): void {
    if (targetServings.value > 1) targetServings.value--
  }

  function reset(): void {
    targetServings.value = baseServings
  }

  return {
    targetServings,
    multiplier,
    outOfLinearRange,
    scale,
    increment,
    decrement,
    reset,
  }
}
