import { describe, it, expect, vi, beforeEach } from 'vitest'
import { useVariantSearch } from './useVariantSearch'
import type { VariantSearchResult } from './useVariantSearch'

vi.mock('@/boot/supabase', () => ({
  supabase: { rpc: vi.fn() },
}))

import { supabase } from '@/boot/supabase'
const mockRpc = vi.mocked(supabase.rpc)

const ADOBO_DISH: VariantSearchResult = {
  variant_id: 'bbbbbbbb-0001-0000-0000-000000000000',
  dish_name: 'Adobo',
  variant_title: 'Tagalog Chicken Adobo',
  group_name: 'Tagalog',
  status: 'draft',
  result_type: 'dish',
}

const ADOBO_VARIANT: VariantSearchResult = {
  variant_id: 'bbbbbbbb-0002-0000-0000-000000000000',
  dish_name: 'Adobo',
  variant_title: 'Kapampangan White Adobo',
  group_name: 'Kapampangan',
  status: 'draft',
  result_type: 'variant',
}

const INGREDIENT_HIT: VariantSearchResult = {
  variant_id: 'bbbbbbbb-0003-0000-0000-000000000000',
  dish_name: 'Adobo',
  variant_title: 'Ilocano Pork Adobo',
  group_name: 'Ilocano',
  status: 'draft',
  result_type: 'ingredient',
}

beforeEach(() => {
  mockRpc.mockReset()
})

describe('useVariantSearch', () => {
  it('returns empty results when query is shorter than 2 characters', async () => {
    const { results, search } = useVariantSearch()
    await search('a')
    expect(mockRpc).not.toHaveBeenCalled()
    expect(results.value).toEqual([])
  })

  it('calls search_variants RPC with trimmed query', async () => {
    mockRpc.mockResolvedValueOnce({ data: [ADOBO_DISH], error: null })
    const { search } = useVariantSearch()
    await search('  adobo  ')
    expect(mockRpc).toHaveBeenCalledWith('search_variants', {
      query: 'adobo',
      limit_n: 20,
    })
  })

  // F06.1 — "kare" finds Kare-kare (and "adobo" finds Adobo)
  it('returns dish hits with result_type "dish"', async () => {
    mockRpc.mockResolvedValueOnce({ data: [ADOBO_DISH], error: null })
    const { results, search } = useVariantSearch()
    await search('adobo')
    expect(results.value[0]!.result_type).toBe('dish')
    expect(results.value[0]!.dish_name).toBe('Adobo')
  })

  // F06.4 — results labeled as dish or variant
  it('returns variant hits with result_type "variant"', async () => {
    mockRpc.mockResolvedValueOnce({ data: [ADOBO_VARIANT], error: null })
    const { results, search } = useVariantSearch()
    await search('white adobo')
    expect(results.value[0]!.result_type).toBe('variant')
  })

  // F06.3 — searching ingredient name returns variants that use it
  it('returns ingredient hits with result_type "ingredient"', async () => {
    mockRpc.mockResolvedValueOnce({ data: [INGREDIENT_HIT], error: null })
    const { results, search } = useVariantSearch()
    await search('pork')
    expect(results.value[0]!.result_type).toBe('ingredient')
  })

  // F06.5 — no results shows helpful message (notFound flag)
  it('sets notFound when RPC returns empty array', async () => {
    mockRpc.mockResolvedValueOnce({ data: [], error: null })
    const { notFound, search } = useVariantSearch()
    await search('xyzxyz')
    expect(notFound.value).toBe(true)
  })

  it('clears notFound when a subsequent search finds results', async () => {
    mockRpc.mockResolvedValueOnce({ data: [], error: null })
    const { notFound, search } = useVariantSearch()
    await search('xyzxyz')
    expect(notFound.value).toBe(true)

    mockRpc.mockResolvedValueOnce({ data: [ADOBO_DISH], error: null })
    await search('adobo')
    expect(notFound.value).toBe(false)
  })

  it('manages the loading flag correctly', async () => {
    let resolveRpc!: (v: unknown) => void
    mockRpc.mockReturnValueOnce(
      new Promise((r) => {
        resolveRpc = r
      }),
    )
    const { loading, search } = useVariantSearch()

    const p = search('adobo')
    expect(loading.value).toBe(true)

    resolveRpc({ data: [ADOBO_DISH], error: null })
    await p
    expect(loading.value).toBe(false)
  })

  it('clears all state on clear()', async () => {
    mockRpc.mockResolvedValueOnce({ data: [ADOBO_DISH], error: null })
    const { results, notFound, clear, search } = useVariantSearch()
    await search('adobo')
    expect(results.value).toHaveLength(1)

    clear()
    expect(results.value).toEqual([])
    expect(notFound.value).toBe(false)
  })

  it('does not throw on RPC error, sets results to empty', async () => {
    mockRpc.mockResolvedValueOnce({ data: null, error: { message: 'DB error' } })
    const { results, search } = useVariantSearch()
    await expect(search('adobo')).resolves.not.toThrow()
    expect(results.value).toEqual([])
  })

  // F06.2 — "karekare" and "kare-kare" return the same result
  // (The function normalises punctuation server-side; client just passes the string as-is)
  it('passes the raw query string to the RPC without normalisation', async () => {
    mockRpc.mockResolvedValueOnce({ data: [], error: null })
    const { search } = useVariantSearch()
    await search('kare-kare')
    expect(mockRpc).toHaveBeenCalledWith('search_variants', {
      query: 'kare-kare',
      limit_n: 20,
    })
  })
})
