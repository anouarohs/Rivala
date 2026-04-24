// Apple App Store Server API v2 receipt / transaction verification.
//
// Flow:
//   1. Build an ES256 JWT signed with the issuer's P8 private key
//      (env: APPLE_PRIVATE_KEY_P8, APPLE_ISSUER_ID, APPLE_KEY_ID, APPLE_BUNDLE_ID)
//   2. GET /inApps/v1/transactions/{transactionId} on the production host
//      (api.storekit.itunes.apple.com) — or the sandbox host when
//      APPLE_STORE_ENV=sandbox.
//   3. Apple returns { signedTransactionInfo: "<JWS>" }. We decode the JWS
//      payload (JWT body, base64url JSON) WITHOUT verifying Apple's signature
//      chain — we trust the transport because we called Apple's own endpoint
//      over TLS with our authenticated JWT. The edge-function is the trust
//      boundary; the client never sees this call.
//   4. Enforce: inAppOwnershipType='PURCHASED', bundleId matches our app,
//      environment matches APPLE_STORE_ENV (reject Sandbox receipts in prod).
//
// Returns a normalized `AppleTransactionInfo` or throws `AppleVerifyError`
// with a stable `code` the main EF can map to an error-envelope response.

export interface AppleTransactionInfo {
  transactionId: string
  originalTransactionId: string
  productId: string
  bundleId: string
  environment: 'Production' | 'Sandbox'
  inAppOwnershipType: string
  purchaseDate: number // ms epoch
  quantity: number
}

export class AppleVerifyError extends Error {
  public readonly code: string
  public readonly details?: Record<string, unknown>

  constructor(code: string, message?: string, details?: Record<string, unknown>) {
    super(message ?? code)
    this.code = code
    this.details = details
  }
}

const APPLE_HOST_PROD = 'https://api.storekit.itunes.apple.com'
const APPLE_HOST_SANDBOX = 'https://api.storekit-sandbox.itunes.apple.com'

interface AppleEnv {
  privateKeyP8: string
  issuerId: string
  keyId: string
  bundleId: string
  storeEnv: 'production' | 'sandbox'
}

function readEnv(): AppleEnv {
  const privateKeyP8 = Deno.env.get('APPLE_PRIVATE_KEY_P8') ?? ''
  const issuerId = Deno.env.get('APPLE_ISSUER_ID') ?? ''
  const keyId = Deno.env.get('APPLE_KEY_ID') ?? ''
  const bundleId = Deno.env.get('APPLE_BUNDLE_ID') ?? ''
  const storeEnvRaw = (Deno.env.get('APPLE_STORE_ENV') ?? 'production').toLowerCase()

  if (!privateKeyP8 || !issuerId || !keyId || !bundleId) {
    throw new AppleVerifyError(
      'APPLE_CONFIG_MISSING',
      'Missing Apple verification env vars',
      {
        has_private_key: Boolean(privateKeyP8),
        has_issuer_id: Boolean(issuerId),
        has_key_id: Boolean(keyId),
        has_bundle_id: Boolean(bundleId),
      },
    )
  }

  const storeEnv = storeEnvRaw === 'sandbox' ? 'sandbox' : 'production'
  return { privateKeyP8, issuerId, keyId, bundleId, storeEnv }
}

// base64url encode (no padding) — ASCII string or Uint8Array in
function b64urlEncode(input: Uint8Array | string): string {
  const bytes = typeof input === 'string' ? new TextEncoder().encode(input) : input
  let binary = ''
  for (let i = 0; i < bytes.byteLength; i++) binary += String.fromCharCode(bytes[i])
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
}

function b64urlDecode(input: string): Uint8Array {
  const pad = input.length % 4 === 0 ? '' : '='.repeat(4 - (input.length % 4))
  const b64 = input.replace(/-/g, '+').replace(/_/g, '/') + pad
  const binary = atob(b64)
  const out = new Uint8Array(binary.length)
  for (let i = 0; i < binary.length; i++) out[i] = binary.charCodeAt(i)
  return out
}

function stripPemWrapper(pem: string): Uint8Array {
  const body = pem
    .replace(/-----BEGIN [^-]+-----/g, '')
    .replace(/-----END [^-]+-----/g, '')
    .replace(/\s+/g, '')
  const binary = atob(body)
  const bytes = new Uint8Array(binary.length)
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i)
  return bytes
}

async function importEcPrivateKey(pemP8: string): Promise<CryptoKey> {
  const pkcs8 = stripPemWrapper(pemP8)
  return await crypto.subtle.importKey(
    'pkcs8',
    pkcs8,
    { name: 'ECDSA', namedCurve: 'P-256' },
    false,
    ['sign'],
  )
}

async function signAppleJwt(env: AppleEnv): Promise<string> {
  const header = { alg: 'ES256', kid: env.keyId, typ: 'JWT' }
  const now = Math.floor(Date.now() / 1000)
  const payload = {
    iss: env.issuerId,
    iat: now,
    exp: now + 5 * 60, // 5 min, Apple max is 1 hour — stay well under
    aud: 'appstoreconnect-v1',
    bid: env.bundleId,
  }

  const headerEncoded = b64urlEncode(JSON.stringify(header))
  const payloadEncoded = b64urlEncode(JSON.stringify(payload))
  const signingInput = `${headerEncoded}.${payloadEncoded}`

  const key = await importEcPrivateKey(env.privateKeyP8)
  const sigBuf = await crypto.subtle.sign(
    { name: 'ECDSA', hash: { name: 'SHA-256' } },
    key,
    new TextEncoder().encode(signingInput),
  )
  const signature = b64urlEncode(new Uint8Array(sigBuf))
  return `${signingInput}.${signature}`
}

