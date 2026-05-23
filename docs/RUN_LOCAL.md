# Run Rivala Locally — Quick Reference

> Le bug Windows `<<` sur Flutter SDK + path-with-spaces fait que tout `flutter run` capturé par PowerShell/agent meurt silencieusement. La seule méthode fiable est de lancer **toi-même** via une vraie fenêtre cmd. Copy-paste ce qui suit.

## 1. Prérequis (déjà OK)

- Docker Desktop running
- Supabase 10 containers up (vérifié `docker ps`)
- Junction `C:\RivalaNoSpace` → `C:\Users\Anouar Ohsain\Rivala`
- Flutter SDK at `C:\RivalaNoSpace\flutter\bin\flutter.bat`

## 2. Lancer Flutter Web sur Chrome

Ouvrir une **nouvelle fenêtre cmd Windows** (Win+R → `cmd` → Enter), puis copy-paste:

```cmd
cd /d C:\RivalaNoSpace\app && C:\RivalaNoSpace\flutter\bin\flutter.bat run -d chrome --web-port 5173 --web-hostname 127.0.0.1 --dart-define=SUPABASE_URL=http://127.0.0.1:64321 --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0
```

→ ~2-3 min de compile, Chrome s'ouvre sur `http://127.0.0.1:5173/`

## 3. Hot reload pendant le dev

Dans la cmd Flutter:

- `r` = hot reload (changes UI sans full restart)
- `R` = hot restart (re-init providers)
- `q` = quit
- `h` = help (toutes les commandes)

## 4. Checklist du smoke test v18.0.2

- [ ] Login screen affiche Apple Sign In + email
- [ ] Home → Hero match card affiche les couleurs réelles (Maroc rouge/vert, Brésil jaune/vert)
- [ ] Profile → BadgeRail affiche les BadgeFrame hexagonaux (pas les emojis 🏅)
- [ ] Match list → couleurs des équipes consistent across cards
- [ ] Wheel spin → R-Coin animation
- [ ] Chat → envoyer un message, vérifier rate limit + tier (premium/free)

## 5. Si Chrome n'a pas de match en home

DB local n'a que 13 matches WC2026 seedés. Si home affiche "Aucun match" :

```sql
-- Run via Supabase Studio http://127.0.0.1:64323
INSERT INTO matches (api_football_id, league_id, season, home_team_id, away_team_id,
  home_team_name, away_team_name, kickoff_at, status)
VALUES (999999, 1, 2026, 1, 2, 'Real Madrid', 'Barcelona',
  NOW() + INTERVAL '2 hours', 'scheduled');
```

## 6. Build APK pour test device

Push to `origin/main` → GitHub Actions Ubuntu builds the APK → download from Actions tab.

```bash
# Localement (à exécuter manuellement)
cd /d C:\RivalaNoSpace\app
C:\RivalaNoSpace\flutter\bin\flutter.bat build apk --debug --target-platform=android-arm64 ^
  --dart-define=SUPABASE_URL=http://10.0.2.2:64321 ^
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

Sur device Android: `adb install build/app/outputs/flutter-apk/app-debug.apk`

## 7. Régénérer les crests / brand colors

Quand tu ajoutes un nouveau club dans `scripts/gen_club_crests.py`:

```bash
python scripts/gen_club_crests.py        # Régénère les SVGs
python scripts/gen_crest_dart_map.py     # Régénère club_crest_assets.dart
python scripts/gen_brand_colors_dart.py  # Régénère club_brand_colors.dart
```

Le 1er Python (`gen_club_crests.py`) est la **single source of truth**. Les 2 autres lisent directement ses listes Python — pas de drift possible.
