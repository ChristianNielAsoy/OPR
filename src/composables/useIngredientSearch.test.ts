import { describe, it, expect, vi, beforeEach } from 'vitest'
import { useIngredientSearch } from './useIngredientSearch'

// Mock the supabase boot module so tests never hit the network.
vi.mock('@/boot/supabase', () => ({
  supabase: {
    rpc: vi.fn(),
  },
}))

import { supabase } from '@/boot/supabase'
const mockRpc = vi.mocked(supabase.rpc)

const POTATO: import('./useIngredientSearch').IngredientSearchResult = {
  id: 'ingredient-potato-uuid',
  name: 'potato',
  category: 'vegetable',
  parent_id: null,
  is_staple: false,
  matched_via: 'patatas',
}

const GARLIC: import('./useIngredientSearch').IngredientSearchResult = {
  id: 'ingredient-garlic-uuid',
  name: 'garlic',
  category: 'aromatic',
  parent_id: null,
  is_staple: true,
  matched_via: 'garlic',
}

beforeEach(() => {
  mockRpc.mockReset()
})

describe('useIngredientSearch', () => {
  it('returns empty results when query is shorter than 2 characters', async () => {
    const { results, search } = useIngredientSearch()
    await search('p')
    expect(mockRpc).not.toHaveBeenCalled()
    expect(results.value).toEqual([])
  })

  it('calls search_ingredients RPC with the trimmed query', async () => {
    mockRpc.mockResolvedValueOnce({ data: [GARLIC], error: null })
    const { search } = useIngredientSearch()
    await search('  garlic  ')
    expect(mockRpc).toHaveBeenCalledWith('search_ingredients', {
      query: 'garlic',
      limit_n: 10,
    })
  })

  // F03.1 — alias resolution: "patatas" → potato
  it('resolves an alias to its canonical ingredient', async () => {
    mockRpc.mockResolvedValueOnce({ data: [POTATO], error: null })
    const { results, search } = useIngredientSearch()
    await search('patatas')
    expect(results.value).toHaveLength(1)
    expect(results.value[0]!.name).toBe('potato')
    expect(results.value[0]!.matched_via).toBe('patatas')
  })

  // F03.1 — same ingredient via different alias: "papas" → potato
  it('resolves a second alias for the same ingredient', async () => {
    mockRpc.mockResolvedValueOnce({ data: [{ ...POTATO, matched_via: 'papas' }], error: null })
    const { results, search } = useIngredientSearch()
    await search('papas')
    expect(results.value[0]!.name).toBe('potato')
  })

  // F03.5 — no match sets notFound flag
  it('sets notFound when the RPC returns an empty array', async () => {
    mockRpc.mockResolvedValueOnce({ data: [], error: null })
    const { notFound, search } = useIngredientSearch()
    await search('xyzxyzxyz')
    expect(notFound.value).toBe(true)
  })

  it('clears notFound when a subsequent search finds results', async () => {
    mockRpc.mockResolvedValueOnce({ data: [], error: null })
    const { notFound, search } = useIngredientSearch()
    await search('xyzxyzxyz')
    expect(notFound.value).toBe(true)

    mockRpc.mockResolvedValueOnce({ data: [GARLIC], error: null })
    await search('garlic')
    expect(notFound.value).toBe(false)
  })

  it('manages the loading flag correctly', async () => {
    let resolveRpc!: (v: unknown) => void
    mockRpc.mockReturnValueOnce(
      new Promise((r) => {
        resolveRpc = r
      }),
    )
    const { loading, search } = useIngredientSearch()

    const searchPromise = search('garlic')
    expect(loading.value).toBe(true)

    resolveRpc({ data: [GARLIC], error: null })
    await searchPromise
    expect(loading.value).toBe(false)
  })

  it('clears results and flags on clear()', async () => {
    mockRpc.mockResolvedValueOnce({ data: [GARLIC], error: null })
    const { results, notFound, clear, search } = useIngredientSearch()
    await search('garlic')
    expect(results.value).toHaveLength(1)

    clear()
    expect(results.value).toEqual([])
    expect(notFound.value).toBe(false)
  })

  it('does not throw on RPC error, sets results to empty', async () => {
    mockRpc.mockResolvedValueOnce({ data: null, error: { message: 'DB error' } })
    const { results, search } = useIngredientSearch()
    await expect(search('garlic')).resolves.not.toThrow()
    expect(results.value).toEqual([])
  })
})
