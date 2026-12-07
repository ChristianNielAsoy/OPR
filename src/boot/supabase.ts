import { boot } from 'quasar/wrappers'
import { createClient } from '@supabase/supabase-js'
import type { Database } from '@/types/database'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL as string
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY as string

export const supabase = createClient<Database>(supabaseUrl, supabaseAnonKey)

export default boot(async () => {
  // Auto-sign-in for single-user personal app: reuse existing session or create
  // an anonymous one so reference-table RLS (auth.role() = 'authenticated') passes.
  const { data } = await supabase.auth.getSession()
  if (!data.session) {
    await supabase.auth.signInAnonymously()
  }
})
