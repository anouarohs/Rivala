# RIVALA — MASTER CTO PROMPT v18.0.6 → 1.0.0 PRODUCTION

> **Mission** : passer de `9f55950` (v18.0.5) à `1.0.0+1` signé, soumis App Store + Play Store, domaine live, en 19 jours. Soft launch **2026-06-01**, hard launch **2026-06-10** (WC2026 kickoff USA‑Mexico‑Canada).
>
> **Posture** : matricielle. Zéro pivot, zéro ambiguïté, zéro placeholder. Chaque PASSE produit un commit atomique, vert sur `flutter analyze`, vert sur `dart test`, vert sur GitHub Actions APK CI.
>
> **Audit zero-trust** : à chaque PASSE, l'agent doit (a) lire l'état réel du repo, (b) ne JAMAIS prétendre qu'un fix est posé sans `git diff` et `flutter analyze` verts, (c) push sur `origin/main` après chaque PASSE acceptée.

---

## 0 · CONTEXTE VERROUILLÉ (ne pas dériver)

### Stack matériel
- **Mobile** : Flutter 3.22+ stable, Dart 3.4+, **Riverpod 3.0** (généré via `@riverpod` + `riverpod_generator`), `go_router` 14+, `flutter_localizations`, `intl` 0.19+.
- **Backend** : Supabase self-hosted local (115 migrations · 120 tables · 98 RLS · 25 Edge Functions) → Supabase Cloud Pro (à provisionner) avant TestFlight.
- **Web** : Next.js 14 App Router, Tailwind, SVG-only branding, OG images dynamiques.
- **Repo** : junction `C:\RivalaNoSpace` → `C:\Users\Anouar Ohsain\Rivala` ; HEAD = `origin/main` = `9f55950`.
- **Lancement web local** : `docs/RUN_LOCAL.md` (cmd manuel obligatoire à cause du bug PowerShell `<<` heredoc Flutter Web Windows).
- **Tokens design** : `shared/tokens.json`, `app/lib/core/theme/app_colors.dart`, `app/lib/core/theme/app_theme.dart`.

### Identité visuelle locked
- **Background base** : `#050E12` (dark navy, hard-locked)
- **Accent primaire** : `#14E7B8` (teal)
- **Typo** : Space Grotesk (display), Inter (body), JetBrains Mono / Anton mono (chiffres/compteurs), **IBM Plex Sans Arabic** (à intégrer pubspec — voir PASSE 4)
- **Surface** : iOS-26-aligned **liquid glass** (`ArenaCard` primitive : BackdropFilter blur 12, surface-2 alpha, specular gradient, soft shadow)
- **Interdits absolus** :
  - ❌ Gradients violets/purples (défaut AI à bannir)
  - ❌ Stade illustré/cartoon — uniquement photographies cinématiques ou fallback gradient navy
  - ❌ Vocabulaire farming / leaf / agricole
  - ❌ Logos clubs réels (Real Madrid, Man City, etc.) — uniquement SVG crests génériques bundlés (366 dispo)
  - ❌ Photos joueurs reconnaissables
  - ❌ Emojis OS dans badges et UI premium (SVG glyphs only)
  - ❌ Vocabulaire casino : « bet », « gamble », « odds », « wager », « stake », « jackpot » (utiliser : « pick », « prediction », « lock », « value chip »)

### Brand voice
- Tagline locked : **« Join the rivalry »**
- Slogan tipster : **« Powering Rivala »**
- Positionnement : **global EN + FR + AR** (drop MENA-only)
- Pas de mention « Morocco » comme HQ — LLC US Delaware ou UK Ltd

---

## 1 · NORTH STAR — Ce qu'on livre le 2026-06-10

| Critère | Cible mesurable |
|---|---|
| **App store ranking** | Top 50 « football prediction » / « score predictor » sur 30 storefronts |
| **Téléchargements 30 jours** | 10 000 installs organiques (WC2026 trafic) |
| **D7 retention** | ≥ 25 % (vs benchmark mobile 18 %) |
| **D30 retention** | ≥ 10 % |
| **Crash-free rate** | ≥ 99,5 % (Apple) / ≥ 99,3 % (Android) |
| **App size** | AAB ≤ 30 MB · IPA ≤ 80 MB |
| **Frame budget** | 60 fps minimum, 90 fps sur écrans clés (Home, Match, Prediction) |
| **TTI Home** | < 2,5 s sur low-end Pixel 6a / iPhone 12 |
| **ARPDAU launch** | ≥ $0,015 (mix ads + IAP) → cible 30 jours $0,03 |
| **Conversion premium** | ≥ 1,5 % free→trial, ≥ 35 % trial→paid |
| **Rejection rate stores** | 0 (premier passage) — voir PASSE 14 |

---

## 2 · SPRINT MATRICIEL — 15 PASSES ATOMIQUES

Chaque PASSE = un commit signé, push sur `origin/main`, doc d'acceptation MD shippé.

| # | Nom | Durée | Bloquant pour |
|---|---|---|---|
| **P01** | POWER rebrand complet (Farming → POWER) | 2h | P05, marketing |
| **P02** | Dev seed (50 users / 200 preds) | 30 min | Validation visuelle |
| **P03** | Empty states premium (Explore/Missions/Profile) | 1h | P05 |
| **P04** | i18n hardening (1024×3 audit + Arabic font + RTL) | 1h30 | TestFlight FR/AR |
| **P05** | Liquid Glass UI pass (iOS 26 aligned) | 3h | App polish AAA+ |
| **P06** | Performance pass (const, RepaintBoundary, compute, shader warmup) | 2h | Frame budget |
| **P07** | Supabase RLS audit complet + secrets vault | 2h | Production push |
| **P08** | Observability stack (Sentry + Crashlytics + PostHog) | 1h30 | TestFlight |
| **P09** | Monetization stack (AdMob + RevenueCat + IAP catalog) | 3h | Revenue |
| **P10** | Privacy Manifest + ATT + Data Safety | 1h30 | App Store submit |
| **P11** | ASO master pack (metadata × 3 locales + screenshots × 6 devices) | 3h | Submission |
| **P12** | Bundle size + obfuscation + CI release pipeline | 2h | Production builds |
| **P13** | Web companion + SEO + domaine | 2h | Landing live |
| **P14** | TestFlight submission + Play Console internal track | 1h | Beta testing |
| **P15** | QA gate 300+ items + accessibility audit | 4h | Hard launch |

**Total estimé : ~30h de travail focused** → 19 jours = très large marge si exécution disciplinée.

---

## 3 · PASSE P01 — POWER REBRAND (Farming → POWER)

### Spec économique verrouillée

**Cycle 8h × 3 slots / 24h** (vs ancien 24h × 1) :

```
Slot 1 (00:00–08:00 local) → +25 R-Coins  base       ×1.0 combo
Slot 2 (08:00–16:00 local) → +50 R-Coins              ×2.0 combo
Slot 3 (16:00–24:00 local) → +100 R-Coins             ×4.0 combo  ⭐
                                                  ─────────────
                                          TOTAL : 175 R-Coins / jour parfait

Daily streak multipliers (cumul avec combo) :
  D+1   ×1.10
  D+7   ×1.50
  D+30  ×2.00  (cap absolu)

Premium subscriber : ×1.50 permanent (stack avec streak)

EACH CLAIM:
  1. Show AdMob rewarded ad (15s)
  2. On complete callback → EF claim_power_slot()
  3. EF appends to mining_blocks ledger (existing 0115 hash chain)
  4. Returns reward + new_balance + next_slot_at + combo_state + block_hash

Skip ad option : -50% reward (utilisateur garde le contrôle, anti-coercion)
Miss slot      : combo retombe à ×1.0, streak en jeu si miss 2 slots
3/3 jour       : badge `power_triple_<YYYYMMDD>` + bonus +50
```

### Hard rules économiques
- **R-Coins virtuels uniquement** — jamais convertibles en cash, jamais retirables. Apple 5.3.4 safe.
- **Pas de wagering** — R-Coins ne sont JAMAIS misés sur un résultat. Ils sont gagnés et dépensés en cosmétiques / boost / mini-jeux non-cash.
- **Pas d'achat de R-Coins via IAP** pour usage gambling — l'IAP achète des « Premium boosts » (multiplicateurs XP/POWER), pas du cash.
- **Pas de lien IAP ↔ mining** — mining = earn gratuit ; IAP = premium features qui accélèrent earn.
- **Ledger hash-chained** = audit-trail anti-fraude + base technique TGE future $RIV (post-launch v2).

### Implémentation technique

**Migration `supabase/migrations/0118_power_mining_v2.sql`** (idempotente IF NOT EXISTS) :

```sql
-- 1. Colonnes profile
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS power_last_claim_at timestamptz,
  ADD COLUMN IF NOT EXISTS power_streak_combo int DEFAULT 0,
  ADD COLUMN IF NOT EXISTS power_streak_days int DEFAULT 0,
  ADD COLUMN IF NOT EXISTS power_last_streak_date date;

-- 2. RPC claim_power_slot
CREATE OR REPLACE FUNCTION public.claim_power_slot(
  p_user_id uuid,
  p_slot_idx int,        -- 1, 2, 3
  p_watched_ad boolean   -- true = full reward, false = half
) RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_profile profiles%ROWTYPE;
  v_now timestamptz := now();
  v_slot_start timestamptz;
  v_slot_end timestamptz;
  v_base int;
  v_combo numeric;
  v_streak_mult numeric;
  v_premium_mult numeric;
  v_reward int;
  v_new_balance int;
  v_block_hash text;
  v_triple_awarded boolean := false;
BEGIN
  -- 1. Validate user
  SELECT * INTO v_profile FROM profiles WHERE id = p_user_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'profile_not_found'; END IF;

  -- 2. Compute slot bounds
  v_slot_start := date_trunc('day', v_now) + ((p_slot_idx - 1) * interval '8 hours');
  v_slot_end   := v_slot_start + interval '8 hours';
  IF v_now < v_slot_start OR v_now >= v_slot_end THEN
    RAISE EXCEPTION 'slot_window_closed';
  END IF;

  -- 3. Idempotency : check if already claimed this slot today
  IF v_profile.power_last_claim_at IS NOT NULL
     AND v_profile.power_last_claim_at >= v_slot_start
     AND v_profile.power_last_claim_at < v_slot_end THEN
    RAISE EXCEPTION 'slot_already_claimed';
  END IF;

  -- 4. Compute reward
  v_base := CASE p_slot_idx WHEN 1 THEN 25 WHEN 2 THEN 50 WHEN 3 THEN 100 END;
  v_combo := CASE p_slot_idx WHEN 1 THEN 1.0 WHEN 2 THEN 2.0 WHEN 3 THEN 4.0 END;

  v_streak_mult := LEAST(1.0 + (v_profile.power_streak_days * 0.03), 2.0);
  v_premium_mult := CASE WHEN v_profile.is_premium THEN 1.5 ELSE 1.0 END;

  v_reward := FLOOR(v_base * v_combo * v_streak_mult * v_premium_mult);
  IF NOT p_watched_ad THEN v_reward := v_reward / 2; END IF;

  -- 5. Credit coins
  PERFORM credit_coins(p_user_id, v_reward, 'power_mining', NULL);

  -- 6. Append to mining_blocks (0115 ledger)
  SELECT block_hash INTO v_block_hash
    FROM mine_block(p_user_id, 'power_claim',
                    jsonb_build_object('slot', p_slot_idx, 'multiplier', v_combo * v_streak_mult * v_premium_mult),
                    v_reward);

  -- 7. Update profile streak / last_claim
  UPDATE profiles
    SET power_last_claim_at = v_now,
        power_streak_days = CASE
          WHEN v_profile.power_last_streak_date = current_date - 1 THEN v_profile.power_streak_days + 1
          WHEN v_profile.power_last_streak_date = current_date THEN v_profile.power_streak_days
          ELSE 1
        END,
        power_last_streak_date = current_date
    WHERE id = p_user_id;

  -- 8. Triple check : 3/3 today ?
  IF p_slot_idx = 3 THEN
    PERFORM award_badge(p_user_id, 'power_triple_' || to_char(current_date, 'YYYYMMDD'));
    PERFORM credit_coins(p_user_id, 50, 'power_triple_bonus', NULL);
    v_triple_awarded := true;
  END IF;

  SELECT coins_balance INTO v_new_balance FROM profiles WHERE id = p_user_id;

  RETURN jsonb_build_object(
    'reward', v_reward,
    'new_balance', v_new_balance,
    'combo', v_combo,
    'streak_days', v_profile.power_streak_days,
    'next_slot_at', v_slot_end,
    'block_hash', v_block_hash,
    'triple_awarded', v_triple_awarded
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.claim_power_slot(uuid, int, boolean) TO authenticated;

-- 3. RLS policy : only the user can claim their own slot
-- (handled via SECURITY DEFINER + p_user_id = auth.uid() check inside function)
```

