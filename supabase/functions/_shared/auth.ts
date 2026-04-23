// Shared auth utilities for Edge Functions

import { createClient, SupabaseClient } from 'https://esm.sh/@supabase/supabase-js@2'

/**
 * Create a Supabase admin client (service_role) from env
 */
export function createAdminClient(): SupabaseClient {
  const supabaseUrl = Deno.env.get('SUPABASE_URL')
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')

  if (!supabaseUrl || !serviceRoleKey) {
    throw new Error('Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY')
  }

  return createClient(supabaseUrl, serviceRoleKey, {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  })
}

/**
 * Create a Supabase client from the user's JWT (respects RLS)
 */
export function createUserClient(req: Request): SupabaseClient {
  const supabaseUrl = Deno.env.get('SUPABASE_URL')
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY')

  if (!supabaseUrl || !anonKey) {
    throw new Error('Missing SUPABASE_URL or SUPABASE_ANON_KEY')
  }

  const authHeader = req.headers.get('Authorization')

  return createClient(supabaseUrl, anonKey, {
    global: {
      headers: authHeader ? { Authorization: authHeader } : {},
    },
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  })
}

/**
 * Get authenticated user from request JWT. Throws if not authenticated.
 */
export async function requireAuth(req: Request): Promise<{ id: string; email?: string }> {
  const client = createUserClient(req)
  const { data: { user }, error } = await client.auth.getUser()

  if (error || !user) {
    throw new Response(JSON.stringify({ error: 'Unauthorized' }), {
      status: 401,
      headers: { 'Content-Type': 'application/json' },
    })
  }

  return { id: user.id, email: user.email }
}

/**
 * Require admin/founder role. Returns user profile or throws.
 */
export async function requireAdmin(
  req: Request,
  adminClient: SupabaseClient
): Promise<{ id: string }> {
  const user = await requireAuth(req)

  const { data: profile, error } = await adminClient
    .from('profiles')
    .select('id, role')
    .eq('id', user.id)
    .single()

  if (error || !profile || profile.role !== 'founder') {
    throw new Response(JSON.stringify({ error: 'Forbidden' }), {
      status: 403,
      headers: { 'Content-Type': 'application/json' },
    })
  }

  return { id: user.id }
}

/**
 * True when the function is called with the Supabase service role JWT.
 * Used for internal Edge Function chaining and scheduled jobs.
 */
export function hasServiceRoleAuth(req: Request): boolean {
  const authHeader = req.headers.get('Authorization') ?? ''
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')

  return Boolean(serviceRoleKey && authHeader === `Bearer ${serviceRoleKey}`)
}

/**
 * Allow internal service-role callers or a founder/admin user JWT.
 */
export async function requireInternalOrAdmin(
  req: Request,
  adminClient: SupabaseClient
): Promise<{ id: string; internal: boolean }> {
  if (hasServiceRoleAuth(req)) {
    return { id: 'service_role', internal: true }
  }

  const admin = await requireAdmin(req, adminClient)
  return { ...admin, internal: false }
}

/**
 * Get a feature flag value from DB
 */
export async function getFeatureFlag<T>(
  client: SupabaseClient,
  key: string,
  defaultValue: T
): Promise<T> {
  const { data } = await client
    .from('feature_flags')
    .select('value')
    .eq('key', key)
    .eq('is_active', true)
    .single()

  if (!data) return defaultValue
  return data.value as T
}
