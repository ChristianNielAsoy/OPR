import { ref } from 'vue'
import { supabase } from '@/boot/supabase'

export function useVariantNotes() {
  const noteBody = ref<string | null>(null)
  const noteId = ref<string | null>(null)

  async function fetchNote(variantId: string): Promise<void> {
    const { data } = await supabase
      .from('variant_notes')
      .select('id, body')
      .eq('variant_id', variantId)
      .order('id')
      .limit(1)
      .maybeSingle()
    if (data) {
      noteId.value = (data as { id: string; body: string }).id
      noteBody.value = (data as { id: string; body: string }).body
    } else {
      noteId.value = null
      noteBody.value = null
    }
  }

  async function saveNote(variantId: string, body: string): Promise<void> {
    const {
      data: { session },
    } = await supabase.auth.getSession()
    if (!session?.user) return
    if (noteId.value) {
      await supabase.from('variant_notes').update({ body }).eq('id', noteId.value)
    } else {
      const { data } = await supabase
        .from('variant_notes')
        .insert({ user_id: session.user.id, variant_id: variantId, body })
        .select('id')
        .single()
      if (data) noteId.value = (data as { id: string }).id
    }
    noteBody.value = body
  }

  async function deleteNote(): Promise<void> {
    if (!noteId.value) return
    await supabase.from('variant_notes').delete().eq('id', noteId.value)
    noteBody.value = null
    noteId.value = null
  }

  return { noteBody, noteId, fetchNote, saveNote, deleteNote }
}
