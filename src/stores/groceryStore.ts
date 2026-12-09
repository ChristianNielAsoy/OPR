import { defineStore } from 'pinia'
import { ref } from 'vue'
import { supabase } from '@/boot/supabase'

export interface GroceryItem {
  id: string // grocery_items.id (DB row)
  name: string
  fromVariant: string
}

export const useGroceryStore = defineStore('grocery', () => {
  const items = ref<GroceryItem[]>([])
  const ticked = ref<string[]>([]) // session-only, not persisted
  const loaded = ref(false)

  // ── Fetch ──────────────────────────────────────────────────────────────────

  async function fetchItems(): Promise<void> {
    if (loaded.value) return
    const { data } = await supabase
      .from('grocery_items')
      .select('id, name, from_variant')
      .order('created_at')
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    items.value = ((data ?? []) as any[]).map((row) => ({
      id: row.id as string,
      name: row.name as string,
      fromVariant: (row.from_variant as string | null) ?? '',
    }))
    loaded.value = true
  }

  // ── Mutations ──────────────────────────────────────────────────────────────

  async function addMany(names: string[], fromVariant: string): Promise<void> {
    const {
      data: { user },
    } = await supabase.auth.getUser()
    if (!user) return

    const toAdd = names.filter(
      (n) => !items.value.some((i) => i.name.toLowerCase() === n.toLowerCase()),
    )
    if (!toAdd.length) return

    const { data, error } = await supabase
      .from('grocery_items')
      .upsert(
        toAdd.map((name) => ({ user_id: user.id, name, from_variant: fromVariant || null })),
        { onConflict: 'user_id,name', ignoreDuplicates: true },
      )
      .select('id, name')

    if (!error) {
      for (const row of (data ?? []) as { id: string; name: string }[]) {
        if (!items.value.some((i) => i.name.toLowerCase() === row.name.toLowerCase())) {
          items.value.push({ id: row.id, name: row.name, fromVariant })
        }
      }
    }
  }

  async function add(name: string, fromVariant: string): Promise<void> {
    return addMany([name], fromVariant)
  }

  async function remove(name: string): Promise<void> {
    const item = items.value.find((i) => i.name === name)
    if (!item) return
    items.value = items.value.filter((i) => i.name !== name) // optimistic
    ticked.value = ticked.value.filter((n) => n !== name)
    await supabase.from('grocery_items').delete().eq('id', item.id)
  }

  async function clear(): Promise<void> {
    const ids = items.value.map((i) => i.id)
    if (!ids.length) return
    items.value = [] // optimistic
    ticked.value = []
    await supabase.from('grocery_items').delete().in('id', ids)
  }

  async function clearTicked(): Promise<void> {
    const tickedItems = items.value.filter((i) => ticked.value.includes(i.name))
    const ids = tickedItems.map((i) => i.id)
    items.value = items.value.filter((i) => !ticked.value.includes(i.name)) // optimistic
    ticked.value = []
    if (ids.length) await supabase.from('grocery_items').delete().in('id', ids)
  }

  // ── Tick (session-only) ────────────────────────────────────────────────────

  function toggle(name: string): void {
    const idx = ticked.value.indexOf(name)
    if (idx === -1) ticked.value.push(name)
    else ticked.value.splice(idx, 1)
  }

  function isTicked(name: string): boolean {
    return ticked.value.includes(name)
  }

  // ── Import (SettingsPage restore) ─────────────────────────────────────────

  async function importItems(
    incoming: Array<{ name: string; fromVariant: string }>,
  ): Promise<void> {
    const {
      data: { user },
    } = await supabase.auth.getUser()
    if (!user) return
    await supabase.from('grocery_items').upsert(
      incoming.map((i) => ({
        user_id: user.id,
        name: i.name,
        from_variant: i.fromVariant || null,
      })),
      { onConflict: 'user_id,name', ignoreDuplicates: true },
    )
    loaded.value = false
    await fetchItems()
  }

  // ── Auto-fetch on store creation ───────────────────────────────────────────
  void fetchItems()

  return {
    items,
    ticked,
    loaded,
    fetchItems,
    add,
    addMany,
    remove,
    clear,
    clearTicked,
    toggle,
    isTicked,
    importItems,
  }
})