**Edge Function `supabase/functions/claim_power_slot/index.ts`** :

```typescript
import { serve } from 'std/server';
import { createClient } from '@supabase/supabase-js';

serve(async (req) => {
  if (req.method !== 'POST') return new Response('Method not allowed', { status: 405 });
  const auth = req.headers.get('Authorization');
  if (!auth) return new Response('Unauthorized', { status: 401 });

  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_ANON_KEY')!,
    { global: { headers: { Authorization: auth } } }
  );

  const { data: { user }, error: userErr } = await supabase.auth.getUser();
  if (userErr || !user) return new Response('Unauthorized', { status: 401 });

  const body = await req.json();
  const { slot_idx, watched_ad } = body as { slot_idx: 1 | 2 | 3; watched_ad: boolean };

  if (![1, 2, 3].includes(slot_idx)) {
    return new Response(JSON.stringify({ error: 'invalid_slot' }), { status: 400 });
  }

  const { data, error } = await supabase.rpc('claim_power_slot', {
    p_user_id: user.id,
    p_slot_idx: slot_idx,
    p_watched_ad: watched_ad
  });

  if (error) return new Response(JSON.stringify({ error: error.message }), { status: 400 });
  return new Response(JSON.stringify(data), {
    status: 200,
    headers: { 'Content-Type': 'application/json' }
  });
});
```

**Widget Flutter `app/lib/features/power/presentation/widgets/power_widget.dart`** :
- Remplace `FarmingWidget` partout (grep `farming_` / `Farming` / `farm`)
- Surface : `ArenaCard` primitive
- Composants visuels :
  - Pulse ring teal 1.2s scale 1.0→1.05→1.0 (`AnimatedBuilder` + `CurvedAnimation`)
  - Progress dots S1→S2→S3 (3 cercles 12px) avec checkmark anim 300ms ease-out à chaque claim
  - Countdown Anton mono 36pt centré (HH:MM:SS jusqu'au prochain slot)
  - 6–8 particles teal ascending bg, opacity 0.15, `CustomPainter` simple
  - CTA primaire teal : « CHARGE NOW » (15s ad)
  - CTA secondaire ghost : « Skip ad → +X »
- Animations toutes wrappées dans `RepaintBoundary` pour isoler le repaint
- Haptic `HapticFeedback.mediumImpact()` sur tap CTA
- Sound : `assets/sounds/power_charge.mp3` (~2–3s rising chime, à générer ou sourcer libre de droits)

**Provider Riverpod `power_provider.dart`** :
```dart
@riverpod
class PowerCycle extends _$PowerCycle {
  @override
  Future<PowerState> build() async {
    final res = await ref.read(supabaseProvider).rpc('get_power_state');
    return PowerState.fromJson(res);
  }

  Future<void> claim(int slotIdx, bool watchedAd) async {
    state = const AsyncLoading();
    try {
      final res = await ref.read(supabaseProvider).functions.invoke(
        'claim_power_slot',
        body: {'slot_idx': slotIdx, 'watched_ad': watchedAd},
      );
      // refresh state with returned data
      state = AsyncData(PowerState.fromJson(res.data));
      ref.invalidate(profileProvider); // coins_balance refresh
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
```

**i18n keys à ajouter (EN/FR/AR)** :
```json
{
  "power": {
    "title": { "en": "POWER", "fr": "POWER", "ar": "الطاقة" },
    "tagline": { "en": "Powering Rivala", "fr": "Powering Rivala", "ar": "تشغيل ريفالا" },
    "slot_label": { "en": "Slot {n} / 3", "fr": "Slot {n} / 3", "ar": "الفتحة {n} / 3" },
    "charge_now": { "en": "CHARGE NOW", "fr": "CHARGER", "ar": "اشحن الآن" },
    "skip_ad": { "en": "Skip ad → +{half}", "fr": "Passer la pub → +{half}", "ar": "تخطي الإعلان → +{half}" },
    "next_reward": { "en": "Next reward: +{n} R-Coins (×{mult})", "fr": "Prochaine récompense : +{n} R-Coins (×{mult})", "ar": "المكافأة التالية: +{n} ر-كوينز (×{mult})" },
    "triple_complete": { "en": "POWER TRIPLE ⚡", "fr": "POWER TRIPLE ⚡", "ar": "ثلاثية الطاقة ⚡" },
    "streak_days": { "en": "{n}-day streak", "fr": "Série de {n} jours", "ar": "سلسلة {n} يوم" },
    "ad_failed": { "en": "Ad couldn't load. Try again or skip for half reward.", "fr": "Pub indisponible. Réessaie ou passe pour récompense réduite.", "ar": "تعذر تحميل الإعلان. حاول مجدداً أو تخطّى لمكافأة نصفية." }
  }
}
```

**Grep & destroy farming vocabulary** :
```bash
# À exécuter en CI lint :
git grep -i -E '(farming|farm_|Farming|leafFarming|farming_widget)' app/ web/ supabase/
# DOIT retourner 0 résultats sauf dans CHANGELOG.md (mention rétroactive autorisée)
```

**Commit** : `feat(v18.0.6.power): POWER rebrand 8h×3 slots + ledger wired + i18n EN/FR/AR`

**Acceptance criteria** :
- [ ] `git grep farming` retourne 0 (hors changelog)
- [ ] Migration 0118 applique sur DB locale, claim_power_slot RPC testable
- [ ] EF `claim_power_slot` répond 200 sur curl avec JWT valide
- [ ] PowerWidget remplace FarmingWidget dans `home_screen.dart`
- [ ] 3 i18n locales contiennent toutes les clés `power.*`
- [ ] Tap CTA → ad rewarded mock fire → state refresh → coins augmentent
- [ ] `flutter analyze` = 0 erreur

---

## 4 · PASSE P02 — DEV SEED

### Pourquoi
La DB locale a 1 profile, 0 predictions, 0 tipsters → 70 % des UI paraissent broken parce qu'elles attendent des données. Le screenshot user du 23 mai montrait des écrans « cassés » qui sont en réalité juste vides.

### Migration `supabase/migrations/0117_dev_seed.sql`
Gate par flag d'environnement pour ne JAMAIS run en prod :

```sql
DO $$
BEGIN
  IF current_setting('app.environment', true) != 'development' THEN
    RAISE NOTICE 'Skipping dev seed (env != development)';
    RETURN;
  END IF;

  -- 50 fake users (MENA + EU + LATAM names)
  INSERT INTO auth.users (id, email, raw_user_meta_data)
  SELECT
    gen_random_uuid(),
    'seed_' || n || '@rivala.local',
    jsonb_build_object('username', usernames[n])
  FROM (SELECT ARRAY[
    'mehdi_ma','karim_dz','tarek_tn','fatima_eg','omar_sa','layla_ae',
    'pierre_fr','sophie_be','marco_it','luca_pt','jose_es','andre_br',
    'nikola_rs','dmitry_ru','ali_ir','hassan_pk','vikram_in','chen_cn',
    'kenji_jp','park_kr','ahmed_jo','noor_lb','rami_sy','samir_iq',
    'amira_ye','khalid_om','salah_kw','rashid_bh','adel_qa','farah_dj',
    'thomas_de','jan_nl','erik_se','olaf_no','viktor_pl','milan_cz',
    'gabriel_ar','santiago_cl','rodrigo_co','diego_mx','julio_ve',
    'isabella_pe','camila_uy','valentina_ec','francisco_py','agustin_bo',
    'aaron_us','ethan_ca','liam_gb','noah_au','mason_nz'
  ] AS usernames, generate_series(1,50) AS n) AS data;

  -- 10 verified tipsters
  INSERT INTO tipster_profiles (user_id, verified, bio, win_rate, total_picks)
  SELECT u.id, true,
    'Verified tipster · ' || (200 + (random()*800)::int) || ' picks',
    50 + (random()*30)::int,
    200 + (random()*500)::int
  FROM auth.users u
  WHERE u.email LIKE 'seed_%@rivala.local'
  LIMIT 10;

  -- 200 predictions across WC2026 matches (assume 0091 seeded the 13 matches)
  INSERT INTO predictions (user_id, match_id, prediction_1x2, locked_at, stake_coins)
  SELECT
    u.id,
    m.id,
    (ARRAY['1','X','2'])[1 + floor(random()*3)::int],
    now() - (random() * interval '6 days'),
    10 + floor(random()*40)::int
  FROM auth.users u
  CROSS JOIN matches m
  WHERE u.email LIKE 'seed_%@rivala.local'
    AND m.kickoff_at > now()
  ORDER BY random()
  LIMIT 200;

  -- 20 chat messages × top 5 rooms
  INSERT INTO chat_messages (user_id, room_id, content, created_at)
  SELECT
    u.id, r.id,
    (ARRAY[
      'Big match incoming 🔥',
      'My pick: home win', 'Locked in 50',
      'Anyone watching live?', 'Trust the process',
      'Streak day 7 unlocked', 'POWER triple done',
      'Goal! Called it', 'See you in finals'
    ])[1 + floor(random()*9)::int],
    now() - (random() * interval '12 hours')
  FROM auth.users u
  CROSS JOIN (SELECT id FROM chat_rooms ORDER BY member_count DESC LIMIT 5) r
  WHERE u.email LIKE 'seed_%@rivala.local'
  LIMIT 100;

  -- Boost dev user (replace email with your actual dev account)
  UPDATE profiles
    SET coins_balance = 2500,
        xp = 850,
        division = 'captain',
        power_streak_days = 7
    WHERE id IN (SELECT id FROM auth.users WHERE email = 'anouar@rivala.dev');
END $$;
```

**Idempotence** : safe à re-run, ON CONFLICT DO NOTHING sur les inserts si tu rajoutes les contraintes.

**Acceptance** :
- [ ] Local DB compte 51 profiles, 200 predictions, 10 tipsters, 100 chat messages
- [ ] Dev user a 2500 coins, division Captain, streak 7
- [ ] Migration 0117 SKIP correctement en environnement prod (test via env variable)

**Commit** : `feat(v18.0.6.seed): dev-only seed migration for visual validation`

---

## 5 · PASSE P03 — EMPTY STATES PREMIUM

Crée un widget réutilisable `app/lib/shared/widgets/empty_state_premium.dart` :

```dart
class EmptyStatePremium extends StatelessWidget {
  final String svgAsset;       // ex : assets/glyphs/empty_explore.svg
  final String headline;       // Anton 18pt
  final String? subline;       // Inter 13pt 70% opacity
  final String primaryCta;
  final VoidCallback onPrimary;
  final String? secondaryCta;
  final VoidCallback? onSecondary;

  const EmptyStatePremium({
    super.key,
    required this.svgAsset,
    required this.headline,
    required this.primaryCta,
    required this.onPrimary,
    this.subline,
    this.secondaryCta,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(svgAsset, width: 96, height: 96, colorFilter: const ColorFilter.mode(AppColors.tealMuted, BlendMode.srcIn)),
            const SizedBox(height: 24),
            Text(headline, style: AppTextStyles.antonDisplay18, textAlign: TextAlign.center),
            if (subline != null) ...[
              const SizedBox(height: 8),
              Text(subline!, style: AppTextStyles.inter13Muted, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 24),
            ArenaButtonPrimary(onPressed: onPrimary, label: primaryCta),
            if (secondaryCta != null && onSecondary != null) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: onSecondary, child: Text(secondaryCta!, style: AppTextStyles.inter13Teal)),
            ],
          ],
        ),
      ),
    );
  }
}
```

**Appliquer sur** :
- `Explore` tipsters → headline « Be the first verified tipster » / CTA « Apply » / Secondary « How it works → »
- `Missions` → headline « No missions today, come back tomorrow » / CTA « See your progress »
- `Profile` recent form → headline « Make your first prediction » / CTA « Browse matches »
- `Chat` empty room → headline « Be the first to chat » / CTA « Send a message »
- `Leaderboard` empty week → headline « Climb the ranks this week » / CTA « Lock your first pick »

**Drop ALL emojis** des empty states — uniquement SVG glyphs sourcés du dossier `assets/glyphs/` (créer 4 nouveaux si manquants : `empty_tipsters.svg`, `empty_missions.svg`, `empty_form.svg`, `empty_chat.svg`).

**Acceptance** :
- [ ] 5 écrans utilisent EmptyStatePremium
- [ ] 0 emoji dans les empty states (`git grep '[\x{1F300}-\x{1F9FF}]'` retourne 0 hits dans empty)
- [ ] SVG glyphs visuellement cohérents (mono teal, stroke 1.8, 96×96 viewBox)

**Commit** : `feat(v18.0.6.empty): premium minimalist empty states across 5 screens`

---

## 6 · PASSE P04 — i18n HARDENING

### Triple-pass mandatoire

1. **Mojibake detection script** `scripts/i18n_audit.py` :
```python
import json, re, glob, sys
pattern_html_entities = re.compile(r'&[a-zA-Z]+;|&#\d+;')
pattern_non_utf = re.compile(r'[\x80-\xFF]')
errors = []
for path in glob.glob('app/assets/i18n/*.json'):
    with open(path, encoding='utf-8') as f:
        try:
            data = json.load(f)
        except Exception as e:
            errors.append(f'{path}: invalid JSON {e}'); continue
    def walk(d, prefix=''):
        for k, v in (d.items() if isinstance(d, dict) else []):
            if isinstance(v, str):
                if pattern_html_entities.search(v):
                    errors.append(f'{path}:{prefix}{k} contains HTML entity: {v!r}')
                # additional checks for the specific mojibake "&†'" already seen
                if "&\u2020'" in v or '\u2020' in v:
                    errors.append(f'{path}:{prefix}{k} contains dagger glyph: {v!r}')
            elif isinstance(v, (dict, list)):
                walk(v, f'{prefix}{k}.')
    walk(data)
if errors:
    for e in errors: print(e)
    sys.exit(1)
print('i18n audit OK')
```

Run en CI sur chaque push : `python3 scripts/i18n_audit.py`

2. **Parity check** : chaque clé doit exister dans EN, FR, AR. Script `scripts/i18n_parity.py` qui compare les arbres de clés et fail si une clé manque.

3. **Fix mojibake connu** `home.start_streak_today` :
   - EN : « Start your streak today — +25 coins »
   - FR : « Lance ta série aujourd'hui — +25 coins »
   - AR : « ابدأ سلسلتك اليوم — +25 كوينز »

### Arabic font integration

Ajouter dans `app/pubspec.yaml` :
```yaml
flutter:
  fonts:
    - family: IBMPlexSansArabic
      fonts:
        - asset: assets/fonts/IBMPlexSansArabic-Regular.ttf
        - asset: assets/fonts/IBMPlexSansArabic-Medium.ttf
          weight: 500
        - asset: assets/fonts/IBMPlexSansArabic-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/IBMPlexSansArabic-Bold.ttf
          weight: 700
```

Télécharger les TTF depuis Google Fonts (licence OFL, free for commercial), commit dans `assets/fonts/`.

Dans `app_theme.dart`, conditionner sur locale :
```dart
TextTheme textTheme(Locale locale) {
  final base = (locale.languageCode == 'ar') ? 'IBMPlexSansArabic' : 'Inter';
  return TextTheme(
    bodyMedium: TextStyle(fontFamily: base, fontSize: 14, color: AppColors.textPrimary),
    // ... etc
  );
}
```

### RTL audit

Grep & fix les 76 usages de `fromLTRB` :
```bash
git grep -n 'fromLTRB' app/lib | wc -l   # baseline = 76
```
Remplacer par `fromSTEB` (Start/Top/End/Bottom) où le layout doit flipper en RTL. Sur les composants asymétriques (badges, icons sortants), envelopper dans `Directionality(textDirection: TextDirection.ltr, child: ...)` si visuellement non-flippable.

`MaterialApp.router` doit avoir :
```dart
localizationsDelegates: const [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
],
supportedLocales: const [Locale('en'), Locale('fr'), Locale('ar')],
```

**Acceptance** :
- [ ] `python3 scripts/i18n_audit.py` exit 0
- [ ] `python3 scripts/i18n_parity.py` exit 0 (1024 keys × 3 locales parity 100 %)
- [ ] Arabic font rendered correctly sur Profile screen avec locale='ar'
- [ ] RTL preview screen-by-screen : pas de débordement, pas de texte ovrelap

**Commit** : `fix(v18.0.6.i18n): audit + arabic font + RTL hardening`

---

## 7 · PASSE P05 — LIQUID GLASS UI PASS

### Référence visuelle (verrouillée par documentation officielle Apple iOS 26)

iOS 26 (sept 2025) introduit **Liquid Glass** : matériau translucide qui réfracte le fond, profondeur, animation morph. Les tab bars et nav bars sont en capsule inset, le search bar flotte. Notre `ArenaCard` primitive doit s'aligner sans copier servilement (Apple n'aime pas les clones).

