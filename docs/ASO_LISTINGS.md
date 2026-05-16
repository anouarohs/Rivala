# Rivala — ASO Listings (D9.001 — D9.008)

Generated 2026-05-16 — pre-launch June 10 2026.

This document is the authoritative source for App Store Connect +
Google Play Console listing copy. Designers / marketing should pull
from here (NOT from one-off Notion pages) so the localized strings
ship to both stores in lockstep.

## App name + subtitle (30 chars each)

| Locale | Name (30)                      | Subtitle (30)                      |
| ------ | ------------------------------ | ---------------------------------- |
| FR     | `Rivala : Pronostics Foot`     | `Le réseau social du foot MENA`    |
| EN     | `Rivala: Football Predictions` | `The social football network MENA` |
| AR     | `ريفالا: توقعات كرة القدم`     | `الشبكة الاجتماعية لكرة القدم`     |

## Keywords (iOS, 100 chars max)

```
FR : pronostic,foot,mondial,WC2026,prediction,paris,tipster,fantasy,derby,ligue,maroc,maghreb
EN : football,prediction,worldcup,WC2026,tipster,fantasy,derby,league,morocco,maghreb,soccer
AR : توقعات,كرة,القدم,مونديال,WC2026,خبير,توقع,دربي,دوري,المغرب,المغرب العربي
```

## Description (4000 chars max, 5-section structure)

### FR template

```
[HERO]
Rivala est le réseau social football où les rivaux MENA se mesurent.
Pronostiqueur du dimanche ou tipster expérimenté, ton instinct foot
mérite une arène à sa hauteur.

[FEATURES]
* Pronostics live sur tous les matchs majeurs (Coupe du Monde 2026,
  Champions League, Premier League, Liga, Botola, CAF)
* Wheel 3D quotidien, scratch holographique, mini-shootout pour
  gagner des R-Coins virtuels
* Stade tipster: profil public, abonnés, statistiques transparentes
* Leaderboard global + par pays + classement entre amis

[SOCIAL]
Chat live par match, salons fans par club, derby weeks WC2026,
country wars Maroc-Algérie-Tunisie-Égypte. Vibe en arabe, français,
anglais.

[TRUST]
Aucun argent réel ne peut être gagné, échangé ou retiré. Les R-Coins
sont une monnaie virtuelle 100% in-app. Réservé aux 18 ans et plus.
Conformité Apple 5.3.3 et GDPR.

[CTA]
Télécharge Rivala maintenant. Le coup d'envoi de la Coupe du Monde
2026 (Maroc-Brésil 14 juin) sera l'aréne ultime. Ne reste pas sur le
banc.
```

### EN + AR templates

(Same 5-section structure, translated.)

## Screenshots (mandatory)

iOS — 1284 × 2778 (iPhone 6.7" Pro Max):

1. Hero: live match + 2 picks animated + tagline
2. Tipster profile + verification badge + follower count
3. Wheel 3D + R-Coin gain
4. Leaderboard + flag MA/DZ/TN
5. Match detail with community picks split
6. Stand visibility + premium badge

Android — 1080 × 1920:
Same 6 screens + 2 extra (Premium paywall, Responsible Play settings).

## App Preview video (30 seconds)

Storyboard:

- 0–3 s : logo wordmark + tagline "Et toi, tu pronostiques ?"
- 4–10 s : Feature 1 — pick + score live update
- 11–18 s : Feature 2 — wheel + scratch holo
- 19–26 s : Feature 3 — leaderboard + community
- 27–30 s : CTA + logo final

Audio: instrumental MENA-flavored (Arabic percussion + electronic).
No copyrighted music.

## In-App Events (App Store Connect)

| Event               | Window          | Subtitle                                   |
| ------------------- | --------------- | ------------------------------------------ |
| WC2026 Derby Week   | 13–20 June 2026 | "All Maghreb derbies, one week"            |
| Underdog Tuesday    | Recurring       | "Free amplification on the daily underdog" |
| Tipster of the Week | Recurring       | "Vote for the most accurate tipster"       |

Each event needs a 1080×1920 cover image (saved in
`assets/aso/inapp_events/`).

## Pre-launch checklist

- [ ] Listing copy reviewed by native AR + FR speakers
- [ ] Screenshots pixel-perfect (no Lorem placeholders, real data)
- [ ] App Preview video < 500 MB
- [ ] All in-app event covers uploaded
- [ ] Privacy nutrition labels filled (data collected per AppPrivacy.md)
- [ ] Age rating questionnaire answered (17+ for sports betting context
      even though virtual currency only — be conservative)
- [ ] Apple Search Ads campaign drafted (post-approval)
- [ ] Google Play store listing experiments configured (A/B icon)
