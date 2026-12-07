import { defineStore } from 'pinia'
import { ref } from 'vue'
import type { MatchResult } from '@/composables/useMatchVariants'

export const useMatchStore = defineStore('match', () => {
  const results = ref<MatchResult[]>([])

  function setResults(rows: MatchResult[]): void {
    results.value = rows
  }

  function getByVariantId(variantId: string): MatchResult | undefined {
    return results.value.find((r) => r.variant_id === variantId)
  }

  function clear(): void {
    results.value = []
  }

  return { results, setResults, getByVariantId, clear }
})