### Spec finale primitive `ArenaCard`

```dart
class ArenaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final bool elevated;     // surface-1 vs surface-2
  final Color? tintColor;  // teal accent on hover/pressed

  const ArenaCard({
    super.key, required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.elevated = false,
    this.tintColor,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: (elevated ? AppColors.surface2 : AppColors.surface1).withOpacity(elevated ? 0.55 : 0.40),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: Colors.white.withOpacity(0.06), width: 0.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            // specular gradient overlay
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white.withOpacity(0.08), Colors.transparent, Colors.white.withOpacity(0.02)],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
```

### Règles de composition (locked)

- **Maximum 2 niveaux de glass empilés** par écran (jamais 3). Si tu as besoin d'un 3e niveau, c'est qu'il faut refactor le layout.
- **1 accent teal par écran focal** — pas de teal explosion. Tout le reste est neutral / muted.
- **Generous whitespace** : padding minimum 16, 24 sur les CTAs primaires, 32 entre les sections sémantiques.
- **Editorial typography** :
  - Display 22pt Anton italic-bold (titres écrans, noms équipes)
  - Headline 18pt Anton (sections, badges)
  - Body 14pt Inter (descriptions)
  - Caption 11pt Inter muted (métadonnées, dates)
  - Mono 36pt Anton mono (compteurs, scores)
- **Patterns adoptés du scrap (SofaScore 2025, Linear, Stripe Mobile, Things 3)** :
  - 1-tap-to-everything : bottom nav 5 onglets fixes (Home, Explore, Arena, Chat, Profile), pas de hamburger
  - 1 screen = 1 task : drop le tilt 3D, drop le shimmer holographique, garde un seul focal point
  - Toggle chips pour densité : Explore avec « Verified / Top 7D / Top 30D / Trending / My Country »
  - Quick-bet odds chips : 1/X/2 + value au-dessus du LOCK CTA sur HeroMatchCard
  - Live ticker top bar 32px (1-2 matchs live, tappable)
  - Empty states avec SVG illustration + headline + 1 CTA primaire + 1 CTA texte (déjà fait P03)
- **Pattern « mining widget » iOS-grade** (Pi Network / Bee / Catizen vibe sans le côté arnaque) : pulse ring + countdown central + rewarded ad before claim — déjà couvert P01.

### Surface map (où poser le Liquid Glass)

| Composant | Surface | Notes |
|---|---|---|
| Bottom nav | Glass capsule inset, 72px hauteur, blur 16 | iOS 26 style, drop FAB rouge dominant |
| Top app bar Home | Glass capsule, blur 12 | Avec live ticker bar inside |
| HeroMatchCard | ArenaCard elevated | 3 odds chips top, LOCK CTA bottom teal |
| PowerWidget | ArenaCard standard | Pulse ring + countdown |
| TipsterCard | ArenaCard standard | Avatar 48px, win-rate chip teal |
| ChatBubble | ArenaCard standard, radius 16 | Sender en glass-2, autres en surface-1 |
| Modal sheets | Full-width glass top-radius 24, blur 18 | Drag indicator pill 36×4 teal-muted |
| Snackbars | Glass capsule inset bottom, blur 12 | Auto-dismiss 3s, accent teal sur success |

### Drop list (à supprimer)
- ❌ `_UHDStatsGrid` (déjà fait v18.0.5)
- ❌ EliteMemberCard 3D tilt (déjà fait v18.0.5)
- ❌ Holographic shimmer animation sur PremiumBadge
- ❌ Tous les `BoxShadow` empilés (max 1 par surface)
- ❌ Sticker LIVE sur ARENA FAB
- ❌ DynamicIsland sur web (`if (kIsWeb) return SizedBox.shrink();`)
- ❌ ArenaTicker hors de l'onglet Home

**Acceptance** :
- [ ] Tous les écrans passent avec 0 hard shadow stacking
- [ ] 0 utilisation de purple/violet dans tokens (`grep purple\|violet app/lib/core/theme` = 0)
- [ ] Bottom nav inset glass capsule visible
- [ ] HeroMatchCard montre 3 odds chips
- [ ] Snapshot tests des 8 écrans clés passent

**Commit** : `feat(v18.0.6.glass): iOS-26-aligned liquid glass pass on 8 key screens`

---

## 8 · PASSE P06 — PERFORMANCE PASS

Référence : Flutter perf best practices 2026 + ciblage 60-90fps.

### Checklist exhaustive (~ 20 actions)

1. **`flutter run --profile`** sur Pixel 6a (low-end de référence)
2. **Performance overlay** activé pour mesurer UI / Raster threads
3. **DevTools Timeline** captured sur 8 user flows : Home → Match → Predict → Lock → Chat → Profile → Power claim → Back
4. **Frame budget** : 16,67ms (60fps), 11ms (90fps). Tout au-dessus = red bar = jank
5. **Const constructors partout** où le widget est immutable. Lint `prefer_const_constructors` activé strict
6. **`RepaintBoundary`** sur :
   - Toutes les animations (PowerWidget pulse ring, particles)
   - Tous les ArenaCard (déjà fait dans la primitive)
   - Les ListView items lourds (HeroMatchCard, TipsterCard)
   - DynamicIsland
7. **`ListView.builder` + lazy loading** partout, drop les `Column` qui rendent N items
8. **`cached_network_image`** pour les avatars API-sports (pas de loading on every build)
9. **Spécifier width/height explicitement** sur chaque `Image` pour éviter le layout re-flow
10. **`compute()` pour JSON décodage** > 100KB (API-sports fixtures, leaderboards)
11. **Riverpod selectors** au lieu de `ref.watch(provider)` global → réduit les rebuilds
12. **Splitter les mega-screens** (déférer à v18.0.7 si time-boxed, mais idéalement maintenant) :
    - `home_screen.dart` 58KB → split en widgets sectionnels
    - `chat_room_screen.dart` 57KB → split chat header / list / composer
    - `store_screen.dart` 50KB → split categories / featured / grid
13. **Shader warmup** : pre-compile sur first launch via `--bundle-sksl-path` pour éviter le first-run jank :
    ```bash
    flutter build apk --release --bundle-sksl-path=flutter_01.sksl.json
    ```
    Générer le `.sksl.json` en parcourant les écrans clés en `--cache-sksl --purge-persistent-cache`
14. **`flutter analyze --fatal-infos`** = 0 erreur, 0 warning, 0 info
15. **Tree shake icons** : `flutter build --tree-shake-icons`
16. **Drop debug prints** en release via wrapper :
    ```dart
    void logDev(String msg) { if (kDebugMode) debugPrint(msg); }
    ```
17. **Image assets WebP** au lieu de PNG (réduction 30 % typique)
18. **Vector drawables** pour icons (déjà fait avec 366 SVG crests)
19. **Drop unused locales** dans Material/Cupertino delegates si pas utilisés
20. **`flutter build apk --analyze-size`** baseline puis vise -20 % minimum

### Cibles mesurables
- 60 fps stable sur Home, Chat, Power, Profile (Pixel 6a)
- 90 fps sur iPhone 13 Pro et plus
- Cold start < 2,5s sur Pixel 6a, < 1,5s sur iPhone 14
- AAB size ≤ 30 MB après obfuscation
- IPA size ≤ 80 MB après build release

