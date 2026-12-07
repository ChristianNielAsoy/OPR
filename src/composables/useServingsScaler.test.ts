import { describe, it, expect } from 'vitest'
import {
  snapFraction,
  formatQty,
  convertUnit,
  scaleIngredient,
  useServingsScaler,
} from './useServingsScaler'
import type { ScalableIngredient } from './useServingsScaler'

// ── Fixtures ─────────────────────────────────────────────────────────────────

function makeIngredient(overrides: Partial<ScalableIngredient> = {}): ScalableIngredient {
  return {
    id: 'test-id',
    name: 'chicken',
    role: 'main',
    qty: 1.0,
    unit: 'kg',
    scalable: true,
    ...overrides,
  }
}

// ── snapFraction ─────────────────────────────────────────────────────────────

describe('snapFraction', () => {
  it('snaps 0 to empty string', () => {
    expect(snapFraction(0).display).toBe('')
  })
  it('snaps 0.5 to ½', () => {
    expect(snapFraction(0.5).display).toBe('½')
  })
  it('snaps 0.26 to ¼ (nearest)', () => {
    expect(snapFraction(0.26).display).toBe('¼')
  })
  it('snaps 0.33 to ⅓', () => {
    expect(snapFraction(0.33).display).toBe('⅓')
  })
  it('snaps 0.67 to ⅔', () => {
    expect(snapFraction(0.67).display).toBe('⅔')
  })
  it('snaps 0.9 to roundUp=true', () => {
    expect(snapFraction(0.9).roundUp).toBe(true)
  })
})

// ── formatQty ────────────────────────────────────────────────────────────────

describe('formatQty', () => {
  it('formats whole numbers as digits', () => {
    expect(formatQty(2)).toBe('2')
    expect(formatQty(4)).toBe('4')
  })
  it('formats 1.5 as 1½', () => {
    expect(formatQty(1.5)).toBe('1½')
  })
  it('formats 0.25 as ¼', () => {
    expect(formatQty(0.25)).toBe('¼')
  })
  it('formats 0.333 as ⅓', () => {
    expect(formatQty(0.333)).toBe('⅓')
  })
  it('formats 2.75 as 2¾', () => {
    expect(formatQty(2.75)).toBe('2¾')
  })
  it('rounds near-whole fraction up (0.95 → 1)', () => {
    expect(formatQty(0.95)).toBe('1')
  })
  it('rounds 1.95 up to 2', () => {
    expect(formatQty(1.95)).toBe('2')
  })
})

// ── convertUnit ──────────────────────────────────────────────────────────────

describe('convertUnit', () => {
  it('leaves units other than tsp/tbsp unchanged', () => {
    expect(convertUnit(1.5, 'kg')).toEqual({ qty: 1.5, unit: 'kg' })
  })
  it('converts 3 tsp to 1 tbsp', () => {
    expect(convertUnit(3, 'tsp')).toEqual({ qty: 1, unit: 'tbsp' })
  })
  it('converts 6 tsp to 2 tbsp', () => {
    expect(convertUnit(6, 'tsp')).toEqual({ qty: 2, unit: 'tbsp' })
  })
  it('leaves 2 tsp unchanged', () => {
    expect(convertUnit(2, 'tsp')).toEqual({ qty: 2, unit: 'tsp' })
  })
  // F08.2: 16 tbsp → 1 cup
  it('converts 16 tbsp to 1 cup', () => {
    expect(convertUnit(16, 'tbsp')).toEqual({ qty: 1, unit: 'cup' })
  })
  it('converts 4 tbsp to ¼ cup', () => {
    const { qty, unit } = convertUnit(4, 'tbsp')
    expect(unit).toBe('cup')
    expect(qty).toBeCloseTo(0.25)
  })
  it('leaves 3 tbsp unchanged (below ¼ cup threshold)', () => {
    expect(convertUnit(3, 'tbsp')).toEqual({ qty: 3, unit: 'tbsp' })
  })
  it('chains tsp→tbsp→cup for large values (48 tsp → 1 cup)', () => {
    const { qty, unit } = convertUnit(48, 'tsp')
    expect(unit).toBe('cup')
    expect(qty).toBeCloseTo(1)
  })
})

// ── scaleIngredient ───────────────────────────────────────────────────────────

