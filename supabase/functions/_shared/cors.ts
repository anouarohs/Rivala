// Shared CORS headers for all Edge Functions

export const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
}

/**
 * Handle CORS preflight request
 */
export function handleCors(req: Request): Response | null {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }
  return null
}

/**
 * Create a JSON response with CORS headers
 */
export function jsonResponse(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      ...corsHeaders,
      'Content-Type': 'application/json',
    },
  })
}

/**
 * Create an error response with CORS headers.
 *
 * Legacy shape: { error: "<plain string>" }. Other Edge Functions still use it.
 * New code should prefer errorCodeResponse() so that clients can localize the
 * message from the stable `code`.
 */
export function errorResponse(message: string, status = 400): Response {
  return jsonResponse({ error: message }, status)
}

/**
 * Create an error response with a stable machine-readable code.
 *
 * Shape: { error: { code: "INSUFFICIENT_COINS", details?: { ... } } }
 *
 * `code` must be SCREAMING_SNAKE_CASE and part of the documented per-function
 * error enum (see docs/API_CONTRACTS.md). `details` is optional structured
 * context the client can interpolate into a localized string.
 *
 * The server MUST NOT localize error messages — the client owns user locale.
 */
export function errorCodeResponse(
  code: string,
  status = 400,
  details?: Record<string, unknown>,
): Response {
  const payload: { code: string; details?: Record<string, unknown> } = { code }
  if (details && Object.keys(details).length > 0) {
    payload.details = details
  }
  return jsonResponse({ error: payload }, status)
}
