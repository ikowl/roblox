---
date: 2026-11-29
agent: mondes, art et sons
pr: claude/project-thread-sach98 (lot 4)
---

# Lot 4 : grande île et 14 spots de pêche

## Fait

- Île de rayon 46, haut-fond élargi, pelouses, rochers plus loin, palmiers sur le pourtour.
- Fonction `buildPier` : trois nouveaux pontons (ouest, nord, sud) avec liserés néon, lanterne et 3 spots chacun ; 2 spots de plage. 14 spots au total.
- Sentiers de pavés vers les pontons ouest et nord.

## Décisions prises

- Le village et ses positions fixes ne bougent pas (restaurant, marchand, spawn, guides).
- Pas de chemin vers le ponton sud : l'espace entre le marchand et la cabane est trop étroit ; on y va sur le sable.
- Plusieurs joueurs peuvent pêcher au même spot : le service ne verrouille pas les spots (à décider avec le gameplay pêche si on veut une réservation).

## Reste à faire

- Tester dans Studio (pas d'outil Luau dans le cloud) : spots atteignables, bobbers dans l'eau, panneaux lisibles.
- Spots de nuit, zones supplémentaires (marché, plage de plongée).

## Correction après le test (spots du milieu)

- Bug : sur les spots du milieu, le lancer partait du mauvais spot (spots à ~3,5 studs, prompts de portée 10).
- Correctif : spots en quinconce à plus de 7 studs les uns des autres (pontons de 34), portée du prompt « Pêcher » réduite à 4,5 studs ; ponton est : spots en (47,-3), (52,5, 3), (57,5, -3).
