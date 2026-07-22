import { createClient } from '@supabase/supabase-js'

/**
 * ATENÇÃO: tudo com prefixo VITE_ vai para o bundle público.
 * Só a chave anon/publishable entra aqui. service_role NUNCA.
 * Operação que exige segredo passa por Edge Function.
 */
const url = import.meta.env.VITE_SUPABASE_URL
const anonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

if (!url || !anonKey) {
  throw new Error(
    'VITE_SUPABASE_URL e VITE_SUPABASE_ANON_KEY são obrigatórias. Veja .env.example',
  )
}

export const supabase = createClient(url, anonKey, {
  auth: { persistSession: true, autoRefreshToken: true },
})
