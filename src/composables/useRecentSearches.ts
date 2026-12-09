import { ref } from 'vue'

const KEY = 'chef_recent_searches'
const MAX = 5

export function useRecentSearches() {
  const stored = localStorage.getItem(KEY)
  const initial: string[] = stored ? (JSON.parse(stored) as string[]) : []
  const recentSearches = ref<string[]>(initial)

  function addSearch(query: string): void {
    const q = query.trim()
    if (!q) return
    const updated = [q, ...recentSearches.value.filter((s) => s !== q)].slice(0, MAX)
    recentSearches.value = updated
    localStorage.setItem(KEY, JSON.stringify(updated))
  }

  function clearSearches(): void {
    recentSearches.value = []
    localStorage.removeItem(KEY)
  }

  return { recentSearches, addSearch, clearSearches }
}
