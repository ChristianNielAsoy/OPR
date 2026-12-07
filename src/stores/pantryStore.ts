import { defineStore } from 'pinia'
import { ref, computed, watch } from 'vue'
import { supabase } from '@/boot/supabase'
import type { IngredientSearchResult } from '@/composables/useIngredientSearch'

const STORAGE_KEY = 'chef_pantry'
const STAPLES_KEY = 'chef_staples_on'
const EXCLUDED_KEY = 'chef_excluded_staples'

export const usePantryStore = defineStore('pantry', () => {
  // ── Persisted state ─────────────────────────────────────────────────────────

  const savedPantry = localStorage.getItem(STORAGE_KEY)
  const savedStaples = localStorage.getItem(STAPLES_KEY)
  const savedExcluded = localStorage.getItem(EXCLUDED_KEY)

  const selected = ref<IngredientSearchResult[]>(
    savedPantry ? (JSON.parse(savedPantry) as IngredientSearchResult[]) : [],
  )
  const staplesOn = ref<boolean>(savedStaples !== null ? savedStaples === 'true' : true)
  const excludedStapleIds = ref<string[]>(
    savedExcluded ? (JSON.parse(savedExcluded) as string[]) : [],
  )

  // ── Loaded staples list (fetched once from DB) ───────────────────────────────

  const loadedStaples = ref<{ id: string; name: string }[]>([])
  const staplesLoaded = ref(false)

  async function fetchStaples(): Promise<void> {
    if (staplesLoaded.value) return
    const { data } = await supabase
      .from('ingredient_master')
      .select('id, name')
      .eq('is_staple', true)
      .order('name')
    loadedStaples.value = (data ?? []) as { id: string; name: string }[]
    staplesLoaded.value = true
  }

  // ── Computed ─────────────────────────────────────────────────────────────────

  const selectedIds = computed(() => selected.value.map((i) => i.id))
  const hasIngredients = computed(() => selected.value.length > 0)

  const enabledStapleIds = computed(() =>
    loadedStaples.value.filter((s) => !excludedStapleIds.value.includes(s.id)).map((s) => s.id),
  )

  // IDs to pass to match_variants (always use staples_on=false and add explicitly)
  const pantryIdsForMatch = computed(() => [
    ...selectedIds.value,
    ...(staplesOn.value ? enabledStapleIds.value : []),
  ])

  // ── Actions ──────────────────────────────────────────────────────────────────

  function isSelected(id: string): boolean {
    return selected.value.some((i) => i.id === id)
  }

  function add(ingredient: IngredientSearchResult): void {
    if (!isSelected(ingredient.id)) selected.value.push(ingredient)
  }

  function remove(id: string): void {
    selected.value = selected.value.filter((i) => i.id !== id)
  }

  function clear(): void {
    selected.value = []
  }

  function toggleStaples(): void {
    staplesOn.value = !staplesOn.value
  }

  function isStapleExcluded(id: string): boolean {
    return excludedStapleIds.value.includes(id)
  }

  function toggleStapleExclusion(id: string): void {
    const idx = excludedStapleIds.value.indexOf(id)
    if (idx === -1) excludedStapleIds.value.push(id)
    else excludedStapleIds.value.splice(idx, 1)
  }

  // ── Persistence watches ──────────────────────────────────────────────────────

  watch(selected, (val) => localStorage.setItem(STORAGE_KEY, JSON.stringify(val)), { deep: true })
  watch(staplesOn, (val) => localStorage.setItem(STAPLES_KEY, String(val)))
  watch(excludedStapleIds, (val) => localStorage.setItem(EXCLUDED_KEY, JSON.stringify(val)), {
    deep: true,
  })

  return {
    selected,
    selectedIds,
    staplesOn,
    hasIngredients,
    loadedStaples,
    staplesLoaded,
    excludedStapleIds,
    enabledStapleIds,
    pantryIdsForMatch,
    isSelected,
    add,
    remove,
    clear,
    toggleStaples,
    fetchStaples,
    isStapleExcluded,
    toggleStapleExclusion,
  }
})
