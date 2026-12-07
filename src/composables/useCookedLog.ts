import { ref } from 'vue'
import { supabase } from '@/boot/supabase'

export interface CookEntry {
  id: string
  cooked_on: string
  rating: number | null
  note: string | null
}

export function useCookedLog() {
  const lastCook = ref<CookEntry | null>(null)

  async function fetchLastCook(variantId: string): Promise<void> {
    const { data } = await supabase
      .from('cooked_log')
      .select('id, cooked_on, rating, note')
      .eq('variant_id', variantId)
      .order('cooked_on', { ascending: false })
      .limit(1)
      .maybeSingle()
    lastCook.value = data as CookEntry | null
  }

  async function logCook(
    variantId: string,
    cookedOn: string,
    rating: number | null,
    note: string,
  ): Promise<boolean> {
    const {
      data: { session },
    } = await supabase.auth.getSession()
    if (!session?.user) return false
    const { data, error } = await supabase
      .from('cooked_log')
      .insert({
        user_id: session.user.id,
        variant_id: variantId,
        cooked_on: cookedOn,
        rating: rating || null,
        note: note.trim() || null,
      })
      .select('id, cooked_on, rating, note')
      .single()
    if (error || !data) return false
    lastCook.value = data as CookEntry
    return true
  }

  return { lastCook, fetchLastCook, logCook }
}
