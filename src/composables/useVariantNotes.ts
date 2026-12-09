import { ref } from 'vue'
import { supabase } from '@/boot/supabase'

export function useVariantNotes() {
  const noteBody = ref<string | null>(null)
  const noteId = ref<string | null>(null)
  const noteKind = ref<string>('general')

  async function fetchNote(variantId: string): Promise<void> {
    const { data } = await supabase
      .from('variant_notes')
      .select('id, body, kind')
      .eq('variant_id', variantId)
      .eq('resolved', false)
      .order('created_at', { ascending: false })
      .limit(1)
      .maybeSingle()
    if (data) {
      const row = data as { id: string; body: string; kind: string }
      noteId.value = row.id
      noteBody.value = row.body
      noteKind.value = row.kind
    } else {
      noteId.value = null
      noteBody.value = null
      noteKind.value = 'general'
    }
  }

  async function saveNote(variantId: string, body: string, kind = 'general'): Promise<void> {
    const {
      data: { session },
    } = await supabase.auth.getSession()
    if (!session?.user) return
    if (noteId.value) {
      await supabase.from('variant_notes').update({ body, kind }).eq('id', noteId.value)
    } else {
      const { data } = await supabase
        .from('variant_notes')
        .insert({ user_id: session.user.id, variant_id: variantId, body, kind })
        .select('id')
        .single()
      if (data) noteId.value = (data as { id: string }).id
    }
    noteBody.value = body
    noteKind.value = kind
  }

  async function resolveNote(): Promise<void> {
    if (!noteId.value) return
    await supabase.from('variant_notes').update({ resolved: true }).eq('id', noteId.value)
    noteBody.value = null
    noteId.value = null
    noteKind.value = 'general'
  }

  async function deleteNote(): Promise<void> {
    if (!noteId.value) return
    await supabase.from('variant_notes').delete().eq('id', noteId.value)
    noteBody.value = null
    noteId.value = null
    noteKind.value = 'general'
  }

  return { noteBody, noteId, noteKind, fetchNote, saveNote, resolveNote, deleteNote }
}
