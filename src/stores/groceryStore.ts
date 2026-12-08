import { defineStore } from 'pinia'
import { ref, watch } from 'vue'

const KEY = 'chef_grocery'

export interface GroceryItem {
  name: string
  fromVariant: string
}

export const useGroceryStore = defineStore('grocery', () => {
  const saved = localStorage.getItem(KEY)
  const items = ref<GroceryItem[]>(saved ? (JSON.parse(saved) as GroceryItem[]) : [])
  const ticked = ref<string[]>([])

  function add(name: string, fromVariant: string): void {
    if (!items.value.some((i) => i.name.toLowerCase() === name.toLowerCase())) {
      items.value.push({ name, fromVariant })
    }
  }

  function addMany(names: string[], fromVariant: string): void {
    names.forEach((n) => add(n, fromVariant))
  }

  function remove(name: string): void {
    items.value = items.value.filter((i) => i.name !== name)
    ticked.value = ticked.value.filter((n) => n !== name)
  }

  function clear(): void {
    items.value = []
    ticked.value = []
  }

  function clearTicked(): void {
    items.value = items.value.filter((i) => !ticked.value.includes(i.name))
    ticked.value = []
  }

  function toggle(name: string): void {
    const idx = ticked.value.indexOf(name)
    if (idx === -1) ticked.value.push(name)
    else ticked.value.splice(idx, 1)
  }

  function isTicked(name: string): boolean {
    return ticked.value.includes(name)
  }

  watch(items, (val) => localStorage.setItem(KEY, JSON.stringify(val)), { deep: true })

  return { items, ticked, add, addMany, remove, clear, clearTicked, toggle, isTicked }
})
