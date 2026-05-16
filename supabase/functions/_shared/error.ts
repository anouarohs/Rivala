// v15.D7.012 - Shared error envelope helpers.
//
// Standardizes error responses across all Edge Functions. Replaces the
// per-function ad-hoc error envelopes with a single shape:
//
//   { error: { code: "<UPPER_SNAKE>", details?: { ... } } }
//
// The `code` is a stable enum the client maps to a localized string.
// The optional `details` carries structured context for client-side
// interpolation (e.g. balance / required values for INSUFFICIENT_COINS).

import { corsHeaders } from "./cors.ts";

export function errorResponse(
  code: string,
  status = 400,
  details?: Record<string, unknown>,
): Response {
  const payload: { code: string; details?: Record<string, unknown> } = { code };
  if (details && Object.keys(details).length > 0) {
    payload.details = details;
  }
  return new Response(JSON.stringify({ error: payload }), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

export const HttpStatus = {
  BadRequest: 400,
  Unauthorized: 401,
  Forbidden: 403,
  NotFound: 404,
  Conflict: 409,
  TooManyRequests: 429,
  InternalServerError: 500,
} as const;
