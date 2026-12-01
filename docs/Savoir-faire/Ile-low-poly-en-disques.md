---
date: 2026-12-01
valide-par: à valider dans Studio
fichiers: src/shared/Art/LowPoly.luau, src/server/Worlds/StarterBay.luau
---

# Île low-poly coloré faite de disques et de blocs

## Résultat attendu

Île ronde aux couleurs saturées : plage en gradins, falaises violet-gris, lac en anneaux de bleus, arbres variés. Lisible d'un coup d'œil, environ 800 pièces, 6 lumières, 2 émetteurs de particules.

## Comment c'est fait

- Le sol n'est PAS du Terrain (hauteur imprévisible) : des disques `LowPoly.disc` empilés, dessus à des hauteurs exactes (herbe 2,0 ; chemin 2,05 ; berge 2,07 ; lac 2,15 à 2,23). Deux dessus identiques qui se chevauchent scintillent (z-fighting) : décaler de 0,01 par disque (lobes de côte).
- Le Terrain ne sert que pour la mer et les hauts-fonds de sable (turquoise sous l'eau claire).
- Lac : 5 disques de bleus, du bord clair au centre foncé. Deux anneaux changent de Transparency en boucle (tween), des nénuphars montent et tournent un peu : 8 tweens, pas de script par image.
- Éléments (arbre, rocher, falaise, maison, stand) : cubes inclinés au hasard (graine fixe = même île à chaque lancement), cales (WedgePart) pour les toits, cylindres pour sapins et parasol. Pas de Ball.
- Arbres et buissons placés par tirage avec zones interdites (cercles et rectangles), distance minimale entre eux.

## À ne pas faire

- Pas de PointLight avec Shadows : on garde les lumières sans ombres.
- Le client suppose une mer à y = -1 (EffectsController.WATER_Y) : un lac plus haut cache les éclaboussures.