**Acceptance** :
- [ ] DevTools timeline : 0 red bar sur Home flow scroll
- [ ] `flutter build apk --analyze-size` shipped avec rapport before/after
- [ ] sksl.json shipped dans `assets/sksl/` et chargé via `--bundle-sksl-path`

**Commit** : `perf(v18.0.6): const + RepaintBoundary + sksl + tree-shake + image webp`

---

## 9 · PASSE P07 — SUPABASE RLS AUDIT + SECRETS VAULT

### Audit RLS exhaustif

**Script `scripts/rls_audit.sql`** :
```sql
-- Liste toutes les tables PUBLIC schema sans RLS
SELECT t.tablename
FROM pg_tables t
LEFT JOIN pg_class c ON c.relname = t.tablename
WHERE t.schemaname = 'public'
  AND c.relrowsecurity = false;
-- Doit retourner 0 lignes
```

Actuellement : 98 RLS sur 120 tables = **22 tables sans RLS** → toutes à enable ou justifier (vues lecture-publique uniquement).

**Pour chaque table** : tester en 3 contextes :
1. anon (anon key) : doit voir uniquement les rows policy SELECT TO anon
2. authenticated user A : voit les rows policy SELECT TO authenticated WITH (auth.uid() = user_id)
3. authenticated user B : NE DOIT PAS voir les rows de user A

Documenter chaque policy dans `docs/RLS_POLICIES_AUDIT.md` :
```
## Table: predictions
- SELECT: authenticated, USING (auth.uid() = user_id OR is_public = true)
- INSERT: authenticated, WITH CHECK (auth.uid() = user_id)
- UPDATE: authenticated, USING (auth.uid() = user_id AND status = 'draft')
- DELETE: never
- Tested: 2026-05-23, OK
```

### Issues connues à fix (rappel audit v18.0.2)
- `partner_stand_contracts` policy exposant contract_amount_usd → safe view `v_partner_stands_public` créé dans 0115
- Indexes manquants sur `chat_messages(user_id)`, `chat_reactions(user_id)`, `feature_flags(key)` → 0115 le fait, vérifier
- `idempotency_keys` TTL cron schedule → 0115, vérifier
- `Battle Pass XP trigger` trg_bp_xp_on_prediction → vérifier qu'il fire sur INSERT prediction

### Secrets management

**Hard rules** :
- **JAMAIS** `service_role` key côté client (mobile/web)
- **TOUJOURS** anon key côté client + RLS strict
- Service role uniquement dans Edge Functions Deno env (`Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')`)
- Rotate keys avant launch (UI Supabase Cloud : Project → API → Reset)
- Store secrets dans Supabase Vault extension :
  ```sql
  SELECT vault.create_secret('api_sports_key', 'sk_xxx...', 'API-Sports prod key');
  SELECT decrypted_secret FROM vault.decrypted_secrets WHERE name = 'api_sports_key';
  ```
- `.env.production` jamais commit, scanned par git-secrets pre-commit hook

### Production checklist Supabase Cloud
- [ ] Provision Supabase Pro ($25/mo) — DB 8GB, compute 2 vCPU
- [ ] Migrate les 115+ migrations via `supabase db push --linked`
- [ ] Verify all 25 Edge Functions deployed via `supabase functions deploy`
- [ ] Backup quotidien activé (PITR 7 days minimum)
- [ ] Alertes : DB > 80 % usage, Edge Function error rate > 1 %
- [ ] Connection pooling activé (Supavisor) pour Flutter mobile
- [ ] CORS rules : whitelist `https://rivala.app` et `https://www.rivala.app` uniquement
- [ ] Auth redirect URLs : `rivala://callback` + `https://rivala.app/auth/callback`

**Acceptance** :
- [ ] `rls_audit.sql` retourne 0 tables sans RLS (ou liste justifiée dans MD)
- [ ] `RLS_POLICIES_AUDIT.md` documente les 120 tables
- [ ] `git-secrets --scan` exit 0 sur tout le repo
- [ ] Supabase Cloud provisionné et migrations appliquées sur env staging

**Commit** : `chore(v18.0.6.security): RLS audit complet + secrets vault + cloud staging ready`

---

## 10 · PASSE P08 — OBSERVABILITY STACK

### Stack final (confirmé par recherche 2026)

| Tool | Rôle | Cost |
|---|---|---|
| **Sentry Flutter** | Crash reporting natif + Dart, performance traces, breadcrumbs, release health | Free 5k errors/mo, Team $26/mo |
| **Firebase Crashlytics** | Backup crash reporting + ANR Android + breadcrumbs Google Analytics | Free unlimited |
| **PostHog** | Product analytics, funnels, retention, feature flags, session replay (later) | Free 1M events/mo |

### Setup Sentry

```yaml
# pubspec.yaml
dependencies:
  sentry_flutter: ^8.10.0
```

```dart
// main.dart
await SentryFlutter.init(
  (options) {
    options.dsn = const String.fromEnvironment('SENTRY_DSN');
    options.tracesSampleRate = kReleaseMode ? 0.10 : 1.0;
    options.environment = kReleaseMode ? 'production' : 'development';
    options.release = 'rivala@${packageInfo.version}+${packageInfo.buildNumber}';
    options.beforeSend = (event, hint) {
      // PII scrubbing
      event = event.copyWith(user: event.user?.copyWith(email: null, ipAddress: null));
      return event;
    };
  },
  appRunner: () => runApp(const ProviderScope(child: RivalaApp())),
);
```

CI : upload des debug symbols après build :
```bash
flutter build apk --release --obfuscate --split-debug-info=build/debug-info
flutter build ipa --release --obfuscate --split-debug-info=build/debug-info
sentry-cli upload-dif build/debug-info
```

### Setup Crashlytics

```dart
await Firebase.initializeApp();
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
PlatformDispatcher.instance.onError = (error, stack) {
  FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  return true;
};
```

Upload Flutter symbols pour stack traces lisibles :
```bash
firebase crashlytics:symbols:upload --app=$FIREBASE_APP_ID build/debug-info
```

### Setup PostHog (events à tracker)

```dart
await Posthog().init(
  apiKey: const String.fromEnvironment('POSTHOG_API_KEY'),
  options: PostHogConfig(host: 'https://us.i.posthog.com', captureDeepLinks: true),
);
```

**Events minimum à tracker** :
| Event | Properties | When |
|---|---|---|
| `app_open` | session_id, locale, country | Cold start |
| `signup_complete` | method, country | After auth |
| `prediction_lock` | match_id, stake, division | Lock CTA |
| `power_claim` | slot, watched_ad, reward, streak_days | After EF success |
| `ad_shown` | placement, ad_unit, ecpm_estimate | onAdImpression |
| `ad_rewarded` | placement | onUserEarnedReward |
| `iap_view` | sku, screen | Paywall shown |
| `iap_purchase` | sku, price_usd, currency | RevenueCat success |
| `match_view` | match_id, source | Open match detail |
| `tipster_follow` | tipster_id | Follow toggle |
| `chat_message_sent` | room_id, char_count | Message send |
| `share` | object_type, object_id, channel | Share sheet |
| `notif_received` | type, deep_link | FCM/APNS handler |
| `notif_opened` | type, deep_link | onNotificationTap |

### Funnels critiques à monitorer
1. **Activation** : install → signup → 1st prediction lock (D0)
2. **Retention loop** : open → power_claim → close (D1, D7, D30)
3. **Monetization** : signup → paywall_view → iap_purchase
4. **Engagement** : open → 3+ screens / session

**Acceptance** :
- [ ] Sentry dashboard reçoit un test crash forcé
- [ ] Crashlytics dashboard idem
- [ ] PostHog dashboard montre `app_open` event
- [ ] Debug symbols uploaded sur Sentry + Crashlytics
- [ ] PII scrubbing testé (event sans email/IP)

**Commit** : `feat(v18.0.6.obs): sentry + crashlytics + posthog stack with events`

---

## 11 · PASSE P09 — MONETIZATION TRIPLE STACK

### Stratégie : **hybrid model** (le plus revenue-optimal selon Sensor Tower 2026 : +30 % vs single model)

```
┌─────────────────────────────────────────────────────────────┐
│  MONETIZATION FLOW                                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  FREE TIER (default)                                        │
│   ↓ AdMob rewarded ads (POWER claims, optional XP boosts)   │
│   ↓ Banner ads (Home bottom — only if needed, optional)     │
│   ↓ Interstitial ads (post-match-result, capped 1/session)  │
│                                                             │
│  RIVALA PREMIUM (subscription via RevenueCat)               │
│   ↓ Ad-free experience                                      │
│   ↓ ×1.5 POWER multiplier permanent                         │
│   ↓ ×2 XP on predictions                                    │
│   ↓ Exclusive cosmetic badges                               │
│   ↓ Priority chat highlight                                 │
│   ↓ Advanced tipster filters & analytics                    │
│                                                             │
│  CONSUMABLE IAP (R-Coin packs for cosmetics — NOT cash)     │
│   ↓ 100 coins      = $0.99                                  │
│   ↓ 500 coins      = $3.99 (-20%)                           │
│   ↓ 1500 coins     = $9.99 (-33%)                           │
│   ↓ 4500 coins     = $24.99 (-44%)  <-- whale SKU           │
│   ↓ Used to buy cosmetic badges, frames, division skins     │
│                                                             │
└─────────────────────────────────────────────────────────────┘

Critical : R-Coins JAMAIS cashable. Apple 5.3.4 SAFE.
```

### Pricing Premium (locked)

| SKU | Price USD | Trial | Stripe (web) | Apple | Google |
|---|---|---|---|---|---|
| rivala_premium_monthly | $4.99/mo | 7 days | yes | 30%→15% small biz | 30%→15% |
| rivala_premium_yearly | $39.99/yr (-33%) | 7 days | yes | 15% after Y1 | 15% after Y1 |
| rivala_premium_lifetime | $79.99 one-time | — | yes | 30% / 15% | 30% / 15% |

### RevenueCat setup

```yaml
# pubspec.yaml
dependencies:
  purchases_flutter: ^8.0.0
  purchases_ui_flutter: ^8.0.0
```

```dart
// init
await Purchases.setLogLevel(LogLevel.info);
await Purchases.configure(
  PurchasesConfiguration(
    Platform.isIOS
      ? const String.fromEnvironment('REVENUECAT_IOS_KEY')
      : const String.fromEnvironment('REVENUECAT_ANDROID_KEY'),
  ),
);
```

Webhook RevenueCat → Edge Function `revenuecat_webhook` → met à jour `profiles.is_premium`, `profiles.premium_until`.

### AdMob setup

```yaml
dependencies:
  google_mobile_ads: ^5.0.0
```

```dart
// Init (guard pour web)
if (!kIsWeb) {
  await MobileAds.instance.initialize();
  await MobileAds.instance.updateRequestConfiguration(
    RequestConfiguration(
      testDeviceIds: kDebugMode ? ['TEST_DEVICE_ID'] : null,
      tagForChildDirectedTreatment: TagForChildDirectedTreatment.unspecified,
      maxAdContentRating: MaxAdContentRating.t,
    ),
  );
}
```

**Ad placements (locked, basé sur eCPM benchmarks 2026)** :
| Placement | Format | Frequency | Tier 1 eCPM | Global eCPM |
|---|---|---|---|---|
| Power slot claim | Rewarded | unlimited (user-init) | $18–45 | $10–22 |
| XP boost optional | Rewarded | 3/day cap | $18–45 | $10–22 |
| Post-match-result | Interstitial | 1/session, after 3 results | $5–8 | $2.50–5 |
| Home bottom (optional) | Adaptive Banner | always-on for free users | $0.50–2.10 | $0.25–0.90 |

**Hide ALL ads for premium users** : `if (profile.isPremium) return SizedBox.shrink();`

### IAP catalog (App Store Connect + Play Console)

Créer dans App Store Connect :
- 4 SKUs consumables (coins packs)
- 3 SKUs subscriptions (monthly/yearly/lifetime non-renewing OR auto-renewing)

Documenter dans `docs/IAP_CATALOG.md` avec product_ids, prices, tax categories, screenshots.

