// Google Play Developer API — in-app product purchase verification.
//
// Flow:
//   1. Read a service-account JSON (env: GOOGLE_SERVICE_ACCOUNT_JSON).
//      Minimum required fields: client_email, private_key, token_uri.
//   2. Sign a JWT assertion (RS256) and exchange it at Google's token endpoint
//      for an OAuth2 access_token (scope:
//      https://www.googleapis.com/auth/androidpublisher).
//   3. Call
//      GET https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{packageName}/purchases/products/{productId}/tokens/{purchaseToken}
//      with `Authorization: Bearer {access_token}`.
//   4. Interpret the response:
//        purchaseState: 0 = Purchased, 1 = Cancelled, 2 = Pending
//        consumptionState: 0 = Yet to be consumed, 1 = Consumed
//        acknowledgementState: 0 = Not acked, 1 = Acked
//      We require purchaseState=0. Consumption/acknowledgement is the client's
//      job (the `in_app_purchase` Flutter plugin handles this via
//      completePurchase()); the EF does NOT consume on behalf of the user —
//      that is a D.3 client responsibility, enforced by LAW-12.
//
// Returns `GoogleTransactionInfo` or throws `GoogleVerifyError` with a stable
// `code` the main EF maps to the outer error envelope.

export interface GoogleTransactionInfo {
  packageName: string
  productId: string
  purchaseToken: string
  orderId: string
  purchaseState: number
  consumptionState: number
  acknowledgementState: number
  purchaseTime: number // ms epoch
  quantity: number
}

export class GoogleVerifyError extends Error {
  public readonly code: string
  public readonly details?: Record<string, unknown>

  constructor(code: string, message?: string, details?: Record<string, unknown>) {
    super(message ?? code)
    this.code = code
    this.details = details
  }
}

const GOOGLE_ANDROIDPUBLISHER = 'https://androidpublisher.googleapis.com'
const GOOGLE_SCOPE = 'https://www.googleapis.com/auth/androidpublisher'

interface ServiceAccount {
  clientEmail: string
  privateKey: string
  tokenUri: string
}

interface GoogleEnv {
  serviceAccount: ServiceAccount
  packageName: string
}

function readEnv(): GoogleEnv {
  const raw = Deno.env.get('GOOGLE_SERVICE_ACCOUNT_JSON') ?? ''
  const packageName = Deno.env.get('GOOGLE_PACKAGE_NAME') ?? ''

  if (!raw || !packageName) {
    throw new GoogleVerifyError('GOOGLE_CONFIG_MISSING', 'Missing Google verification env vars', {
      has_service_account: Boolean(raw),
      has_package_name: Boolean(packageName),
    })
  }

  let parsed: Record<string, string>
  try {
    parsed = JSON.parse(raw)
  } catch (_e) {
    throw new GoogleVerifyError('GOOGLE_CONFIG_MALFORMED', 'GOOGLE_SERVICE_ACCOUNT_JSON is not JSON')
  }

  const clientEmail = parsed.client_email
  const privateKey = parsed.private_key
  const tokenUri = parsed.token_uri || 'https://oauth2.googleapis.com/token'

  if (!clientEmail || !privateKey) {
    throw new GoogleVerifyError(
      'GOOGLE_CONFIG_MALFORMED',
      'Service account JSON missing client_email or private_key',
    )
  }

  return {
    serviceAccount: { clientEmail, privateKey, tokenUri },
    packageName,
  }
}

