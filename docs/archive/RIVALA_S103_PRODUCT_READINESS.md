# S103 — PRODUCT READINESS (capstone #14)

> 2026-07-05 · HEAD ~45eca55 · Le rollup final : chaque ligne renvoie à un
> audit détaillé existant. « Fait = prouvé » — grep count, golden, gate run,
> simulation ou commit cité. Ce doc clôt la tâche #14.

## 1. Verdict global

**PRÊT côté logiciel.** Les blockers produit sont fermés, la suite est verte,
le système visuel signature est déployé, l'économie est simulée saine.
**Le GO launch dépend uniquement des actions founder** (§5) — provision prod,
décision cap émission, device-check, consoles stores.

## 2. Readiness par axe (avec preuve)

| Axe | État | Preuve |
|---|---|---|
| Économie serveur | ✅ | B1→B15 fermés (S94 board, migrations 0137→0152) ; revenue ads 6 slots ; anti-abus 0130-0132 |
| Tokenomics | ✅ (flag OFF) | chain v2 sérialisée + checkpoint (0151) ; ledger views 0143 ; doc trilingue TOKENOMICS_V1 |
| Qualité | ✅ | **314/314 tests** · analyze 0/0 · i18n 1099+×3 · copy LAW-13 clean · migrations NO ISSUES — gate_all.ps1 exit-2 à chaque tâche (testé en rouge ET en vert) |
| Design système | ✅ | 5 signatures shippées : Floodlight (45/52 écrans, 7 bespoke délibérés) · Numerals/Slant (33 usages) · Minted Stub (wallet+pick, hash réel) · Division Materials (7 matières) · LED matrix (golden vérifié). RivalaTokens ThemeExtension (#17) |
| Économie simulée | ✅ | Monte-Carlo 5000×90j (S102_ECON_SIM_MULTIPERSONA) : gradient monotone 176→1159/j, sinks 43%, rétention D30 53% — 1 outlier chiffré (ad-max) → décision founder |
| Nav / IA | ✅ | 5 onglets S97 cohérents ; ordre home vérifié ; bug labels EN nav corrigé (81bcbd6) |
| Web companion | ✅ | 17/17 routes build ; landing rebuilt (PhoneMockup produit-en-code, slogans canoniques, sticky CTA) ; FR pur ; OG cards données réelles |
| i18n | ✅ | Parité fr/en/ar stricte scriptée ; tutoiement ; AR = graisse jamais slant |
| Copy / légal | ✅ | LAW-13 audité par script ; template Pi (nier l'argent → effort → preuve) ; zéro promesse financière ; near-miss skill-only (haram-safe MENA) |
| Outillage équipe | ✅ | hooks exit-2 + 3 skills + permissions deny-first versionnés (.claude/), gates scriptés |

## 3. Dette assumée (non bloquante, trackée)

- Rollout progressif RivalaTokens sur les ms ad-hoc restants (adoption prouvée
  sur ArenaCard/63 sites ; le reste au fil de l'eau).
- copy_audit ne scanne pas les littéraux Dart de labels (le bug nav est passé
  sous le radar) → durcissement du script à faire.
- Cloth-warp FragmentShader (flagship P2) — non commencé, risqué plateforme,
  fallback prudent prévu.
- #18 backlog phase 2 : guest-play, quest engine v2, web win-cards, ligues
  privées. Post-launch.
- Maquettes dupliquées ×4 (stitch/claude_design_v11/v13/design) — à consolider.

## 4. Ce que dit la simulation (résumé décisionnel)

Le seul chiffre qui exige une décision : **l'ad-max farmer à ~1159 coins/j**
(8% des users) vs cible casual ~200. Piste sim-validée :
`ad_bonus_daily_coin_cap` ≈ 600 le ramène dans la fourchette skill-player
sans toucher les 5 autres profils. **À trancher AVANT d'activer
mining_chain_v2 en prod** (sinon le ledger inflaté part dans le snapshot
airdrop). Chip de décision posé (task_8583a359).

## 5. 👤 GO-LIST founder (le launch n'attend que ça)

1. Provisionner Supabase **prod** (aucun projet n'existe sur le compte).
2. Trancher le cap émission ad-max (§4) → migration.
3. Activer `mining_chain_v2` staging → drift=0 → prod (S98 §4).
4. Device-check du rendu S100-S102 (goldens fournis en attendant).
5. Consoles stores : SKUs IAP (remplacer wc2026), saison battle-pass réelle,
   `wc2026_mode` OFF.
6. Clé API-Football prod + quotas.

## 6. Index des audits sous-jacents

S94 board (12→15 blockers) · S96 stack map · S97 IA remap · S98 chain plan ·
S100 signature kit · S101 mise au point + copy lexicon · S102 econ resim +
sim multipersona · RIVALA_HUMAN_ACTIONS_REPORT · TOKENOMICS_V1.
