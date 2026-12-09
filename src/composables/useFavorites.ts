import { ref } from 'vue'
import { supabase } from '@/boot/supabase'

export function useFavorites() {
  const isFav = ref(false)

  async function fetchFav(variantId: string): Promise<void> {
    const { data } = await supabase
      .from('favorites')
      .select('variant_id')
      .eq('variant_id', variantId)
      .maybeSingle()
    isFav.value = !!data
  }

  async function toggleFav(variantId: string): Promise<void> {
    const previous = isFav.value
    isFav.value = !previous // optimistic
    if (previous) {
      const { error } = await supabase.from('favorites').delete().eq('variant_id', variantId)
      if (error) isFav.value = previous // rollback
    } else {
      const {
        data: { session },
      } = await supabase.auth.getSession()
      if (!session?.user) {
        isFav.value = previous // rollback
        return
      }
      const { error } = await supabase
        .from('favorites')
        .insert({ user_id: session.user.id, variant_id: variantId })
      if (error) isFav.value = previous // rollback
    }
  }

  return { isFav, fetchFav, toggleFav }
}
