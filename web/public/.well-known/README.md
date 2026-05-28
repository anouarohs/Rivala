# .well-known — Universal Links / App Links

Hosted at `https://rivala.app/.well-known/` for iOS Universal Links + Android App Links handshake.

## Files

### `apple-app-site-association`

iOS Universal Links manifest. Served with `Content-Type: application/json` (no extension, no `.json` suffix per Apple spec).

**6 URL patterns wired:**
- `/r/*` → referral redirect (mobile onboarding with code pre-fill)
- `/match/*` → match detail deep link
- `/u/*` → user profile deep link
- `/tipsters/*` → tipster profile deep link
- `/totw/*` → Tipster of the Week
- `/derby/*` → derby landing → mobile match detail

**TODO before launch (HUMAN-A blocker — App Store account):**
- Replace `TEAM_ID` with the actual Apple Team ID (Developer Portal → Membership)
- Verify bundle ID matches `app.rivala.mobile` (or update if different)
- Test via Apple's validator: <https://search.developer.apple.com/appsearch-validation-tool/>

### `assetlinks.json`

Android App Links manifest. Two entries — one for production keystore, one for debug keystore (so deep links work in dev too).

**TODO before launch (HUMAN-B blocker — Play Store account):**
- Replace `SHA256_FINGERPRINT_PRODUCTION_KEYSTORE` with the production keystore SHA-256
  - Generate via: `keytool -list -v -keystore production.jks -alias rivala`
  - Format: `XX:XX:XX:...` (uppercase, colons)
- Replace `SHA256_FINGERPRINT_DEBUG_KEYSTORE` with the debug keystore SHA-256
  - Default Android Studio debug keystore: `~/.android/debug.keystore`, password `android`
- Verify package name matches `app.rivala.mobile`
- Test via Google's validator: <https://developers.google.com/digital-asset-links/tools/generator>

## Vercel deployment

`web/public/.well-known/` is automatically served at `https://rivala.app/.well-known/*` by Next.js. No custom routing required.

Headers configured in `web/next.config.js`:
```js
headers: async () => [
  {
    source: '/.well-known/apple-app-site-association',
    headers: [{ key: 'Content-Type', value: 'application/json' }],
  },
]
```

(If not already set, add this — Apple requires `application/json` MIME type for the no-extension file.)

## Audit reference

Generated as part of v18.2.11 INC#2 fix (S88 UX matrix §8). Closes the
"Universal Links iOS manquants" entry that would have made
`https://rivala.app/r/{code}` open in Safari instead of the app for
unmatched paths.

## Testing post-deploy

1. iOS device: tap `https://rivala.app/r/TESTCODE` from Mail or Messages → should open app at `/onboarding` with `TESTCODE` pre-filled.
2. Android device: same flow → should open app at `/onboarding`.
3. If app NOT installed: web fallback handles `/r/[code]/page.tsx` (already exists).