// Decode a JWS payload (second segment) without verifying the signature.
// Apple's signedTransactionInfo is a JWS whose signature chains back to
// Apple's root; we trust the transport because we fetched it from Apple's
// own TLS endpoint with an authenticated JWT.
function decodeJwsPayload(jws: string): unknown {
  const segments = jws.split('.')
  if (segments.length !== 3) {
    throw new AppleVerifyError('APPLE_RESPONSE_MALFORMED', 'JWS did not have 3 segments')
  }
  try {
    const json = new TextDecoder().decode(b64urlDecode(segments[1]))
    return JSON.parse(json)
  } catch (_e) {
    throw new AppleVerifyError('APPLE_RESPONSE_MALFORMED', 'JWS payload was not valid JSON')
  }
}

/**
 * Verify an Apple transaction by `transactionId`.
 *
 * @param transactionId Apple's per-purchase identifier (originalTransactionId
 *   for non-consumable / subscription, transactionId for consumable). For coin
 *   packs (consumable) the client should pass `transactionId`.
 */
export async function verifyAppleTransaction(
  transactionId: string,
): Promise<AppleTransactionInfo> {
  if (!transactionId) {
    throw new AppleVerifyError('APPLE_TRANSACTION_ID_REQUIRED')
  }

  const env = readEnv()
  const jwt = await signAppleJwt(env)
  const host = env.storeEnv === 'sandbox' ? APPLE_HOST_SANDBOX : APPLE_HOST_PROD
  const url = `${host}/inApps/v1/transactions/${encodeURIComponent(transactionId)}`

  let resp: Response
  try {
    resp = await fetch(url, {
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${jwt}`,
        'Accept': 'application/json',
      },
    })
  } catch (e) {
    throw new AppleVerifyError('APPLE_STORE_UNREACHABLE', (e as Error).message)
  }

  if (resp.status === 401 || resp.status === 403) {
    throw new AppleVerifyError('APPLE_AUTH_FAILED', `Apple returned ${resp.status}`, {
      status: resp.status,
    })
  }
  if (resp.status === 404) {
    throw new AppleVerifyError('APPLE_TRANSACTION_NOT_FOUND', 'Apple returned 404', {
      transaction_id: transactionId,
    })
  }
  if (!resp.ok) {
    const body = await resp.text().catch(() => '')
    throw new AppleVerifyError('APPLE_STORE_ERROR', `Apple returned ${resp.status}`, {
      status: resp.status,
      body: body.slice(0, 500),
    })
  }

  let data: { signedTransactionInfo?: string }
  try {
    data = await resp.json()
  } catch (_e) {
    throw new AppleVerifyError('APPLE_RESPONSE_MALFORMED', 'Apple response was not JSON')
  }

  if (!data.signedTransactionInfo) {
    throw new AppleVerifyError(
      'APPLE_RESPONSE_MALFORMED',
      'Apple response missing signedTransactionInfo',
    )
  }

  const payload = decodeJwsPayload(data.signedTransactionInfo) as Record<string, unknown>

  const productId = payload.productId as string | undefined
  const txId = payload.transactionId as string | undefined
  const origTxId = payload.originalTransactionId as string | undefined
  const bundleId = payload.bundleId as string | undefined
  const environment = payload.environment as string | undefined
  const ownership = payload.inAppOwnershipType as string | undefined
  const purchaseDate = payload.purchaseDate as number | undefined
  const quantity = (payload.quantity as number | undefined) ?? 1

  if (!productId || !txId || !bundleId || !environment) {
    throw new AppleVerifyError('APPLE_RESPONSE_MALFORMED', 'Missing required fields in JWS payload')
  }

  if (bundleId !== env.bundleId) {
    throw new AppleVerifyError('APPLE_BUNDLE_ID_MISMATCH', 'Bundle id does not match', {
      expected: env.bundleId,
      got: bundleId,
    })
  }

  const expectedEnvironment = env.storeEnv === 'sandbox' ? 'Sandbox' : 'Production'
  if (environment !== expectedEnvironment) {
    // Reject sandbox receipts when the EF runs in production. This catches
    // the "TestFlight receipt sent to prod" class of attacks / mistakes.
    throw new AppleVerifyError(
      environment === 'Sandbox'
        ? 'APPLE_SANDBOX_RECEIPT_IN_PROD'
        : 'APPLE_ENVIRONMENT_MISMATCH',
      `Expected ${expectedEnvironment} got ${environment}`,
      { expected: expectedEnvironment, got: environment },
    )
  }

  if (ownership && ownership !== 'PURCHASED') {
    throw new AppleVerifyError(
      'APPLE_OWNERSHIP_INVALID',
      `Unexpected inAppOwnershipType=${ownership}`,
      { ownership_type: ownership },
    )
  }

  return {
    transactionId: txId,
    originalTransactionId: origTxId ?? txId,
    productId,
    bundleId,
    environment: environment as 'Production' | 'Sandbox',
    inAppOwnershipType: ownership ?? 'PURCHASED',
    purchaseDate: typeof purchaseDate === 'number' ? purchaseDate : Date.now(),
    quantity,
  }
}
