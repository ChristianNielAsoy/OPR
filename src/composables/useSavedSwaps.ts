import { ref } from 'vue'
import { supabase } from '@/boot/supabase'

export function useSavedSwaps() {
  const savedSwaps = ref<Record<string, string>>({})

  async function fetchSavedSwaps(ingredientIds: string[]): Promise<void> {
    if (!ingredientIds.length) return
    const { data } = await supabase
      .from('saved_swaps')
      .select('ingredient_id, substitute_id')
      .in('ingredient_id', ingredientIds)
    savedSwaps.value = {}
    for (const row of (data ?? []) as { ingredient_id: string; substitute_id: string }[]) {
      savedSwaps.value[row.ingredient_id] = row.substitute_id
    }
  }

  async function saveSwap(ingredientId: string, substituteId: string): Promise<void> {
    const { data: authData } = await supabase.auth.getUser()
    const user = authData.user
    if (!user) return
    await supabase
      .from('saved_swaps')
      .upsert(
        { user_id: user.id, ingredient_id: ingredientId, substitute_id: substituteId },
        { onConflict: 'user_id,ingredient_id' },
      )
    savedSwaps.value[ingredientId] = substituteId
  }

  async function removeSavedSwap(ingredientId: string): Promise<void> {
    await supabase.from('saved_swaps').delete().eq('ingredient_id', ingredientId)
    delete savedSwaps.value[ingredientId]
  }

  return { savedSwaps, fetchSavedSwaps, saveSwap, removeSavedSwap }
}
