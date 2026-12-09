import { ref } from 'vue'
import { supabase } from '@/boot/supabase'

export interface MatchResult {
  variant_id: string
  dish_name: string
  variant_title: string
  group_name: string | null
  bucket: 'cook_now' | 'missing_few' | 'needs_swap'
  score: number
  missing_count: number
  missing_names: string[]
  swap_names: string[]
  status: string
  have_main: number
  total_main: number
  pantry_hits: number
  time_mins: number | null
  technique: string | null
  sibling_groups?: string[]
  category?: string | null
  flavor_tags?: string | null
  cooked_count?: number
}

export interface MatchBuckets {
  cook_now: MatchResult[]
  missing_few: MatchResult[]
  needs_swap: MatchResult[]
}

const EMPTY_BUCKETS: MatchBuckets = { cook_now: [], missing_few: [], needs_swap: [] }

export function useMatchVariants() {
  const buckets = ref<MatchBuckets>({ ...EMPTY_BUCKETS })
  const loading = ref(false)
  const noMatches = ref(false)

  async function match(pantryIds: string[], staplesOn = true, maxMissing = 2): Promise<void> {
    loading.value = true
    noMatches.value = false
    buckets.value = { cook_now: [], missing_few: [], needs_swap: [] }

    const { data, error } = await supabase.rpc('match_variants', {
      pantry_ids: pantryIds,
      staples_on: staplesOn,
      max_missing: maxMissing,
    })

    loading.value = false

    if (error) {
      console.error('match_variants error:', error.message)
      return
    }

    const rows = (data as MatchResult[]) ?? []
    buckets.value = {
      cook_now: rows.filter((r) => r.bucket === 'cook_now'),
      missing_few: rows.filter((r) => r.bucket === 'missing_few'),
      needs_swap: rows.filter((r) => r.bucket === 'needs_swap'),
    }
    noMatches.value = rows.length === 0
  }

  function clear(): void {
    buckets.value = { cook_now: [], missing_few: [], needs_swap: [] }
    noMatches.value = false
    loading.value = false
  }

  return { buckets, loading, noMatches, match, clear }
}
