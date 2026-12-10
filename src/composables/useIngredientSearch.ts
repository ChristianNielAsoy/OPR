import { ref } from 'vue'
import { supabase } from '@/boot/supabase'

export interface IngredientSearchResult {
  id: string
  name: string
  category: string | null
  parent_id: string | null
  is_staple: boolean
  matched_via: string
  image_url: string | null
}

const MIN_QUERY_LENGTH = 2

export function useIngredientSearch() {
  const results = ref<IngredientSearchResult[]>([])
  const loading = ref(false)
  const notFound = ref(false)

  async function search(query: string, limitN = 10): Promise<void> {
    const q = query.trim()

    if (q.length < MIN_QUERY_LENGTH) {
      results.value = []
      notFound.value = false
      return
    }

    loading.value = true
    notFound.value = false

    const { data, error } = await supabase.rpc('search_ingredients', {
      query: q,
      limit_n: limitN,
    })

    loading.value = false

    if (error) {
      console.error('search_ingredients error:', error.message)
      results.value = []
      return
    }

    results.value = (data as IngredientSearchResult[]) ?? []
    notFound.value = results.value.length === 0
  }

  function clear(): void {
    results.value = []
    notFound.value = false
    loading.value = false
  }

  return { results, loading, notFound, search, clear }
}
