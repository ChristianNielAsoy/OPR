import { describe, it, expect, vi, beforeEach } from 'vitest'
import { useMatchVariants } from './useMatchVariants'
import type { MatchResult } from './useMatchVariants'

vi.mock('@/boot/supabase', () => ({
  supabase: { rpc: vi.fn() },
}))

import { supabase } from '@/boot/supabase'
const mockRpc = vi.mocked(supabase.rpc)

// ---- fixture data mirroring the adobo×3 seed --------------------------------

const COOK_NOW_ROW: MatchResult = {
  variant_id: 'bbbbbbbb-0001-0000-0000-000000000000',
  dish_name: 'Adobo',
  variant_title: 'Tagalog Chicken Adobo',
  group_name: 'Tagalog',
  bucket: 'cook_now',
  score: 10.4,
  missing_count: 0,
  missing_names: [],
  swap_names: [],
}

const MISSING_FEW_ROW: MatchResult = {
  variant_id: 'bbbbbbbb-0003-0000-0000-000000000000',
  dish_name: 'Adobo',
  variant_title: 'Ilocano Pork Adobo',
  group_name: 'Ilocano',
  bucket: 'missing_few',
  score: 6.0,
  missing_count: 1,
  missing_names: ['ginger'],
  swap_names: [],
}

const NEEDS_SWAP_ROW: MatchResult = {
  variant_id: 'bbbbbbbb-0002-0000-0000-000000000000',
  dish_name: 'Adobo',
  variant_title: 'Kapampangan White Adobo',
  group_name: 'Kapampangan',
  bucket: 'needs_swap',
  score: 7.0,
  missing_count: 0,
  missing_names: [],
  swap_names: ['calamansi'],
}

beforeEach(() => {
  mockRpc.mockReset()
})

describe('useMatchVariants', () => {
  it('calls match_variants RPC with correct params', async () => {
    mockRpc.mockResolvedValueOnce({ data: [], error: null })
    const { match } = useMatchVariants()
    await match(['uuid-chicken', 'uuid-potato'], true, 2)
    expect(mockRpc).toHaveBeenCalledWith('match_variants', {
      pantry_ids: ['uuid-chicken', 'uuid-potato'],
      staples_on: true,
      max_missing: 2,
    })
  })

  it('defaults staples_on=true and max_missing=2', async () => {
    mockRpc.mockResolvedValueOnce({ data: [], error: null })
    const { match } = useMatchVariants()
    await match(['uuid-chicken'])
    expect(mockRpc).toHaveBeenCalledWith('match_variants', {
      pantry_ids: ['uuid-chicken'],
      staples_on: true,
      max_missing: 2,
    })
  })

  it('places cook_now results in the cook_now bucket', async () => {
    mockRpc.mockResolvedValueOnce({ data: [COOK_NOW_ROW], error: null })
    const { buckets, match } = useMatchVariants()
    await match(['uuid-chicken'])
    expect(buckets.value.cook_now).toHaveLength(1)
    expect(buckets.value.cook_now[0]!.variant_title).toBe('Tagalog Chicken Adobo')
    expect(buckets.value.missing_few).toHaveLength(0)
    expect(buckets.value.needs_swap).toHaveLength(0)
  })

  it('places missing_few results in the missing_few bucket', async () => {
    mockRpc.mockResolvedValueOnce({ data: [MISSING_FEW_ROW], error: null })
    const { buckets, match } = useMatchVariants()
    await match(['uuid-pork'])
    expect(buckets.value.missing_few).toHaveLength(1)
    expect(buckets.value.missing_few[0]!.missing_count).toBe(1)
    expect(buckets.value.missing_few[0]!.missing_names).toContain('ginger')
  })

  it('places needs_swap results in the needs_swap bucket', async () => {
    mockRpc.mockResolvedValueOnce({ data: [NEEDS_SWAP_ROW], error: null })
    const { buckets, match } = useMatchVariants()
    await match(['uuid-pork'])
    expect(buckets.value.needs_swap).toHaveLength(1)
    expect(buckets.value.needs_swap[0]!.swap_names).toContain('calamansi')
  })

  it('splits mixed results across the correct buckets', async () => {
    mockRpc.mockResolvedValueOnce({
      data: [COOK_NOW_ROW, MISSING_FEW_ROW, NEEDS_SWAP_ROW],
      error: null,
    })
    const { buckets, match } = useMatchVariants()
    await match(['uuid-chicken', 'uuid-pork'])
    expect(buckets.value.cook_now).toHaveLength(1)
    expect(buckets.value.missing_few).toHaveLength(1)
    expect(buckets.value.needs_swap).toHaveLength(1)
  })

  // F02.5 — no results
  it('sets noMatches when RPC returns empty array', async () => {
    mockRpc.mockResolvedValueOnce({ data: [], error: null })
    const { noMatches, match } = useMatchVariants()
    await match([])
    expect(noMatches.value).toBe(true)
  })

  it('clears noMatches when a subsequent match finds results', async () => {
    mockRpc.mockResolvedValueOnce({ data: [], error: null })
    const { noMatches, match } = useMatchVariants()
    await match([])
    expect(noMatches.value).toBe(true)

    mockRpc.mockResolvedValueOnce({ data: [COOK_NOW_ROW], error: null })
    await match(['uuid-chicken'])
    expect(noMatches.value).toBe(false)
  })

  it('manages the loading flag correctly', async () => {
    let resolveRpc!: (v: unknown) => void
    mockRpc.mockReturnValueOnce(
      new Promise((r) => {
        resolveRpc = r
      }),
    )
    const { loading, match } = useMatchVariants()

    const matchPromise = match(['uuid-chicken'])
    expect(loading.value).toBe(true)

    resolveRpc({ data: [COOK_NOW_ROW], error: null })
    await matchPromise
    expect(loading.value).toBe(false)
  })

  it('clears all state on clear()', async () => {
    mockRpc.mockResolvedValueOnce({ data: [COOK_NOW_ROW], error: null })
    const { buckets, noMatches, clear, match } = useMatchVariants()
    await match(['uuid-chicken'])
    expect(buckets.value.cook_now).toHaveLength(1)

    clear()
    expect(buckets.value.cook_now).toHaveLength(0)
    expect(buckets.value.missing_few).toHaveLength(0)
    expect(buckets.value.needs_swap).toHaveLength(0)
    expect(noMatches.value).toBe(false)
  })

  it('does not throw on RPC error, leaves buckets empty', async () => {
    mockRpc.mockResolvedValueOnce({ data: null, error: { message: 'DB error' } })
    const { buckets, match } = useMatchVariants()
    await expect(match(['uuid-chicken'])).resolves.not.toThrow()
    expect(buckets.value.cook_now).toHaveLength(0)
  })

  it('resets buckets at the start of each call', async () => {
    mockRpc.mockResolvedValueOnce({ data: [COOK_NOW_ROW], error: null })
    const { buckets, match } = useMatchVariants()
    await match(['uuid-chicken'])
    expect(buckets.value.cook_now).toHaveLength(1)

    mockRpc.mockResolvedValueOnce({ data: [], error: null })
    await match([])
    expect(buckets.value.cook_now).toHaveLength(0)
  })
})
