# Rivala — Store Submission Metadata

**Status**: Submission-ready (S70 Pass E.11)
**Version targeted**: 1.0.0-beta.2 (`pubspec.yaml`)
**Locales**: en (primary), fr, ar
**Sibling**: `ASO_STRATEGY.md` (long-form positioning) — this file is the
character-counted source of truth for App Store Connect + Play Console fields.

> Everything below is copy-paste ready. Each block lists the platform's hard
> character limit and the actual string length to make audit trivial. If you
> edit a string, re-run `python scripts/copy_audit.py asometa` (F.1) before
> committing.

---

## Common (shared across locales)

| Field                | Value                                    |
| -------------------- | ---------------------------------------- |
| Bundle ID iOS        | `app.rivala.rivala` (placeholder — swap for production)         |
| Application ID Android | `app.rivala.rivala` (placeholder)      |
| Primary category     | Sports                                   |
| Secondary category   | Social Networking                        |
| Age rating iOS       | **18+** (Frequent/Intense Simulated Gambling + developer-assigned minimum age) — voir `RIVALA_S117_AGE_RATING.md` |
| Content rating Play  | **Mature 17+ / 18+** (IARC : simulated gambling déclaré fréquent, UGC chat non modéré en temps réel) |
| Privacy policy URL   | `https://rivala.app/privacy`             |
| Support URL          | `https://rivala.app/support`             |
| Marketing URL        | `https://rivala.app`                     |
| Copyright            | © 2026 Rivala                            |
| Pricing              | Free with In-App Purchases               |

---

## 🇬🇧 English (Primary — `en-US`)

### App Store

| Field             | Limit | Length | Value |
| ----------------- | ----- | ------ | ----- |
| App Name          | 30    | 28     | `Rivala: Football Predictions` |
| Subtitle          | 30    | 26     | `Predict, Compete, Climb Up` |
| Promotional Text  | 170   | 134    | `Predict every match, win coins, and climb the global leaderboard. Live chat rooms for every game. Built for fans who love the rivalry.` |
| Keywords (CSV)    | 100   | 99     | `football,soccer,predictions,live scores,leaderboard,tipster,fantasy,EPL,la liga,UCL,fans,chat,coins` |

### Google Play

| Field             | Limit | Length | Value |
| ----------------- | ----- | ------ | ----- |
| Title             | 30    | 28     | `Rivala: Football Predictions` |
| Short Description | 80    | 80     | `Predict matches, climb the leaderboard, and chat live with rival fans worldwide.` |

### Long Description (4000 chars iOS / Play, identical text)

```
Predict every kick. Climb every division. Rivala is the football social network for fans who actually know the game.

WHY RIVALA
Most football apps just show scores. Rivala is built around the *predictions* — turning every fixture into a stake on your reputation. Rack up correct picks, climb the divisions, and watch your name rise on the global leaderboard.

LIVE PREDICTIONS
- Pick the result, score, or specific events for every match
- Boost your stake with seasonal limited-edition cosmetics
- Watch your accuracy turn into divisional rank, not just a number

LIVE CHAT ROOMS
- Every match has its own live room
- Country, league, and regional rooms always open
- Verified Tipsters get a badge — follow the ones with real records

LEADERBOARDS THAT MEAN SOMETHING
- Rivala uses a competitive division system: League 1, Champions, Elite, Legend
- Promotion and relegation every season — no resting on old wins
- Compete by country, by club, or globally

MINI-GAMES BETWEEN FIXTURES
- Penalty Shootout: 5 free shots a day, swipe to aim
- Rival Wheel: free spin every 72 hours plus paid spins
- Daily missions and a streak system that actually rewards consistency

100% VIRTUAL ECONOMY
Rivala is NOT a gambling app. Coins are virtual, can't be cashed out, and have no real-money value. We're built around skill, knowledge, and social pride.

LANGUAGES
English · Français · العربية. RTL fully supported.

PRIVACY
We collect only what's needed for the app to work. No ad tracking. No IDFA reads. See our privacy policy at rivala.app/privacy.

Football is a sport of opinions. Rivala is where you prove yours.
```