describe('scaleIngredient', () => {
  // F08.1 — scalable ingredient multiplied by multiplier
  it('multiplies scalable qty by multiplier', () => {
    const result = scaleIngredient(makeIngredient({ qty: 1, unit: 'kg' }), 2, false)
    expect(result.scaled_qty).toBeCloseTo(2)
    expect(result.scaled_unit).toBe('kg')
  })

  // F08.3 — "to taste" (null qty) stays unchanged
  it('returns "to taste" display for null qty', () => {
    const result = scaleIngredient(makeIngredient({ qty: null }), 3, false)
    expect(result.scaled_qty).toBeNull()
    expect(result.display).toBe('to taste')
  })

  // F08.4 — non-scalable stays at original qty
  it('leaves non-scalable ingredient at original qty', () => {
    const result = scaleIngredient(
      makeIngredient({ qty: 3, unit: null, scalable: false }),
      4,
      false,
    )
    expect(result.scaled_qty).toBe(3)
  })

  // F08.2 — unit conversion on scale
  it('converts tbsp to cups when scaled qty reaches threshold', () => {
    const result = scaleIngredient(
      makeIngredient({ qty: 4, unit: 'tbsp' }),
      4, // 4 × 4 tbsp = 16 tbsp = 1 cup
      false,
    )
    expect(result.scaled_unit).toBe('cup')
    expect(result.scaled_qty).toBeCloseTo(1)
    expect(result.display).toBe('1 cup')
  })

  // F08.5 — warn_linear only for seasoning/aromatic when out of range
  it('sets warn_linear for seasoning role when multiplier is out of range', () => {
    const result = scaleIngredient(
      makeIngredient({ role: 'seasoning', qty: 1, unit: 'tsp' }),
      3, // 3× is > 2×, out of range
      true, // warnOutOfRange=true
    )
    expect(result.warn_linear).toBe(true)
  })

  it('does NOT warn_linear for main role even when out of range', () => {
    const result = scaleIngredient(makeIngredient({ role: 'main', qty: 1, unit: 'kg' }), 3, true)
    expect(result.warn_linear).toBe(false)
  })

  it('does NOT warn when multiplier is within range', () => {
    const result = scaleIngredient(
      makeIngredient({ role: 'seasoning', qty: 1, unit: 'tsp' }),
      2, // 2× is at the boundary (not outside)
      false, // warnOutOfRange=false
    )
    expect(result.warn_linear).toBe(false)
  })

  it('formats display with fraction notation', () => {
    const result = scaleIngredient(makeIngredient({ qty: 1, unit: 'cup' }), 1.5, false)
    expect(result.display).toBe('1½ cup')
  })
})

// ── useServingsScaler ─────────────────────────────────────────────────────────

describe('useServingsScaler', () => {
  it('initialises targetServings to baseServings', () => {
    const { targetServings } = useServingsScaler(4)
    expect(targetServings.value).toBe(4)
  })

  it('multiplier is 1 at base', () => {
    const { multiplier } = useServingsScaler(4)
    expect(multiplier.value).toBe(1)
  })

  it('increment increases targetServings by 1', () => {
    const { targetServings, increment } = useServingsScaler(4)
    increment()
    expect(targetServings.value).toBe(5)
  })

  it('decrement decreases targetServings by 1', () => {
    const { targetServings, decrement } = useServingsScaler(4)
    decrement()
    expect(targetServings.value).toBe(3)
  })

  // F08.6 — stepper minimum is 1
  it('decrement does not go below 1', () => {
    const { targetServings, decrement } = useServingsScaler(1)
    decrement()
    expect(targetServings.value).toBe(1)
  })

  // F08.6 — reset returns to base
  it('reset returns targetServings to baseServings', () => {
    const { targetServings, increment, reset } = useServingsScaler(4)
    increment()
    increment()
    reset()
    expect(targetServings.value).toBe(4)
  })

  it('outOfLinearRange is false at 2× (boundary)', () => {
    const { targetServings, outOfLinearRange } = useServingsScaler(4)
    targetServings.value = 8 // 8/4 = 2×
    expect(outOfLinearRange.value).toBe(false)
  })

  it('outOfLinearRange is true above 2×', () => {
    const { targetServings, outOfLinearRange } = useServingsScaler(4)
    targetServings.value = 9 // 9/4 = 2.25×
    expect(outOfLinearRange.value).toBe(true)
  })

  it('outOfLinearRange is true below 0.5×', () => {
    const { targetServings, outOfLinearRange } = useServingsScaler(4)
    targetServings.value = 1 // 1/4 = 0.25×
    expect(outOfLinearRange.value).toBe(true)
  })

  it('scale() returns correctly scaled ingredient array', () => {
    const { targetServings, scale } = useServingsScaler(4)
    targetServings.value = 8 // 2×
    const result = scale([makeIngredient({ qty: 1, unit: 'kg' })])
    expect(result[0]!.scaled_qty).toBeCloseTo(2)
    expect(result[0]!.scaled_unit).toBe('kg')
  })

  it('scale() passes warn flag to seasoning when out of range', () => {
    const { targetServings, scale } = useServingsScaler(4)
    targetServings.value = 20 // 5× — out of range
    const result = scale([makeIngredient({ role: 'seasoning', qty: 1, unit: 'tsp' })])
    expect(result[0]!.warn_linear).toBe(true)
  })
})