function b64urlEncode(input: Uint8Array | string): string {
  const bytes = typeof input === 'string' ? new TextEncoder().encode(input) : input
  let binary = ''
  for (let i = 0; i < bytes.byteLength; i++) binary += String.fromCharCode(bytes[i])
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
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

async function importRsaPrivateKey(pem: string): Promise<CryptoKey> {
  const pkcs8 = stripPemWrapper(pem)
  return await crypto.subtle.importKey(
    'pkcs8',
    pkcs8,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  )
}

async function signGoogleAssertion(sa: ServiceAccount): Promise<string> {
  const header = { alg: 'RS256', typ: 'JWT' }
  const now = Math.floor(Date.now() / 1000)
  const claims = {
    iss: sa.clientEmail,
    scope: GOOGLE_SCOPE,
    aud: sa.tokenUri,
    iat: now,
    exp: now + 60 * 60, // 1 hour (Google max)
  }
  const headerEncoded = b64urlEncode(JSON.stringify(header))
  const payloadEncoded = b64urlEncode(JSON.stringify(claims))
  const signingInput = `${headerEncoded}.${payloadEncoded}`

  const key = await importRsaPrivateKey(sa.privateKey)
  const sigBuf = await crypto.subtle.sign(
    { name: 'RSASSA-PKCS1-v1_5' },
    key,
    new TextEncoder().encode(signingInput),
  )
  return `${signingInput}.${b64urlEncode(new Uint8Array(sigBuf))}`
}

async function fetchAccessToken(sa: ServiceAccount): Promise<string> {
  const assertion = await signGoogleAssertion(sa)
  const body = new URLSearchParams({
    grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
    assertion,
  })

  let resp: Response
  try {
    resp = await fetch(sa.tokenUri, {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body,
    })
  } catch (e) {
    throw new GoogleVerifyError('GOOGLE_TOKEN_UNREACHABLE', (e as Error).message)
  }

  if (!resp.ok) {
    const text = await resp.text().catch(() => '')
    throw new GoogleVerifyError('GOOGLE_TOKEN_FAILED', `Token exchange returned ${resp.status}`, {
      status: resp.status,
      body: text.slice(0, 500),
    })
  }

  const data = (await resp.json()) as { access_token?: string }
  if (!data.access_token) {
    throw new GoogleVerifyError('GOOGLE_TOKEN_FAILED', 'Token response missing access_token')
  }
  return data.access_token
}

/**
 * Verify a Google Play in-app product purchase.
 *
 * @param productId  The SKU the client reports was purchased.
 * @param purchaseToken The opaque token Play returns at purchase time.
 */
export async function verifyGooglePurchase(
  productId: string,
  purchaseToken: string,
): Promise<GoogleTransactionInfo> {
  if (!productId) throw new GoogleVerifyError('GOOGLE_PRODUCT_ID_REQUIRED')
  if (!purchaseToken) throw new GoogleVerifyError('GOOGLE_PURCHASE_TOKEN_REQUIRED')

  const env = readEnv()
  const accessToken = await fetchAccessToken(env.serviceAccount)

  const url =
    `${GOOGLE_ANDROIDPUBLISHER}/androidpublisher/v3/applications/` +
    `${encodeURIComponent(env.packageName)}/purchases/products/` +
    `${encodeURIComponent(productId)}/tokens/${encodeURIComponent(purchaseToken)}`

  let resp: Response
  try {
    resp = await fetch(url, {
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${accessToken}`,
        'Accept': 'application/json',
      },
    })
  } catch (e) {
    throw new GoogleVerifyError('GOOGLE_STORE_UNREACHABLE', (e as Error).message)
  }

  if (resp.status === 401 || resp.status === 403) {
    throw new GoogleVerifyError('GOOGLE_AUTH_FAILED', `Google returned ${resp.status}`, {
      status: resp.status,
    })
  }
  if (resp.status === 404) {
    throw new GoogleVerifyError('GOOGLE_PURCHASE_NOT_FOUND', 'Google returned 404', {
      product_id: productId,
    })
  }
  if (!resp.ok) {
    const body = await resp.text().catch(() => '')
    throw new GoogleVerifyError('GOOGLE_STORE_ERROR', `Google returned ${resp.status}`, {
      status: resp.status,
      body: body.slice(0, 500),
    })
  }

  let data: Record<string, unknown>
  try {
    data = await resp.json()
  } catch (_e) {
    throw new GoogleVerifyError('GOOGLE_RESPONSE_MALFORMED', 'Google response was not JSON')
  }

  const purchaseState = (data.purchaseState as number | undefined) ?? -1
  const consumptionState = (data.consumptionState as number | undefined) ?? 0
  const acknowledgementState = (data.acknowledgementState as number | undefined) ?? 0
  const orderId = (data.orderId as string | undefined) ?? ''
  const purchaseTimeMillisRaw = data.purchaseTimeMillis as string | number | undefined
  const purchaseTime =
    typeof purchaseTimeMillisRaw === 'string'
      ? Number.parseInt(purchaseTimeMillisRaw, 10)
      : typeof purchaseTimeMillisRaw === 'number'
        ? purchaseTimeMillisRaw
        : Date.now()
  const quantity = (data.quantity as number | undefined) ?? 1

  if (purchaseState !== 0) {
    // 1 = Cancelled, 2 = Pending. Both are non-credit states.
    throw new GoogleVerifyError('GOOGLE_PURCHASE_STATE_INVALID', 'Purchase not in Purchased state', {
      purchase_state: purchaseState,
    })
  }

  if (!orderId) {
    throw new GoogleVerifyError(
      'GOOGLE_RESPONSE_MALFORMED',
      'Purchased state but orderId is missing',
    )
  }

  return {
    packageName: env.packageName,
    productId,
    purchaseToken,
    orderId,
    purchaseState,
    consumptionState,
    acknowledgementState,
    purchaseTime,
    quantity,
  }
}