### What's New (release notes 1.0.0)

```
Welcome to Rivala v1.0! 🎯
- Live match predictions with division ranking
- Real-time chat rooms for every fixture
- Penalty Shootout & Rival Wheel mini-games
- Global, country, and club leaderboards
- Full English, French, and Arabic support
```

### iOS Screenshot captions (3 — 6.7" + 6.5" + 5.5" + iPad Pro 13" + 12.9")

1. `Predict every match. Climb every division.`
2. `Live chat rooms for every fixture worldwide.`
3. `Rival Wheel and Shootout — your daily edge.`

### Android Screenshot captions (8 — Phone + 7" tablet + 10" tablet)

1. `Predict matches, climb the leaderboard.`
2. `Live chat rooms for every game.`
3. `Mini-games to grow your coin stack.`
4. `Verified tipsters with real records.`
5. `Compete by country, club, or globally.`
6. `Daily missions and reward streaks.`
7. `Customizable avatars and badges.`
8. `100% virtual coins — no gambling.`

### Feature Graphic caption (Play 1024×500)

```
Rivala — Where Football Fans Compete
```

---

## 🇫🇷 Français (`fr-FR`)

### App Store

| Field             | Limit | Length | Value |
| ----------------- | ----- | ------ | ----- |
| App Name          | 30    | 20     | `Rivala : Pronos Foot` |
| Subtitle          | 30    | 24     | `Prédis, Affronte, Domine` |
| Promotional Text  | 170   | 136    | `Prédis chaque match, gagne des coins, grimpe le classement mondial. Salons de chat live pour chaque rencontre. Fait pour les vrais fans.` |
| Keywords (CSV)    | 100   | 98     | `foot,football,pronostics,scores live,classement,tipster,fantasy,ligue 1,champions league,fans,chat` |

### Google Play

| Field             | Limit | Length | Value |
| ----------------- | ----- | ------ | ----- |
| Title             | 30    | 20     | `Rivala : Pronos Foot` |
| Short Description | 80    | 72     | `Prédis les matchs, grimpe le classement, débats en live avec les rivaux.` |

### Long Description (FR)

```
Prédis chaque tir. Grimpe chaque division. Rivala est le réseau social foot pour les fans qui connaissent vraiment le jeu.

POURQUOI RIVALA
La plupart des apps foot ne montrent que les scores. Rivala est construite autour des *pronostics* — chaque match devient une mise sur ta réputation. Enchaîne les bons picks, grimpe les divisions, et regarde ton nom s'élever au classement mondial.

PRONOS LIVE
- Prédis le résultat, le score, ou des événements précis pour chaque match
- Augmente ta mise avec des cosmétiques limités saisonniers
- Ta précision se transforme en rang divisionnel, pas juste un chiffre

SALONS DE CHAT LIVE
- Chaque match a son salon en direct
- Salons pays, ligue et régionaux toujours ouverts
- Les Tipsters Vérifiés ont un badge — suis ceux qui ont vraiment un track record

CLASSEMENTS QUI VEULENT DIRE QUELQUE CHOSE
- Rivala utilise un système divisionnel : Ligue 1, Champions, Elite, Legend
- Montées et descentes chaque saison — pas de repos sur tes vieux succès
- Affronte par pays, par club, ou globalement

MINI-JEUX ENTRE LES MATCHS
- Penalty Shootout : 5 tirs gratuits par jour, swipe pour viser
- Rival Wheel : tour gratuit toutes les 72h + tours payants
- Missions quotidiennes et système de série qui récompense la régularité

ÉCONOMIE 100% VIRTUELLE
Rivala n'est PAS une app de paris. Les coins sont virtuels, ne peuvent pas être encaissés, et n'ont aucune valeur monétaire. On est bâti sur la compétence, la connaissance, la fierté sociale.

LANGUES
Français · English · العربية. RTL totalement supporté.

CONFIDENTIALITÉ
On collecte seulement ce qu'il faut pour que l'app fonctionne. Pas de tracking publicitaire. Pas de lecture IDFA. Politique : rivala.app/privacy.

Le foot est un sport d'opinions. Rivala est l'endroit où tu prouves la tienne.
```

