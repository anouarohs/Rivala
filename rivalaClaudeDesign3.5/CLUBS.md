# CLUBS.md — vrais écussons via CDN

⚠️ Marques déposées : les vrais logos ne sont PAS livrés en fichiers. Le prototype les charge à l'exécution depuis le CDN API-Football avec **fallback automatique** vers `assets/clubs/<slug>.svg` (monogrammes proto-only — ils contiennent du `<text>`, ne JAMAIS les embarquer dans l'app).
URL : `https://media.api-sports.io/football/teams/<ID>.png`

| Club | slug | ID |
|---|---|---|
| PSG | psg | 85 |
| Marseille | marseille | 81 |
| Real Madrid | real_madrid | 541 |
| Barcelona | barcelona | 529 |
| Atlético | atletico_madrid | 530 |
| Man City | manchester_city | 50 |
| Liverpool | liverpool | 40 |
| Arsenal | arsenal | 42 |
| Chelsea | chelsea | 49 |
| Bayern | bayern_munich | 157 |
| Dortmund | borussia_dortmund | 165 |
| Juventus | juventus | 496 |
| AC Milan | ac_milan | 489 |
| Inter | inter_milan | 505 |
| Galatasaray | galatasaray | 645 |
| Raja CA | raja | 976* |
| Wydad AC | wydad | 968* |
| Al Ahly | al_ahly | 1029 |
| Zamalek | zamalek | 1040 |
| Espérance | esperance | 980* |
| Al Hilal | al_hilal | 2932 |
| Al Nassr | al_nassr | 2939 |

\* IDs CAF à re-vérifier via `GET /teams?search=`. Flutter : `CachedNetworkImage(errorWidget: SvgPicture.asset(fallback))`.
Drapeaux : 20 vrais drapeaux SVG dans `assets/flags/` (ma dz tn eg fr gb es it de pt br sa qa ae sn ci cm tr ng ar).
