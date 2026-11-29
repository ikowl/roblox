---
id: StarterBay
niveau: 1
---

# Baie des débuts

- **Ambiance** : Village de pêcheurs, eau claire
- **Prises signature** : Sardine, perche, crabe
- **Boss** : Le Vieux Brochet

Prises et prix : `src/shared/Data/Catches.luau` (filtre `world = "StarterBay"`).

## Décor (généré dans `src/server/Worlds/StarterBay.luau`)

- Île ronde avec plage en pente, haut-fond turquoise, colline, rochers sur le rivage.
- Phare rayé rouge et blanc **éteint** sur la pointe rocheuse (attribut `Lit = false` sur la lampe : future quête).
- Village : deux cabanes, feu de camp, séchoir à poissons, tonneaux, caisses, lanternes, barque amarrée.
- Statue du Vieux Brochet ; son ombre rôde sous l'eau.
- Lumière de fin d'après-midi dorée (`Worlds/Ambience.luau`). Dans Studio : Lighting > Technology = Future.

## Direction artistique (lot 3)

- Palette : turquoise, blanc, bois clair, accents dorés ; liserés néon cyan sur le ponton.
- Repère central : le grand arbre aux lanternes dorées sur une place de pavés ; le phare éteint reste le repère de loin.
- Pavés clairs : apparition -> place -> ponton (contourne le restaurant), place -> marchand, apparition -> statue.
- Cabanes blanches à toit bleu et dôme doré, auvent rayé blanc et turquoise au comptoir du marchand.
- Un panneau « Quai 1, 2, 3 » flotte au-dessus de chaque point de pêche.

## Grande île pour 10 joueurs (lot 4)

- Île de rayon 46 (au lieu de 34), avec haut-fond jusqu'à 64 et trois pelouses éloignées du village.
- 14 points de pêche (tag `FishingSpot`) : 3 au ponton est (existant), 3 au bout de chacun des pontons ouest, nord et sud (longueur 34, liserés néon), et 2 spots de plage au sud-ouest et au sud-est. Panneaux « Quai N » ou « Plage N ».
- Palmiers sur le pourtour, rochers plus loin, sentiers de pavés vers les pontons ouest et nord.
- Le village (place, arbre, restaurant, marchand, statue, spawn) ne bouge pas : contrats avec les autres systèmes.