### What's New (FR)

```
Bienvenue dans Rivala v1.0 ! 🎯
- Pronostics live avec classement divisionnel
- Salons de chat en temps réel pour chaque match
- Mini-jeux Penalty Shootout & Rival Wheel
- Classements mondiaux, pays, et club
- Français, English, et arabe pleinement supportés
```

### iOS Screenshot captions (FR)

1. `Prédis chaque match. Grimpe chaque division.`
2. `Salons de chat live pour chaque rencontre.`
3. `Rival Wheel et Shootout — ton edge quotidien.`

### Android Screenshot captions (FR)

1. `Prédis les matchs, grimpe le classement.`
2. `Salons de chat live pour chaque match.`
3. `Mini-jeux pour faire grossir ton stack.`
4. `Tipsters vérifiés avec un vrai track record.`
5. `Affronte par pays, par club, ou globalement.`
6. `Missions quotidiennes et série de récompenses.`
7. `Avatars et badges personnalisables.`
8. `Coins 100% virtuels — pas de paris.`

### Feature Graphic caption (FR)

```
Rivala — Là où les fans de foot s'affrontent
```

---

## 🇸🇦 العربية (`ar-SA`)

### App Store

| Field             | Limit | Length | Value |
| ----------------- | ----- | ------ | ----- |
| App Name          | 30    | 20     | `ريفالا: توقعات الكرة` |
| Subtitle          | 30    | 23     | `توقّع، نافس، اصعد القمة` |
| Promotional Text  | 170   | 121    | `توقّع كل مباراة، اربح كوينز، واصعد جدول الترتيب العالمي. غرف دردشة مباشرة لكل لقاء. صُمّمت للمشجّع الذي يعرف الكرة فعلاً.` |
| Keywords (CSV)    | 100   | 83     | `كرة قدم,توقعات,نتائج مباشرة,ترتيب,خبراء,الدوري السعودي,دوري أبطال آسيا,مشجعين,دردشة` |

### Google Play

| Field             | Limit | Length | Value |
| ----------------- | ----- | ------ | ----- |
| Title             | 30    | 20     | `ريفالا: توقعات الكرة` |
| Short Description | 80    | 63     | `توقّع المباريات، اصعد جدول الترتيب، وتناقش مباشرة مع المنافسين.` |

### Long Description (AR)

```
توقّع كل تسديدة. اصعد كل درجة. ريفالا هي الشبكة الاجتماعية الكروية للمشجّع الذي يعرف اللعبة فعلاً.

لماذا ريفالا
معظم تطبيقات الكرة تعرض النتائج فقط. ريفالا مبنيّة حول *التوقعات* — كل مباراة تتحوّل إلى رهان على سمعتك. اجمع توقعات صحيحة، اصعد الدرجات، وشاهد اسمك يرتفع في الترتيب العالمي.

توقعات مباشرة
- توقّع النتيجة، أو السكور، أو أحداث محدّدة لكل مباراة
- ضاعف رهانك بإكسسوارات موسمية محدودة
- دقّتك تتحوّل إلى مرتبة درجاتية، وليست مجرّد رقم

غرف دردشة مباشرة
- لكل مباراة غرفتها الخاصة على الهواء
- غرف للدول والبطولات والمناطق مفتوحة دائماً
- الخبراء الموثّقون يحملون شارة — تابع من لديه سجلّ حقيقي

ترتيبات لها معنى
- ريفالا تستخدم نظام درجات تنافسي: درجة الدوري، الأبطال، النخبة، الأسطورة
- صعود وهبوط كل موسم — لا مجال للارتياح على إنجازات قديمة
- نافس حسب الدولة، أو النادي، أو على المستوى العالمي

ألعاب مصغّرة بين المباريات
- ضربات الجزاء: ٥ ركلات مجّانية يومياً، اسحب لتسدّد
- عجلة المنافس: لفّة مجانية كل ٧٢ ساعة بالإضافة للّفّات المدفوعة
- مهام يومية ونظام سلسلة يكافئ الانتظام فعلاً

اقتصاد افتراضي 100%
ريفالا ليست تطبيق مراهنات. الكوينز افتراضية، لا يمكن سحبها، وليس لها قيمة نقدية. نحن مبنيّون على المهارة والمعرفة والفخر الاجتماعي.

اللغات
العربية · English · Français. دعم كامل للكتابة من اليمين إلى اليسار.

الخصوصية
نجمع فقط ما تحتاجه لتشغيل التطبيق. لا تتبّع إعلاني. لا قراءة لـ IDFA. سياستنا: rivala.app/privacy.

الكرة رياضة آراء. ريفالا هي المكان الذي تُثبت فيه رأيك.
```