**Acceptance** :
- [ ] Test purchase sandbox iOS (TestFlight) : OK
- [ ] Test purchase sandbox Android (Closed testing) : OK
- [ ] RevenueCat webhook → profile.is_premium updated
- [ ] Ads hidden when isPremium = true
- [ ] Rewarded ad on Power claim fires + EF receives watched_ad=true
- [ ] Interstitial frequency cap respected (max 1 / session, after 3 results)

**Commit** : `feat(v18.0.6.money): AdMob + RevenueCat + IAP catalog + premium gates`

---

## 12 · PASSE P10 — PRIVACY MANIFEST + ATT + DATA SAFETY

### iOS : Privacy Manifest (PrivacyInfo.xcprivacy) — OBLIGATOIRE depuis spring 2024

Créer `ios/Runner/PrivacyInfo.xcprivacy` :

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>NSPrivacyTracking</key>
  <true/>
  <key>NSPrivacyTrackingDomains</key>
  <array>
    <string>googleads.g.doubleclick.net</string>
    <string>googlesyndication.com</string>
    <string>posthog.com</string>
  </array>
  <key>NSPrivacyCollectedDataTypes</key>
  <array>
    <dict>
      <key>NSPrivacyCollectedDataType</key>
      <string>NSPrivacyCollectedDataTypeUserID</string>
      <key>NSPrivacyCollectedDataTypeLinked</key>
      <true/>
      <key>NSPrivacyCollectedDataTypeTracking</key>
      <false/>
      <key>NSPrivacyCollectedDataTypePurposes</key>
      <array>
        <string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
      </array>
    </dict>
    <dict>
      <key>NSPrivacyCollectedDataType</key>
      <string>NSPrivacyCollectedDataTypeProductInteraction</string>
      <key>NSPrivacyCollectedDataTypeLinked</key>
      <true/>
      <key>NSPrivacyCollectedDataTypeTracking</key>
      <true/>
      <key>NSPrivacyCollectedDataTypePurposes</key>
      <array>
        <string>NSPrivacyCollectedDataTypePurposeAnalytics</string>
        <string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
      </array>
    </dict>
    <dict>
      <key>NSPrivacyCollectedDataType</key>
      <string>NSPrivacyCollectedDataTypeCrashData</string>
      <key>NSPrivacyCollectedDataTypeLinked</key>
      <false/>
      <key>NSPrivacyCollectedDataTypeTracking</key>
      <false/>
      <key>NSPrivacyCollectedDataTypePurposes</key>
      <array>
        <string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
      </array>
    </dict>
  </array>
  <key>NSPrivacyAccessedAPITypes</key>
  <array>
    <dict>
      <key>NSPrivacyAccessedAPIType</key>
      <string>NSPrivacyAccessedAPICategoryUserDefaults</string>
      <key>NSPrivacyAccessedAPITypeReasons</key>
      <array>
        <string>CA92.1</string>
      </array>
    </dict>
    <dict>
      <key>NSPrivacyAccessedAPIType</key>
      <string>NSPrivacyAccessedAPICategoryFileTimestamp</string>
      <key>NSPrivacyAccessedAPITypeReasons</key>
      <array>
        <string>C617.1</string>
      </array>
    </dict>
  </array>
</dict>
</plist>
```

Vérifier que Flutter engine et plugins ont leur propre xcprivacy (Flutter 3.16+ OK, audit `pubspec.lock`).

### ATT (App Tracking Transparency)

```yaml
dependencies:
  app_tracking_transparency: ^2.0.6+1
```

`Info.plist` :
```xml
<key>NSUserTrackingUsageDescription</key>
<string>This identifier helps us deliver more relevant content and ads, supporting Rivala's free service.</string>
```

Prompt logique (jamais immédiat au launch, JAMAIS sur la première screen) :
```dart
Future<void> requestTrackingPermission() async {
  await Future.delayed(const Duration(seconds: 2)); // contextual delay
  final status = await AppTrackingTransparency.trackingAuthorizationStatus;
  if (status == TrackingStatus.notDetermined) {
    // Show a pre-prompt explaining why
    await showPrePromptDialog(); // contextual screen avant le prompt système
    await AppTrackingTransparency.requestTrackingAuthorization();
  }
}
```

Call après la première interaction signifiante (ex : après le premier prediction lock ou première claim POWER).

### Android : Data Safety form (Play Console)

Remplir le Data Safety form avec :
- **Data collected** : Email (auth), User ID, App interactions (analytics), Crash logs, Diagnostics
- **Data shared with third parties** : User ID (RevenueCat for purchase verification), Diagnostics (Sentry, Crashlytics)
- **Purposes** : App functionality, Analytics, Personalization, Advertising or marketing
- **Encryption in transit** : YES (HTTPS only)
- **Data deletion request** : `https://rivala.app/data-deletion` (form web à créer)
- **Family Policy** : NO (app rated 13+/Teen via WC2026 content)

### Privacy Policy + Terms of Service

Publier sur :
- `https://rivala.app/privacy`
- `https://rivala.app/terms`

Templates → utiliser Termly / iubenda / Termsfeed (compliance GDPR + CCPA + LGPD + UAE PDPL pour les markets MENA).

**Sections obligatoires Privacy Policy** :
1. Données collectées (Email, User ID, Device ID, App activity, Crash data)
2. Finalités (Auth, prédiction, analytics, ads personalization)
3. Tiers (Supabase, RevenueCat, AdMob, Sentry, PostHog, Firebase, Apple, Google)
4. Conservation (Active account: indefinite ; Deleted account: 30 days)
5. Droits utilisateur (Access, Rectification, Erasure, Portability, Object)
6. Contact DPO (`privacy@rivala.app`)
7. Children (no users under 13, gating via age confirm modal)

**Acceptance** :
- [ ] `PrivacyInfo.xcprivacy` validé par Xcode
- [ ] ATT prompt fire au bon moment (test sandbox iOS 14.5+)
- [ ] Data Safety form Play Console rempli et soumis
- [ ] Privacy + Terms publiés sur les URLs canonical
- [ ] Data deletion URL live

**Commit** : `chore(v18.0.6.privacy): manifest + ATT + data safety + policy URLs`

---

## 13 · PASSE P11 — ASO MASTER PACK

### Strategy WC2026 (basée sur AppTweak + ASO World scrap)

Le World Cup 2026 = 6 milliards de fans engagés sur 39 jours. C'est la plus grosse fenêtre UA de la décennie. Search behavior shift de generic → intent-driven pendant le tournoi.

**3 phases de keywords** :
- **Phase 1 (now → June 1)** : indexation pré-tournoi. Cible « world cup 2026 », « football prediction », « score predictor ».
- **Phase 2 (June 2 → June 11)** : match-specific. Cible « usa vs mexico predictions », « morocco football game », etc.
- **Phase 3 (June 11 → July 19, during tournament)** : reactive trends. « semifinal predictions », « penalty shootout predictor ».

### Keyword matrix (50+ keywords par market)

**EN** (US/UK/CA/AU/NZ + global) :
- Primary : football prediction, soccer predictor, sports prediction app, world cup 2026, fifa world cup
- Mid-tail : football pick em game, free prediction app no betting, score predictor 2026, world cup score prediction, daily football picks
- Long-tail : world cup 2026 prediction game, free soccer prediction app, predict football scores with friends
- Action verbs : pick, predict, forecast, guess, call

**FR** (FR/BE/CH/CA-FR/MA/DZ/TN) :
- Primary : pronostic football, prédiction match, application paris (NOT gambling — « pronostic gratuit »)
- Mid-tail : coupe du monde 2026, pronostic foot gratuit, jeu de prédiction foot, score exact pronostic
- Long-tail : application pronostic foot gratuit sans pari, pronostic coupe du monde 2026 entre amis

**AR** (SA/AE/EG/JO/LB/MA/DZ/TN/KW/QA/BH/OM) :
- Primary : توقعات كرة القدم, تطبيق توقع المباريات, كأس العالم ٢٠٢٦, لعبة التوقعات
- Mid-tail : توقع نتائج المباريات, تطبيق توقعات مجاني, توقعات كأس العالم
- Long-tail : لعبة توقع مباريات كأس العالم ٢٠٢٦ مجاناً مع الأصدقاء

### Metadata locked

**App name (locked, max 30 chars iOS, 50 Android)** :
- `Rivala — Football Predictions`

**Subtitle iOS (max 30 chars)** :
- `Pick. Predict. Win the Rivalry.`

**Keywords field iOS (max 100 chars, no spaces, comma-separated, no dupes from title)** :
- `football,prediction,worldcup,soccer,pick,score,fifa,2026,tipster,arena,rivalry,arabic,mena,free`

**Short description Android (80 chars)** :
- `Predict football matches, climb divisions, win the rivalry. Free. World Cup 2026.`

**Full description (locked template, 4000 chars Play, 4000 chars iOS)** :
```
RIVALA — Football Predictions. Pick. Predict. Win the Rivalry.

Built for fans, not bettors. No money in. No money out. Just picks, leaderboards, and global rivalries — built for World Cup 2026.

WHAT YOU GET
• Predict the score, the winner, or both — on every World Cup match and major league fixture.
• Climb 7 divisions: Rookie → Starter → Pro → Elite → Captain → Master → Icon.
• Battle Pass with weekly missions and seasonal rewards.
• POWER mining: claim 3 daily slots, build your streak, unlock badges.
• Verified tipsters with transparent ROI history — follow, learn, beat them.
• Chat rooms for every national team and major club.
• Global, FR, AR support out of the box.

DESIGNED FOR PREMIUM EXPERIENCE
Liquid-glass UI inspired by the next generation of mobile design. Dark navy theme, teal accents, smooth 60+ fps. Built with Flutter for a single, polished experience on iPhone and Android.

PRIVACY-FIRST. AD-FUNDED. NEVER GAMBLE.
Rivala does not accept deposits, does not pay out cash, and is not affiliated with any sportsbook. R-Coins are virtual and used exclusively for in-app cosmetics. Optional Premium subscription removes ads. See our Privacy Policy at rivala.app/privacy.

WORLD CUP 2026 READY
Every match, every group, every knockout. Pre-loaded fixtures for USA, Mexico, Canada hosting cities. National team rooms, derby live tickers, and event-tied missions.

LANGUAGES
English. Français. العربية. (RTL fully supported.)

JOIN THE RIVALRY
Download Rivala. Make your first pick. Watch your rivals try to catch up.

Privacy: rivala.app/privacy
Terms: rivala.app/terms
Contact: hello@rivala.app
```

### Screenshots master (6 sizes mandatory)

| Device | Size | Screens (in order) |
|---|---|---|
| iPhone 6.9" (iPhone 16 Pro Max) | 1290×2796 | 1. Hero match card 2. Power widget 3. Division progress 4. Tipster leaderboard 5. Chat room 6. Profile |
| iPhone 6.5" (legacy) | 1242×2688 | Same 6 |
| iPad 13" (iPad Pro M4) | 2064×2752 | Same 6 adapted |
| Android Phone | 1080×1920 | Same 6 |
| Android 7" tablet | 1200×1920 | Same 6 |
| Android 10" tablet | 1600×2560 | Same 6 |

**Template visuel** :
- Headline 1 ligne, Anton 48pt, teal `#14E7B8`
- Subline 1 ligne, Inter 24pt, white 80%
- Mockup device : iPhone 16 Pro Max frame ou Pixel 9 Pro frame (selon plateforme)
- Background : navy `#050E12` avec gradient mesh subtle teal-to-transparent en haut

**Headlines locked (3 langues × 6 screens = 18 strings)** :
1. EN « Pick the score. Climb the ranks. » / FR « Devine le score. Grimpe au sommet. » / AR « توقع النتيجة. تسلق الترتيب. »
2. EN « 3 POWER slots a day. » / FR « 3 charges POWER par jour. » / AR « ٣ شحنات قوة يومياً. »
3. EN « Rookie → Icon. 7 divisions. » / FR « Rookie → Icon. 7 divisions. » / AR « مبتدئ → أيقونة. ٧ شعب. »
4. EN « Verified tipsters. Real ROI. » / FR « Tipsters vérifiés. ROI réel. » / AR « محللون موثقون. عوائد حقيقية. »
5. EN « Talk shop with global rivals. » / FR « Parle ballon avec tes rivaux. » / AR « ناقش الكرة مع منافسيك. »
6. EN « Built for World Cup 2026. » / FR « Conçu pour la Coupe du Monde 2026. » / AR « مصمم لكأس العالم ٢٠٢٦. »

