import { defineStore } from 'pinia'
import { ref } from 'vue'
import { supabase } from '@/boot/supabase'

export interface Collection {
  id: string
  name: string
  variant_ids: string[]
  created_at: string
}

export const useCollectionsStore = defineStore('collections', () => {
  const collections = ref<Collection[]>([])
  const loaded = ref(false)

  // ── Fetch ──────────────────────────────────────────────────────────────────

  async function fetchCollections(): Promise<void> {
    if (loaded.value) return

    const { data: colData } = await supabase
      .from('collections')
      .select('id, name, created_at')
      .order('created_at')

    const colIds = ((colData ?? []) as { id: string }[]).map((c) => c.id)

    const { data: cvData } =
      colIds.length > 0
        ? await supabase
            .from('collection_variants')
            .select('collection_id, variant_id')
            .in('collection_id', colIds)
        : { data: [] as { collection_id: string; variant_id: string }[] }

    const variantsByCol: Record<string, string[]> = {}
    for (const cv of (cvData ?? []) as { collection_id: string; variant_id: string }[]) {
      if (!variantsByCol[cv.collection_id]) variantsByCol[cv.collection_id] = []
      variantsByCol[cv.collection_id]!.push(cv.variant_id)
    }

    collections.value = ((colData ?? []) as { id: string; name: string; created_at: string }[]).map(
      (c) => ({
        id: c.id,
        name: c.name,
        created_at: c.created_at,
        variant_ids: variantsByCol[c.id] ?? [],
      }),
    )
    loaded.value = true
  }

  // ── Mutations ──────────────────────────────────────────────────────────────

  async function create(name: string): Promise<Collection> {
    const {
      data: { user },
    } = await supabase.auth.getUser()
    if (!user) throw new Error('Not authenticated')

    const { data, error } = await supabase
      .from('collections')
      .insert({ user_id: user.id, name: name.trim() })
      .select('id, name, created_at')
      .single()

    if (error || !data) throw error ?? new Error('Insert failed')

    const col: Collection = {
      id: (data as { id: string; name: string; created_at: string }).id,
      name: (data as { id: string; name: string; created_at: string }).name,
      created_at: (data as { id: string; name: string; created_at: string }).created_at,
      variant_ids: [],
    }
    collections.value.push(col)
    return col
  }

  async function rename(id: string, name: string): Promise<void> {
    const col = collections.value.find((c) => c.id === id)
    if (col) col.name = name.trim() // optimistic
    await supabase.from('collections').update({ name: name.trim() }).eq('id', id)
  }

  async function remove(id: string): Promise<void> {
    collections.value = collections.value.filter((c) => c.id !== id) // optimistic
    await supabase.from('collections').delete().eq('id', id)
  }

  async function addVariant(collectionId: string, variantId: string): Promise<void> {
    const col = collections.value.find((c) => c.id === collectionId)
    if (!col || col.variant_ids.includes(variantId)) return
    col.variant_ids.push(variantId) // optimistic
    await supabase
      .from('collection_variants')
      .insert({ collection_id: collectionId, variant_id: variantId })
  }

  async function removeVariant(collectionId: string, variantId: string): Promise<void> {
    const col = collections.value.find((c) => c.id === collectionId)
    if (col) col.variant_ids = col.variant_ids.filter((id) => id !== variantId) // optimistic
    await supabase
      .from('collection_variants')
      .delete()
      .eq('collection_id', collectionId)
      .eq('variant_id', variantId)
  }

  // ── Queries (sync, work on in-memory data) ─────────────────────────────────

  function hasVariant(collectionId: string, variantId: string): boolean {
    return (
      collections.value.find((c) => c.id === collectionId)?.variant_ids.includes(variantId) ?? false
    )
  }

  function collectionsForVariant(variantId: string): Collection[] {
    return collections.value.filter((c) => c.variant_ids.includes(variantId))
  }

  // ── Import (SettingsPage restore) ─────────────────────────────────────────

  async function importCollections(incoming: Collection[]): Promise<void> {
    const {
      data: { user },
    } = await supabase.auth.getUser()
    if (!user) return

    for (const col of incoming) {
      await supabase
        .from('collections')
        .upsert(
          { id: col.id, user_id: user.id, name: col.name, created_at: col.created_at },
          { onConflict: 'id' },
        )
      if (col.variant_ids.length > 0) {
        await supabase.from('collection_variants').upsert(
          col.variant_ids.map((vid) => ({ collection_id: col.id, variant_id: vid })),
          { onConflict: 'collection_id,variant_id', ignoreDuplicates: true },
        )
      }
    }

    loaded.value = false
    await fetchCollections()
  }

  // ── Auto-fetch on store creation ───────────────────────────────────────────
  void fetchCollections()

  return {
    collections,
    loaded,
    fetchCollections,
    create,
    rename,
    remove,
    addVariant,
    removeVariant,
    hasVariant,
    collectionsForVariant,
    importCollections,
  }
})