### What's New (AR)

```
أهلاً بك في ريفالا الإصدار 1.0! 🎯
- توقعات مباشرة مع نظام ترتيب درجاتي
- غرف دردشة على الهواء لكل مباراة
- لعبتا ضربات الجزاء وعجلة المنافس
- ترتيب عالمي، حسب الدولة، وحسب النادي
- دعم كامل للعربية والإنجليزية والفرنسية
```

### iOS Screenshot captions (AR)

1. `توقّع كل مباراة. اصعد كل درجة.`
2. `غرف دردشة مباشرة لكل لقاء.`
3. `عجلة المنافس وضربات الجزاء — تفوّقك اليومي.`

### Android Screenshot captions (AR)

1. `توقّع المباريات، اصعد جدول الترتيب.`
2. `غرف دردشة مباشرة لكل مباراة.`
3. `ألعاب مصغّرة لتنمية رصيدك من الكوينز.`
4. `خبراء موثّقون بسجلّ حقيقي.`
5. `نافس حسب الدولة أو النادي أو عالمياً.`
6. `مهام يومية ومكافآت السلسلة.`
7. `أفاتارات وشارات قابلة للتخصيص.`
8. `كوينز افتراضية 100% — لا مراهنات.`

### Feature Graphic caption (AR)

```
ريفالا — حيث يتنافس مشجّعو الكرة
```

---

## Compliance check

Every block in this file is audited against LAW-13 (copy audit) before
release. The hard rules are:

- **No real-money / cash-out language**: never say "win cash", "cash out",
  "real money", "paris en ligne", "مراهنات نقدية". The "100% virtual
  economy" disclaimer in each long description is non-negotiable.
- **No guaranteed-outcome language**: never "guaranteed picks",
  "garantie de gain", "ربح مضمون".
- **No tracking promises we don't keep**: the "no IDFA reads, no ad
  tracking" line in each long description must stay synced with
  `PrivacyInfo.xcprivacy` (`NSPrivacyTracking = false`) and the absence
  of `NSUserTrackingUsageDescription` in `Info.plist`.
- **Subtitle ≠ Promotional Text**: Apple rejects metadata where the two
  are identical or near-duplicates.
- **Arabic locale uses Arabic numerals where it reads naturally** (`٥
  ركلات`, `٧٢ ساعة`) but keeps Latin digits in version strings (`v1.0`).

If any of these are violated, the build is held — fix the metadata and
re-submit before triggering a new build upload.

---

## Apple Connect submission ordering

The character-counted strings above map onto the Connect form fields in
this order so a copy-paste session takes ≤ 8 minutes per locale:

1. App Name
2. Subtitle
3. Promotional Text (can be updated post-launch without a new binary —
   safe place for short-term campaigns)
4. Long Description
5. Keywords (CSV exactly as shown — Connect strips trailing whitespace
   automatically)
6. What's New (per release)
7. Screenshot captions (one per device-class line)
8. Marketing URL / Support URL / Privacy Policy URL (already in
   "Common" above)

## Play Console submission ordering

1. Title
2. Short Description
3. Long Description (Play has slightly different rendering — line breaks
   become double-line in Play but single-line in Apple. The text above
   was authored to read correctly in both)
4. Feature Graphic caption (overlay on the 1024×500 graphic — see
   `shared/brand/play-feature-graphic.psd` once G.1/G.4 lands)
5. Screenshot captions
6. What's New
7. Privacy Policy URL
