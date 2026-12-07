import { ref } from 'vue'
import { supabase } from '@/boot/supabase'

export interface VariantSearchResult {
  variant_id: string
  dish_name: string
  variant_title: string
  group_name: string | null
  status: string
  result_type: 'dish' | 'variant' | 'ingredient'
}

const MIN_QUERY_LENGTH = 2

export function useVariantSearch() {
  const results = ref<VariantSearchResult[]>([])
  const loading = ref(false)
  const notFound = ref(false)

  async function search(query: string, limitN = 20): Promise<void> {
    const q = query.trim()

    if (q.length < MIN_QUERY_LENGTH) {
      results.value = []
      notFound.value = false
      return
    }

    loading.value = true
    notFound.value = false

    const { data, error } = await supabase.rpc('search_variants', {
      query: q,
      limit_n: limitN,
    })

    loading.value = false

    if (error) {
      console.error('search_variants error:', error.message)
      results.value = []
      return
    }

    results.value = (data as VariantSearchResult[]) ?? []
    notFound.value = results.value.length === 0
  }

  function clear(): void {
    results.value = []
    notFound.value = false
    loading.value = false
  }

  return { results, loading, notFound, search, clear }
}