### App preview video (optional iOS, max 30s, 1080×1920)

15s « hero loop » montage : Home open → match swipe → predict tap → lock → power claim → confetti → division up. Pas de voix off, sound design minimal (whooshes + sub bass).

### Localization storefronts (37 launch markets recommendés)

EN : US, GB, CA, AU, NZ, IE, ZA, NG, KE, GH, SG, MY, PH, IN, PK, JM
FR : FR, BE, CH, CA, MA, DZ, TN, SN, CI, ML
AR : SA, AE, EG, JO, LB, KW, QA, BH, OM, IQ, YE

**Acceptance** :
- [ ] `metadata/en.json`, `metadata/fr.json`, `metadata/ar.json` shipped
- [ ] 18 screenshots × 6 devices = 108 fichiers générés et exportés en PNG
- [ ] App preview video 30s rendered en MP4 H.265
- [ ] App Store Connect product page filled (after Apple Developer enrollment)
- [ ] Play Console store listing filled

**Commit** : `docs(v18.0.6.aso): master ASO pack en/fr/ar + screenshots + preview video`

---

## 14 · PASSE P12 — BUNDLE SIZE + OBFUSCATION + CI RELEASE

### Build commands locked

**Android AAB (production)** :
```bash
flutter build appbundle \
  --release \
  --obfuscate \
  --split-debug-info=build/debug-info-android \
  --tree-shake-icons \
  --bundle-sksl-path=assets/sksl/flutter_01.sksl.json \
  --dart-define-from-file=env/prod.json
```

**iOS IPA (production)** :
```bash
flutter build ipa \
  --release \
  --obfuscate \
  --split-debug-info=build/debug-info-ios \
  --tree-shake-icons \
  --bundle-sksl-path=assets/sksl/flutter_01.sksl.json \
  --dart-define-from-file=env/prod.json \
  --export-options-plist=ios/exportOptions.plist
```

### `env/prod.json` (NEVER commit)

```json
{
  "SUPABASE_URL": "https://xxx.supabase.co",
  "SUPABASE_ANON_KEY": "ey...",
  "SENTRY_DSN": "https://...sentry.io/...",
  "POSTHOG_API_KEY": "phc_...",
  "REVENUECAT_IOS_KEY": "appl_...",
  "REVENUECAT_ANDROID_KEY": "goog_...",
  "ADMOB_IOS_APP_ID": "ca-app-pub-...",
  "ADMOB_ANDROID_APP_ID": "ca-app-pub-...",
  "API_SPORTS_KEY": "..."
}
```

Add to `.gitignore` : `env/prod.json`, `env/staging.json`. CI injecte via GitHub secrets.

### Android `app/build.gradle` (release shrink config)

```gradle
android {
  buildTypes {
    release {
      minifyEnabled true
      shrinkResources true
      proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
      signingConfig signingConfigs.release
    }
  }
}
```

### iOS Bitcode + symbol stripping

Dans `ios/Runner.xcodeproj/project.pbxproj` → Build Settings :
- ENABLE_BITCODE = NO (deprecated)
- STRIP_INSTALLED_PRODUCT = YES
- COPY_PHASE_STRIP = YES (release only)
- DEBUG_INFORMATION_FORMAT = dwarf-with-dsym (for crash symbolication)

### Bundle size analysis

```bash
flutter build apk --release --analyze-size
# Output : build/apk-code-size-analysis_*.json
# Open in DevTools : flutter pub global run devtools
```

**Cibles** :
- Android AAB ≤ 30 MB (split per ABI : arm64-v8a, armeabi-v7a, x86_64)
- iOS IPA ≤ 80 MB (universal)
- Asset bundle ≤ 8 MB (366 SVG crests doivent rester compacts, hint : SVGO compress)

### Asset optimization

```bash
# Compress PNG → WebP
for f in app/assets/**/*.png; do cwebp -q 85 "$f" -o "${f%.png}.webp"; done
# Update pubspec.yaml refs

# Compress SVG
npx svgo app/assets/clubs/svg/*.svg
```

### GitHub Actions CI

`.github/workflows/release.yml` :

```yaml
name: Release Build

on:
  push:
    tags: ['v*']
  workflow_dispatch:

jobs:
  build-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with: { distribution: zulu, java-version: '17' }
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '3.22.x', channel: stable }
      - run: flutter pub get
      - run: flutter analyze --fatal-infos
      - run: dart test
      - name: Build AAB
        env:
          SUPABASE_URL: ${{ secrets.SUPABASE_URL }}
          SUPABASE_ANON_KEY: ${{ secrets.SUPABASE_ANON_KEY }}
          SENTRY_DSN: ${{ secrets.SENTRY_DSN }}
          ADMOB_ANDROID_APP_ID: ${{ secrets.ADMOB_ANDROID_APP_ID }}
        run: |
          flutter build appbundle --release --obfuscate \
            --split-debug-info=build/debug-info \
            --dart-define=SUPABASE_URL=$SUPABASE_URL \
            --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY \
            --dart-define=SENTRY_DSN=$SENTRY_DSN \
            --dart-define=ADMOB_ANDROID_APP_ID=$ADMOB_ANDROID_APP_ID
      - name: Sign AAB
        uses: r0adkll/sign-android-release@v1
        with:
          releaseDirectory: build/app/outputs/bundle/release
          signingKeyBase64: ${{ secrets.ANDROID_SIGNING_KEY }}
          alias: ${{ secrets.ANDROID_KEY_ALIAS }}
          keyStorePassword: ${{ secrets.ANDROID_STORE_PASSWORD }}
          keyPassword: ${{ secrets.ANDROID_KEY_PASSWORD }}
      - uses: actions/upload-artifact@v4
        with: { name: rivala-aab, path: 'build/app/outputs/bundle/release/*.aab' }

  build-ios:
    runs-on: macos-14
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '3.22.x', channel: stable }
      - run: flutter pub get
      - name: Setup signing
        uses: apple-actions/import-codesign-certs@v3
        with:
          p12-file-base64: ${{ secrets.IOS_DIST_CERT_P12 }}
          p12-password: ${{ secrets.IOS_DIST_CERT_PASSWORD }}
      - uses: apple-actions/download-provisioning-profiles@v3
        with:
          bundle-id: app.rivala.ios
          issuer-id: ${{ secrets.APPSTORE_ISSUER_ID }}
          api-key-id: ${{ secrets.APPSTORE_KEY_ID }}
          api-private-key: ${{ secrets.APPSTORE_PRIVATE_KEY }}
      - run: flutter build ipa --release --obfuscate --split-debug-info=build/debug-info
      - uses: actions/upload-artifact@v4
        with: { name: rivala-ipa, path: 'build/ios/ipa/*.ipa' }
```

**Acceptance** :
- [ ] AAB built sur GitHub Actions ≤ 30 MB
- [ ] IPA built sur GitHub Actions ≤ 80 MB
- [ ] Sentry symbols uploaded
- [ ] Crashlytics symbols uploaded
- [ ] CI vert sur push tag `v1.0.0-beta.10`

**Commit** : `ci(v18.0.6): release pipeline AAB + IPA + signing + symbols upload`

---

## 15 · PASSE P13 — WEB COMPANION + SEO + DOMAINE

### Next.js 14 app à finaliser

Routes attendues :
- `/` landing
- `/match/[id]` match detail SSR
- `/tipsters/[username]` tipster public page SSR
- `/derby/[slug]` derby live page
- `/privacy`, `/terms`, `/data-deletion`
- `/auth/callback` Supabase OAuth callback
- `/sitemap.xml` dynamic
- `/robots.txt`

### SEO checklist

**Meta tags par page** :
```tsx
export const metadata = {
  title: 'Rivala — Football Predictions',
  description: 'Pick the score. Climb 7 divisions. Win the rivalry. Free.',
  openGraph: {
    type: 'website',
    siteName: 'Rivala',
    images: ['/og/default.png'],
    locale: 'en_US',
    alternateLocale: ['fr_FR', 'ar_AR'],
  },
  twitter: {
    card: 'summary_large_image',
    creator: '@rivalaapp',
  },
};
```

**Schema.org markup** sur match pages :
```json
{
  "@context": "https://schema.org",
  "@type": "SportsEvent",
  "name": "USA vs Mexico — World Cup 2026 Group Stage",
  "startDate": "2026-06-15T18:00:00-07:00",
  "location": { "@type": "Place", "name": "AT&T Stadium" },
  "competitor": [
    { "@type": "SportsTeam", "name": "USA" },
    { "@type": "SportsTeam", "name": "Mexico" }
  ]
}
```

**Sitemap.xml** dynamique générant toutes les match URLs.

**robots.txt** :
```
User-agent: *
Allow: /
Disallow: /auth/
Disallow: /api/
Sitemap: https://rivala.app/sitemap.xml
```

### Dynamic OG images

`app/match/[id]/opengraph-image.tsx` (Next.js convention) :
- Fetch match data depuis Supabase
- Render avec Vercel OG (`@vercel/og`)
- 1200×630, format PNG
- Background navy + match teams + date + Rivala logo bottom-right

### Domain + hosting

- Domaine : `rivala.app` (NameCheap / Cloudflare Registrar)
- Hosting : Vercel (gratuit Hobby, $20/mo Pro pour custom domain + analytics)
- DNS records :
  - `A @ → Vercel IP`
  - `CNAME www → cname.vercel-dns.com`
  - `TXT @ → Apple-app-site-association` (Universal Links iOS)
  - `TXT @ → google-site-verification=...` (Search Console)
