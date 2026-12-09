import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { supabase } from '@/boot/supabase'
import type { IngredientSearchResult } from '@/composables/useIngredientSearch'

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

  // ── Staples (Supabase-backed via user_settings) ────────────────────────────

  const staplesOn = ref<boolean>(true)
  const excludedStapleIds = ref<string[]>([])
  const loadedStaples = ref<{ id: string; name: string }[]>([])
  const staplesLoaded = ref(false)
  const settingsLoaded = ref(false)

  async function fetchSettings(): Promise<void> {
    if (settingsLoaded.value) return
    const { data } = await supabase
      .from('user_settings')
      .select('staples_on, excluded_staple_ids, use_it_up')
      .maybeSingle()
    if (data) {
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      const row = data as any
      staplesOn.value = row.staples_on as boolean
      excludedStapleIds.value = (row.excluded_staple_ids as string[]) ?? []
      _useItUp.value = row.use_it_up as boolean
    }
    settingsLoaded.value = true
  }

  async function saveSettings(): Promise<void> {
    const {
      data: { user },
    } = await supabase.auth.getUser()
    if (!user) return
    await supabase.from('user_settings').upsert(
      {
        user_id: user.id,
        staples_on: staplesOn.value,
        excluded_staple_ids: excludedStapleIds.value,
        use_it_up: _useItUp.value,
      },
      { onConflict: 'user_id' },
    )
  }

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
    void saveSettings()
  }

  function isStapleExcluded(id: string): boolean {
    return excludedStapleIds.value.includes(id)
  }

  function toggleStapleExclusion(id: string): void {
    const idx = excludedStapleIds.value.indexOf(id)
    if (idx === -1) excludedStapleIds.value.push(id)
    else excludedStapleIds.value.splice(idx, 1)
    void saveSettings()
  }

  // ── Use-it-up mode (Supabase-backed via user_settings) ────────────────────

  const _useItUp = ref<boolean>(false)

  // Computed with setter so v-model="pantry.useItUp" in PantryPage still works.
  const useItUp = computed({
    get: () => _useItUp.value,
    set: (val: boolean) => {
      _useItUp.value = val
      void saveSettings()
    },
  })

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

  // ── Import helper (used by SettingsPage restore) ───────────────────────────

  async function applySettings(prefs: {
    staples_on?: boolean
    excluded_staple_ids?: string[]
    use_it_up?: boolean
  }): Promise<void> {
    if (typeof prefs.staples_on === 'boolean') staplesOn.value = prefs.staples_on
    if (Array.isArray(prefs.excluded_staple_ids))
      excludedStapleIds.value = prefs.excluded_staple_ids
    if (typeof prefs.use_it_up === 'boolean') _useItUp.value = prefs.use_it_up
    await saveSettings()
  }

  // ── Auto-fetch settings on store creation ─────────────────────────────────
  void fetchSettings()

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
    fetchSettings,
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
    applySettings,
  }
})
