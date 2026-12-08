import { defineStore } from 'pinia'
import { ref, watch } from 'vue'

export interface Collection {
  id: string
  name: string
  variant_ids: string[]
  created_at: string
}

const KEY = 'chef_collections'

function load(): Collection[] {
  try {
    const raw = localStorage.getItem(KEY)
    return raw ? (JSON.parse(raw) as Collection[]) : []
  } catch {
    return []
  }
}

export const useCollectionsStore = defineStore('collections', () => {
  const collections = ref<Collection[]>(load())

  watch(collections, (val) => localStorage.setItem(KEY, JSON.stringify(val)), { deep: true })

  function create(name: string): Collection {
    const col: Collection = {
      id: crypto.randomUUID(),
      name: name.trim(),
      variant_ids: [],
      created_at: new Date().toISOString(),
    }
    collections.value.push(col)
    return col
  }

  function rename(id: string, name: string): void {
    const col = collections.value.find((c) => c.id === id)
    if (col) col.name = name.trim()
  }

  function remove(id: string): void {
    collections.value = collections.value.filter((c) => c.id !== id)
  }

  function addVariant(collectionId: string, variantId: string): void {
    const col = collections.value.find((c) => c.id === collectionId)
    if (col && !col.variant_ids.includes(variantId)) col.variant_ids.push(variantId)
  }

  function removeVariant(collectionId: string, variantId: string): void {
    const col = collections.value.find((c) => c.id === collectionId)
    if (col) col.variant_ids = col.variant_ids.filter((id) => id !== variantId)
  }

  function hasVariant(collectionId: string, variantId: string): boolean {
    return (
      collections.value.find((c) => c.id === collectionId)?.variant_ids.includes(variantId) ?? false
    )
  }

  function collectionsForVariant(variantId: string): Collection[] {
    return collections.value.filter((c) => c.variant_ids.includes(variantId))
  }

  return {
    collections,
    create,
    rename,
    remove,
    addVariant,
    removeVariant,
    hasVariant,
    collectionsForVariant,
  }
})