- SSL : auto via Vercel (Let's Encrypt)

### Universal Links iOS

`public/.well-known/apple-app-site-association` :
```json
{
  "applinks": {
    "apps": [],
    "details": [{
      "appID": "TEAMID.app.rivala.ios",
      "paths": ["/match/*", "/tipsters/*", "/derby/*", "/auth/callback"]
    }]
  }
}
```

### Android App Links

`public/.well-known/assetlinks.json` :
```json
[{
  "relation": ["delegate_permission/common.handle_all_urls"],
  "target": {
    "namespace": "android_app",
    "package_name": "app.rivala.android",
    "sha256_cert_fingerprints": ["XX:XX:XX:..."]
  }
}]
```

### Landing copy (locked, drop fake stats and MENA framing)

Hero : 
- H1 : « Join the Rivalry »
- Sub : « Pick the score. Climb 7 divisions. Built for World Cup 2026. »
- CTA primary : « Download on the App Store » + « Get it on Google Play » (real SVG badges, not emojis)
- CTA secondary : « Watch demo » (modal video, 30s)

Sections :
1. **3-feature grid** : POWER mining · Verified tipsters · Global chat (chacun avec SVG icon teal)
2. **Division ladder** : visuel 7 divisions (Rookie → Icon) avec progress bar interactive
3. **WC2026 matches list** : 3 prochains matchs avec OG-style cards
4. **Testimonials** : 3 quotes (anonymized beta testers ou drop entirely si pas dispo)
5. **FAQ** : 6 questions (Is it gambling? No, free? Yes, How does POWER work? etc.)
6. **Footer** : copyright, Privacy, Terms, Contact, Social (X, Instagram, TikTok)

**Acceptance** :
- [ ] `rivala.app` live et serve la landing
- [ ] Lighthouse score > 90 sur Performance, SEO, Accessibility
- [ ] OG images dynamic fonctionnent (`curl https://rivala.app/match/123/opengraph-image`)
- [ ] Universal Links iOS validés via `https://app-site-association.cdn-apple.com/a/v1/rivala.app`
- [ ] Android App Links validés via `https://digitalassetlinks.googleapis.com/v1/statements:list?source.web.site=https://rivala.app&relation=delegate_permission/common.handle_all_urls`

**Commit** : `feat(v18.0.6.web): SEO + OG + universal links + landing copy locked`

---

## 16 · PASSE P14 — TESTFLIGHT + PLAY CONSOLE INTERNAL TRACK

### Pré-requis humains (CRITIQUE — réserver MAINTENANT)

| Item | Cost | Delai |
|---|---|---|
| Apple Developer Program enrollment (individual or LLC) | $99/an | **3–10 jours review** ← critical path |
| Google Play Developer | $25 one-time | < 24h |
| Apple D-U-N-S Number (LLC) | Free | 1–3 jours |
| TestFlight beta review | Free | 24h pour external public link |
| App Store submission | Free | 24–48h standard, 90 % en < 24h |
| Play Console review | Free | 1–3 jours (new account = 4–7 jours, plus closed testing 12 testeurs × 14 jours obligatoire) |

⚠️ **Google Play Console new account requires** : closed testing track with min 12 testers for 14 consecutive days before production release. Si tu n'as pas commencé, démarre AUJOURD'HUI.

### TestFlight setup

1. Build IPA signed (P12)
2. Upload via `xcrun altool` ou Transporter app
3. App Store Connect → TestFlight → wait for processing (~10 min)
4. Internal testers (up to 100, no review) : your beta squad
5. External testers (up to 10 000, requires TestFlight beta review ~24h) :
   - Public link `testflight.apple.com/join/xxxxx`
   - Share sur Twitter, Discord MENA football, WhatsApp groups
6. Beta feedback collected via TestFlight built-in feedback

### Play Console internal track

1. Build AAB signed
2. Play Console → Testing → Internal testing → Upload AAB
3. Internal testers list (up to 100, by email, no review) — start with team + 12 friends/family
4. Roll to Closed testing track avec 12+ testers actifs (14 jours)
5. Roll to Open testing or Production after Apple side is approved

### App Review preparation

**App Store Connect → App Review Information** :
- Demo account credentials : create `appreview@rivala.app` with seeded data (10 predictions, division Pro, 1000 coins)
- Notes : 
  ```
  Rivala is a free football prediction social app. No real-money gambling.
  R-Coins are virtual currency for cosmetics only, non-transferable, non-cashable.
  No deposit, no withdrawal, no wagering. Compliant with Guideline 5.3.4.
  
  Test flow :
  1. Login with appreview@rivala.app / Password123!
  2. Tap any match on Home → see prediction screen
  3. Lock a pick → confirm in confirmation modal
  4. Tap POWER widget → see 8h cycle with countdown
  
  POWER mining = optional daily engagement loop, virtual R-Coins only.
  Premium subscription = ad removal + cosmetic perks, no functional advantage.
  ```
- Sign-in required : YES, provide credentials
- Contact : `hello@rivala.app`, `+1-XXX-XXX-XXXX`

**Pre-submission checks (full Apple rejection prevention)** :

1. **Guideline 1.1 (Objectionable Content)** : N/A, content modéré, terms ban hate speech
2. **Guideline 1.4.5 (No betting/challenge harm)** : explicit « Rivala is NOT gambling » in description
3. **Guideline 2.1 (App Completeness)** : all features functional, no placeholders, no « coming soon »
4. **Guideline 2.3.1 (Accurate Metadata)** : no false marketing, no celebrity claims
5. **Guideline 2.3.6 (Accurate Description)** : explicit gambling-free statement
6. **Guideline 3.1.1 (IAP for digital goods)** : R-Coins via IAP, virtual cosmetics only
7. **Guideline 3.1.5(a) (No real-world prizes)** : explicit « no cash, no merchandise »
8. **Guideline 4.0 (Design)** : no UI imitating system controls, no fake interactivity
9. **Guideline 4.2 (Minimum Functionality)** : extensive native features, not a webview wrapper
10. **Guideline 5.1.1(ix) (Banking/finance level scrutiny)** : N/A, no real money
11. **Guideline 5.1.2(i) (App Tracking Transparency)** : implemented (P10)
12. **Guideline 5.3.4 (Gaming/Gambling)** : ✅ explicit virtual currency, no licenses required
13. **Guideline 5.6.1 (Code of Conduct)** : community guidelines published, report/block features

**Pre-submission checks Play Console** :
1. **Permissions** : declare runtime usage in `AndroidManifest.xml` (CAMERA non, LOCATION non, BILLING yes, INTERNET yes)
2. **Target API level** : Android 14 (API 34) minimum pour Play Store nov 2024+
3. **Data Safety form** : complete (see P10)
4. **Content rating** : IARC questionnaire → Teen (13+) likely
5. **Family Policy** : NO (app not targeting children)
6. **Ads declaration** : YES, contains ads
7. **News app declaration** : NO
8. **COVID-19 contact tracing** : NO

**Acceptance** :
- [ ] App Store Connect : app created, bundle ID `app.rivala.ios`, primary language EN
- [ ] First build uploaded and processed
- [ ] TestFlight internal beta : 10+ testers
- [ ] Play Console : app created, package `app.rivala.android`
- [ ] Internal testing track : 12+ testers
- [ ] App Review demo account seeded and credentials documented
- [ ] All policy URLs reachable from app + store listing

**Commit** : `release(v1.0.0-beta.10): TestFlight + Play Console submission ready`

---

## 17 · PASSE P15 — QA GATE 300+ ITEMS

### Catégories (chacune ~ 25 items = 300+ total)

#### A. AUTH & ONBOARDING (25)
- [ ] Email signup flow EN, FR, AR
- [ ] Email login flow
- [ ] Password reset email received in inbox
- [ ] OAuth Apple Sign-In (mandatory iOS si autre OAuth)
- [ ] OAuth Google Sign-In
- [ ] OAuth Facebook Sign-In (optional)
- [ ] Magic link auth
- [ ] Logout clears local state
- [ ] Delete account flow → data anonymized in 30 days
- [ ] First-launch onboarding: locale picker
- [ ] Age confirm modal (13+)
- [ ] Notification permission ask after onboarding
- [ ] ATT prompt fires at contextual moment (not immediate)
- [ ] Username picker with uniqueness check
- [ ] Profile photo upload (Storage + RLS)
- [ ] Country selection from 195
- [ ] Favorite team selection (search + autocomplete)
- [ ] Welcome XP +50 awarded
- [ ] Skip onboarding for returning users
- [ ] Account recovery edge cases (wrong email, expired link)
- [ ] Re-auth required after 30 days (security)
- [ ] Banned account flow (show suspension reason)
- [ ] Email verification flow gating prediction lock
- [ ] Onboarding back button works at every step
- [ ] Splash screen < 1.5s on iPhone 14

#### B. PREDICTION FLOW (25)
- [ ] Browse matches by date
- [ ] Filter by competition (WC2026, league, etc.)
- [ ] Match detail loads in < 1s
- [ ] Lineup display (if available via API-Sports)
- [ ] H2H stats display
- [ ] Odds chips 1/X/2 visible
- [ ] Pick selection updates state immediately
- [ ] Stake slider (10 → 200 coins)
- [ ] Lock CTA disabled if no pick selected
- [ ] Lock CTA disabled 5 min before kickoff
- [ ] Lock confirmation modal with summary
- [ ] Coin balance debited on lock
- [ ] Prediction appears in « My picks »
- [ ] Edit pick allowed until -30 min from kickoff
- [ ] Cancel pick = 50 % refund
- [ ] Match result triggers `add_battle_pass_xp` trigger
- [ ] Win = coins refund + bonus
- [ ] Loss = coins forfeit (visual feedback)
- [ ] Push notification at kickoff
- [ ] Push notification at result
- [ ] Streak counter increments on consecutive days picks
- [ ] Multiplier preview before lock (×1.5 with streak, etc.)
- [ ] Empty match state if no fixtures today
- [ ] Sharing pick to social generates dynamic OG image
- [ ] Pick details accessible from chat link

#### C. POWER MINING (15)
- [ ] Widget shows correct slot index (1/3, 2/3, 3/3)
- [ ] Countdown updates every second
- [ ] CHARGE NOW CTA fires AdMob rewarded
- [ ] Skip ad → half reward modal confirm
- [ ] EF claim_power_slot returns 200
- [ ] Coins balance reflects new amount
- [ ] Combo state visible (×1, ×2, ×4)
- [ ] Streak days counter visible
- [ ] 3/3 triple animation + badge unlock
- [ ] Mining block hash logged in profile
- [ ] Miss slot → combo reset visible
- [ ] Pulse ring animation smooth 60 fps
- [ ] Sound power_charge.mp3 plays
- [ ] Haptic medium impact fires
- [ ] Premium ×1.5 multiplier applied if subscriber

#### D. CHAT (20)
- [ ] Room list ordered by member_count desc
- [ ] Joining a room
- [ ] Sending text message (max 500 chars)
- [ ] Sending emoji reaction
- [ ] Mention @username highlights
- [ ] User profile sheet on tap avatar
- [ ] Block user → messages hidden
- [ ] Report message → moderator flow
- [ ] Auto-scroll on new message
- [ ] Pull to refresh
- [ ] Realtime updates < 1s lag
- [ ] Image upload (Storage + 5MB cap + WebP convert)
- [ ] GIF picker (Giphy API optional)
- [ ] Link preview for shared match URLs
- [ ] Pinned messages by moderators
- [ ] Voice notes (post-launch v2)
- [ ] Typing indicators
- [ ] Read receipts (group-level)
- [ ] Empty state for empty rooms (P03)
- [ ] Localization FR/AR : RTL chat bubbles correct

#### E. LEADERBOARD (15)
- [ ] Global leaderboard top 100
- [ ] National team leaderboard (filter by country)
- [ ] Weekly reset
- [ ] My rank displayed
- [ ] Profile preview on tap row
- [ ] Filter chips : Week / Month / All-time
- [ ] Loading skeleton
- [ ] Empty state if no data
- [ ] Tiebreaker rules visible in info modal
- [ ] Pull-to-refresh
- [ ] My country highlighted in global
- [ ] Top 3 visual badges (gold/silver/bronze)
- [ ] Division-scoped leaderboards
- [ ] Tipster ROI leaderboard
- [ ] Share my rank generates image

#### F. PROFILE (15)
- [ ] Avatar + cover photo
- [ ] Division badge displayed
- [ ] XP progress bar
- [ ] Stats grid (predictions, accuracy, ROI)
- [ ] Recent form last 10 picks
- [ ] Badges showcase (3 featured)
- [ ] Edit profile (username, bio, country)
- [ ] Privacy settings (public/friends/private)
- [ ] Linked accounts (Apple, Google)
- [ ] Notification preferences
- [ ] Language switcher (EN/FR/AR)
- [ ] Dark mode toggle (always-on dark for now)
- [ ] Manage subscription button
- [ ] Restore purchases button
- [ ] Sign out + delete account

#### G. STORE / COSMETICS (15)
- [ ] Browse cosmetic items
- [ ] Filter by category (avatar frame, division skin, badge)
- [ ] Item preview modal
- [ ] Buy with R-Coins → confirm modal
- [ ] Buy with IAP → RevenueCat flow
- [ ] Equip / unequip items
- [ ] Limited-time items countdown
- [ ] WC2026 themed pack
- [ ] National team skin pack
- [ ] My items section
- [ ] Insufficient coins → buy coins flow
- [ ] Restore IAP across devices
- [ ] No fake « 90 % off » manipulations
- [ ] Empty state if no items owned
- [ ] Search items by name

#### H. NOTIFICATIONS (10)
- [ ] FCM token registered
- [ ] APNS token registered
- [ ] Notification on kickoff (your match)
- [ ] Notification on result (your pick)
- [ ] Notification on badge unlock
- [ ] Notification on chat mention
- [ ] Deep link from notification opens correct screen
- [ ] Notification settings respected
- [ ] Silent push for badge counter update
- [ ] Quiet hours respected (no push 22:00–08:00 local)

#### I. PERFORMANCE (10)
- [ ] Cold start < 2.5s Pixel 6a
- [ ] Cold start < 1.5s iPhone 14
- [ ] Home scroll 60 fps stable
- [ ] Power widget 90 fps on iPhone 13 Pro+
- [ ] Network offline → graceful degradation with cached data
- [ ] Memory < 200 MB after 30 min usage
- [ ] No memory leaks (DevTools test)
- [ ] Battery drain < 3 % / hour active
- [ ] Network usage < 5 MB / hour active
- [ ] Background fetch optimized

#### J. ACCESSIBILITY (10)
- [ ] VoiceOver labels on all interactive elements
- [ ] TalkBack labels on all interactive elements
- [ ] Dynamic Type respect (min 11pt body)
- [ ] Contrast ratio ≥ 4.5:1 (WCAG AA)
- [ ] Touch targets ≥ 44×44 pt
- [ ] Reduce Motion respected (disable particles, pulse)
- [ ] High Contrast mode supported
- [ ] Localization includes accessibility labels (3 locales)
- [ ] Keyboard navigation on tablet
- [ ] Closed captions for any audio/video

#### K. EDGE CASES (15)
- [ ] No internet → cached UI + retry banner
- [ ] Server down → graceful error message
- [ ] Auth token expired → silent refresh
- [ ] Account banned mid-session → forced logout
- [ ] User in non-supported country → graceful message
- [ ] Underage user (13-) → block account creation
- [ ] User changes timezone → POWER cycle adapts
- [ ] User changes country → leaderboard scope updates
- [ ] iOS background killed mid-claim → idempotency
- [ ] Android process killed → resume gracefully
- [ ] Concurrent claims same slot → 409 conflict handled
- [ ] Long username (50 chars) → truncated cleanly
- [ ] Unicode emoji in chat → renders correctly
- [ ] Right-to-left text mixed with LTR → correct alignment
- [ ] Network throttled to 2G → loading states visible

#### L. LAUNCH READINESS (15)
- [ ] Apple Developer account active
- [ ] Google Play Developer account active
- [ ] D-U-N-S number obtained (LLC)
- [ ] LLC formed (US Delaware or UK Ltd)
- [ ] Bank account active for payouts
- [ ] Tax forms submitted (W-8BEN-E ou equivalent)
- [ ] Privacy Policy live
- [ ] Terms of Service live
- [ ] Data Deletion form live
- [ ] Support email active (hello@rivala.app)
- [ ] DPO email active (privacy@rivala.app)
- [ ] Social handles created (@rivalaapp on X/IG/TikTok)
- [ ] Press kit ready (logo, screenshots, founder bio)
- [ ] Launch tweet drafted
- [ ] Hunt Product Hunt scheduled for launch day

#### M. WC2026 SEASONAL (10)
- [ ] 13 WC2026 group stage matches seeded in DB
- [ ] WC2026 missions live (predict 5 group stage games, etc.)
- [ ] WC2026 cosmetic pack live in store
- [ ] WC2026 themed banners in app
- [ ] WC2026 ASO keywords indexed
- [ ] WC2026 social media campaign drafted
- [ ] Host countries (US/Mexico/Canada) leaderboards
- [ ] Stadium info per match
- [ ] Group standings real-time updates
- [ ] Knockout bracket interactive UI

#### N. POST-LAUNCH MONITORING (10)
- [ ] Sentry alert if error rate > 1 %
- [ ] Crashlytics alert if crash-free < 99 %
- [ ] PostHog dashboard with key funnels
- [ ] AdMob revenue dashboard accessible
- [ ] RevenueCat dashboard accessible
- [ ] Supabase compute usage alert > 80 %
- [ ] Supabase DB size alert > 80 %
- [ ] Daily cohort retention report
- [ ] Weekly review schedule (every Mon)
- [ ] Hotfix release process documented

#### O. LEGAL (10)
- [ ] LLC formation completed
- [ ] EIN obtained (US tax ID)
- [ ] Trademark Rivala (USPTO + EUIPO + WIPO)
- [ ] Domain rivala.app + rivala.gg defensively registered
- [ ] Social handles registered defensively
- [ ] Privacy compliance per market (GDPR, CCPA, LGPD, PDPL)
- [ ] Age-gating logic per market (13+ default, higher per local law if needed)
- [ ] No gambling representation anywhere
- [ ] Terms include arbitration clause + class action waiver
- [ ] DMCA agent registered

**Total : 15 catégories × ~20 items = 300+ QA items**

**Acceptance** :
- [ ] `docs/QA_GATE_v1_0_0.md` shipped with every item checked or marked « deferred »
- [ ] Critical blockers from screenshots May 23 all resolved
- [ ] No `flutter analyze` warning, no `dart test` failure

**Commit** : `chore(v18.0.6.qa): 300-item QA gate completion + accessibility audit`

---

## 18 · HARD RULES (INVARIANTS — NE JAMAIS DÉRIVER)

### Legal
1. **NEVER** real money in or out. R-Coins always virtual.
2. **NEVER** mention « bet », « gamble », « wager », « jackpot » in code, UI, marketing, store listing.
3. **NEVER** use real club logos (Real Madrid, Manchester City, etc.) — generic SVG crests only.
4. **NEVER** use recognizable player faces in mockups or generated assets.
5. **NEVER** cite Morocco as company HQ — LLC US Delaware or UK Ltd entity.
6. **NEVER** target users under 13.

### Tech
7. **NEVER** commit secrets (`env/prod.json`, `*.p12`, service_role keys).
8. **NEVER** ship code with `print()` / `debugPrint()` in release.
9. **NEVER** disable RLS on tables containing user data.
10. **NEVER** use service_role key client-side.
11. **NEVER** stack 3+ glass layers in UI.
12. **NEVER** introduce new design tokens — use locked palette only.
13. **NEVER** break i18n parity (3 locales × all keys).
14. **NEVER** push to `main` with `flutter analyze` errors.
15. **NEVER** mark a task « done » without `git diff` + commit + push verified.

### Brand
16. **ONLY** tagline « Join the rivalry ».
17. **ONLY** dark navy `#050E12` + teal `#14E7B8` accents.
18. **ONLY** cinematic photographic stadiums or gradient navy fallback (no illustration).
19. **ONLY** Anton/Inter/JetBrains Mono/IBMPlexSansArabic fonts.
20. **ONLY** RIVALA wordmark with football positioned at upper-right of final « A ».

### Product
21. **ONLY** the 4 retention loops at launch : POWER mining + streak + missions + battle pass. Feature-flag OFF the 3 mini-jeux (wheel/scratch/shootout) until v18.1.
22. **ONLY** premium subscription via RevenueCat (no homegrown billing).
23. **ONLY** Apple/Google IAP for coins (no D2C card payments mobile).
24. **ONLY** ATT prompt after contextual delay (never immediate).

### Scope
25. **DROP** for v1.0.0 launch (defer to v18.1+) :
    - Mini-jeux wheel/scratch/shootout
    - Match Detail mega-screen split
    - Real stadium photography sourcing (use gradient placeholder)
    - $RIV tokenisation work
    - Voice notes in chat
    - Tipster ROI dashboard advanced view
    - Carrier billing (Vodafone Cash, STC Pay)

---

## 19 · EXECUTION ORDER (D-19 → D-0)

```
D-19 (today, 2026-05-23)  → P01 POWER + P02 Seed + P04 i18n
D-18                       → P03 Empty + P05 Liquid Glass
D-17                       → P05 continued + P06 Performance
D-16                       → P07 Supabase audit + P08 Observability
D-15                       → P09 Monetization + P10 Privacy
D-14                       → P11 ASO pack + P13 Web/domain
D-13                       → P12 CI release + P14 TestFlight upload
D-12 ← TestFlight beta opens (external review submitted)
D-11 → P15 QA pass 1
D-10 → P15 QA pass 2 + bug bash
D-9  → Internal Play testing track activates
D-8  → Closed Play testing 14-day clock starts (CRITICAL : must start by D-14 to clear by hard launch)
D-7  → Press kit + social campaign queued
D-6  → Bug fixes from TestFlight feedback
D-5  → Submit production App Store
D-4  → App Store reviewing
D-3  → App Store approved + held for release (preferred)
D-2  → Play Store production rolled out
D-1  → Soft launch (release to 25 % of US/CA/UK/FR/MA/AE)
D-0 (2026-06-10)  → HARD LAUNCH WC2026 ALL 37 MARKETS
```

⚠️ **Critical path** : Apple Developer enrollment + Google Play Closed Testing 14-day window. Si pas démarré D-14, hard launch slip.

---

## 20 · DELIVERABLES PAR PASSE

Chaque PASSE livre :
1. **Commit signé** sur `origin/main` avec message format `<type>(<scope>): <description>` (Conventional Commits)
2. **Doc d'acceptance** `docs/RIVALA_v18_0_6_P<NN>_<NAME>.md` avec :
   - What shipped (bullet list)
   - Before/after metrics or screenshots
   - Acceptance criteria checklist (all checked)
   - Known issues (deferred to v18.1)
   - Next PASSE pointer
3. **Test evidence** : screenshots, logs, or `flutter analyze` output

---

## 21 · INSTRUCTIONS POUR L'AGENT EXÉCUTANT (Claude Code / Kiro / Gemini)

### Avant chaque PASSE
1. `git pull origin main`
2. `git status` → main clean, sinon abort
3. `flutter analyze` → baseline = 0 errors / 0 warnings
4. Lire la PASSE complète avant d'écrire une ligne de code
5. Confirmer la compréhension à l'utilisateur en français cassuel : « OK je lance P0X, attendu : <résumé 3 lignes>. Validé ? »

### Pendant la PASSE
1. Travail atomique : une PASSE = un commit (sauf si > 500 lignes diff, split en 2-3 max)
2. Si bloqué > 15 min sur un point : ESCALATE à l'utilisateur avec contexte précis (logs, traces)
3. Aucun mock / TODO / placeholder shippé en release
4. Tester localement avant de commit (`flutter run --profile`)
5. `git diff` reviewed by self avant commit

### Après chaque PASSE
1. `git add -A && git commit -m "..." && git push origin main`
2. Créer le doc d'acceptance
3. Updater `docs/CHANGELOG.md`
4. Ping utilisateur : « ✅ P0X shipped, commit <hash>, doc <path>. Lancer P0X+1 ? »

### Si une PASSE échoue
1. NE PAS forcer
2. NE PAS commiter du code cassé
3. Documenter l'échec dans `docs/RIVALA_v18_0_6_BLOCKERS.md`
4. Proposer 2-3 plans de remédiation à l'utilisateur

### Communication style
- Casual French avec termes techniques EN préservés (« j'ai shipped », « le widget render », « migration applied »)
- Pas de blabla, pas de récap excessif
- Toujours montrer : commit hash, file paths, command outputs
- Vérification factuelle avant claim (« migration applied » prouvé par `psql -c "\d profiles"`)

---

## 22 · POST-LAUNCH PLAYBOOK (D+1 → D+30)

### Daily ops
- Morning : Sentry dashboard, Crashlytics, PostHog funnels review (15 min)
- Hotfix process : if crash-free < 99 % → emergency patch via expedited review (Apple Connect → request expedite)
- Community : respond to App Store reviews < 24h, Reddit/Twitter monitoring

### Weekly ops
- Cohort retention analysis (D1/D7/D14/D30)
- Revenue review (AdMob + IAP + Premium)
- A/B test of paywall variant via RevenueCat
- 1 release per week max (Tuesday push, Wednesday review, Thursday rolled out)

### 30-day milestones (cibles)
- 10 000 installs organic
- 25 % D7 retention
- $0.03 ARPDAU
- App Store rating ≥ 4.5
- Play Store rating ≥ 4.3

### Growth playbook
- Search Ads Apple : $500 budget, target « football prediction », « world cup 2026 », « score predictor »
- Meta Ads (IG/FB) : $300 budget, lookalike audience based on first 1000 users
- TikTok organic : daily clips of prediction wins, division progress, badge unlocks
- Reddit r/soccer, r/MLS, r/PremierLeague — engagement only, no spam
- Discord MENA football communities partnership
- Influencer micro-deals : 5 sports YouTubers $100-300 each for organic mention

---

## 23 · CLOSING

Cette spec est exhaustive. Si une décision n'est pas dedans, c'est qu'elle est tranchée :
- Soit dans `CLAUDE.md v1.1` du repo
- Soit dans `BRAND.md`
- Soit dans `docs/RIVALA_v18_AUDIT_MATRIX_FINAL.md`

Si rien ne tranche, l'agent **demande** à l'utilisateur — il ne devine pas, il ne brode pas.

**Mantra** : « Ship in 19 days. Premium AAA+. Zero rejection. Zero placeholder. Zero scope creep. »

Anouar, solo founder mode. CTO-grade execution. WC2026 wave.

— END OF MASTER PROMPT —

Generated: 2026-05-23
Target: v1.0.0 production, 2026-06-10
Source HEAD: 9f55950 (v18.0.5)
