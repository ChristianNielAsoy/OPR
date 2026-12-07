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
    if (isFav.value) {
      await supabase.from('favorites').delete().eq('variant_id', variantId)
      isFav.value = false
    } else {
      const {
        data: { session },
      } = await supabase.auth.getSession()
      if (!session?.user) return
      await supabase.from('favorites').insert({ user_id: session.user.id, variant_id: variantId })
      isFav.value = true
    }
  }

  return { isFav, fetchFav, toggleFav }
}
