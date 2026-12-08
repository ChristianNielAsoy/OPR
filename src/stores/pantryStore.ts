import { defineStore } from 'pinia'
import { ref, computed, watch } from 'vue'
import { supabase } from '@/boot/supabase'
import type { IngredientSearchResult } from '@/composables/useIngredientSearch'

const STAPLES_KEY = 'chef_staples_on'
const EXCLUDED_KEY = 'chef_excluded_staples'
const USE_IT_UP_KEY = 'chef_use_it_up'

// ── Types ────────────────────────────────────────────────────────────────────

export interface PantryItem {
  id: string // pantry_items.id (DB row)
  ingredient_id: string
  name: string
  qty: number | null
  unit: string | null
  expires_on: string | null // ISO date YYYY-MM-DD
}

// ── Store ────────────────────────────────────────────────────────────────────

export const usePantryStore = defineStore('pantry', () => {
  // ── Pantry items (Supabase-backed) ─────────────────────────────────────────

  const items = ref<PantryItem[]>([])
  const pantryLoaded = ref(false)

  async function fetchPantryItems(): Promise<void> {
    if (pantryLoaded.value) return
    const { data } = await supabase
      .from('pantry_items')
      .select(
        'id, ingredient_id, qty, unit, expires_on, ingredient:ingredient_master!ingredient_id(name)',
      )
      .order('id')
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    items.value = ((data ?? []) as any[]).map((row) => ({
      id: row.id as string,
      ingredient_id: row.ingredient_id as string,
      name: (row.ingredient as { name: string } | null)?.name ?? '',
      qty: row.qty as number | null,
      unit: row.unit as string | null,
      expires_on: row.expires_on as string | null,
    }))
    pantryLoaded.value = true
  }

  async function addItem(ingredient: IngredientSearchResult): Promise<void> {
    if (isSelected(ingredient.id)) return
    const { data, error } = await supabase
      .from('pantry_items')
      .insert({ ingredient_id: ingredient.id })
      .select('id')
      .single()
    if (error || !data) return
    items.value.push({
      id: (data as { id: string }).id,
      ingredient_id: ingredient.id,
      name: ingredient.name,
      qty: null,
      unit: null,
      expires_on: null,
    })
  }

  async function removeItem(ingredient_id: string): Promise<void> {
    const item = items.value.find((i) => i.ingredient_id === ingredient_id)
    if (!item) return
    await supabase.from('pantry_items').delete().eq('id', item.id)
    items.value = items.value.filter((i) => i.ingredient_id !== ingredient_id)
  }

  async function clearAll(): Promise<void> {
    const ids = items.value.map((i) => i.id)
    if (!ids.length) return
    await supabase.from('pantry_items').delete().in('id', ids)
    items.value = []
  }

  async function updateItem(
    ingredient_id: string,
    patch: { qty?: number | null; unit?: string | null; expires_on?: string | null },
  ): Promise<void> {
    const item = items.value.find((i) => i.ingredient_id === ingredient_id)
    if (!item) return
    const { error } = await supabase.from('pantry_items').update(patch).eq('id', item.id)
    if (!error) Object.assign(item, patch)
  }

  function isSelected(id: string): boolean {
    return items.value.some((i) => i.ingredient_id === id)
  }

  // ── Staples ────────────────────────────────────────────────────────────────

  const savedStaples = localStorage.getItem(STAPLES_KEY)
  const savedExcluded = localStorage.getItem(EXCLUDED_KEY)

  const staplesOn = ref<boolean>(savedStaples !== null ? savedStaples === 'true' : true)
  const excludedStapleIds = ref<string[]>(
    savedExcluded ? (JSON.parse(savedExcluded) as string[]) : [],
  )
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

  const enabledStapleIds = computed(() =>
    loadedStaples.value.filter((s) => !excludedStapleIds.value.includes(s.id)).map((s) => s.id),
  )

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

  // ── Use-it-up mode ─────────────────────────────────────────────────────────

  const savedUseItUp = localStorage.getItem(USE_IT_UP_KEY)
  const useItUp = ref<boolean>(savedUseItUp !== null ? savedUseItUp === 'true' : false)

  function daysUntilExpiry(expires_on: string): number {
    const today = new Date()
    today.setHours(0, 0, 0, 0)
    const exp = new Date(expires_on)
    return Math.ceil((exp.getTime() - today.getTime()) / 86_400_000)
  }

  const expiringItems = computed(() =>
    items.value.filter((i) => i.expires_on !== null && daysUntilExpiry(i.expires_on) <= 7),
  )

  function expiryColor(item: PantryItem): string {
    if (!item.expires_on) return 'primary'
    const days = daysUntilExpiry(item.expires_on)
    if (days <= 3) return 'negative'
    if (days <= 7) return 'warning'
    return 'primary'
  }

  // ── Computed ───────────────────────────────────────────────────────────────

  const selectedIds = computed(() => items.value.map((i) => i.ingredient_id))
  const hasIngredients = computed(() => items.value.length > 0)

  const pantryIdsForMatch = computed(() => [
    ...selectedIds.value,
    ...(staplesOn.value ? enabledStapleIds.value : []),
  ])

  // ── Persistence (settings only — pantry is in Supabase) ───────────────────

  watch(staplesOn, (val) => localStorage.setItem(STAPLES_KEY, String(val)))
  watch(excludedStapleIds, (val) => localStorage.setItem(EXCLUDED_KEY, JSON.stringify(val)), {
    deep: true,
  })
  watch(useItUp, (val) => localStorage.setItem(USE_IT_UP_KEY, String(val)))

  return {
    items,
    pantryLoaded,
    fetchPantryItems,
    addItem,
    removeItem,
    clearAll,
    updateItem,
    isSelected,
    staplesOn,
    loadedStaples,
    staplesLoaded,
    excludedStapleIds,
    enabledStapleIds,
    fetchStaples,
    toggleStaples,
    isStapleExcluded,
    toggleStapleExclusion,
    useItUp,
    expiringItems,
    daysUntilExpiry,
    expiryColor,
    selectedIds,
    hasIngredients,
    pantryIdsForMatch,
  }
})
