---
date: 2026-12-01
valide-par: à valider dans Studio (relu à la main, rien n'a pu être lancé)
fichiers: src/server/Worlds/Island.luau, src/server/Worlds/Plot.luau, src/shared/Art/IslandArt.luau, src/shared/Data/Plots.luau
---

# Lac creusé avec fond en gradins, sur une île ovale faite de disques

## Résultat attendu

Un grand lac rond dont on voit le fond à travers l'eau : plateaux de sable clair au bord, de pierre bleu nuit au centre, avec épaves, coffres et coraux. L'eau est turquoise au bord et bleu profond au centre. Île ovale d'environ 2000 pièces, 10 lumières, 2 émetteurs.

## Comment c'est fait

- Des disques (`LowPoly.disc`) ne peuvent pas être creux, donc le lac est un trou laissé entre des disques : un anneau de disques de sable (rayon 9) tangent au bord du lac, deux anneaux d'herbe (rayons 12 et 16), puis une grille de gros disques (rayon 38, pas 52) tant que leur centre est à plus de LAKE_R + 42 du centre. Hors du lac, la côte est un anneau de disques le long de l'ovale (`ellipsePoint(angle, k)`).
- Fond en gradins : un disque empilé cacherait les plateaux plus profonds. Chaque plateau est donc une COURONNE de 14 blocs alignés autour du centre (longueur de corde x 1,14 pour qu'ils se recouvrent, profondeur = largeur de la couronne + 1), et seul le plateau du centre est un disque. Les polygones de couronnes voisines sont alignés : la plus extérieure ne laisse jamais de trou.
- Eau : 4 disques transparents (0,68) empilés, de rayons égaux à ceux des plateaux, du turquoise (bord) au bleu nuit (centre). Plus on va vers le centre, plus il y a de couches par-dessus le fond, donc plus c'est sombre : la profondeur se lit sans lumière ni shader. Deux couches « respirent » par tween.
- Le Terrain est creusé (`FillCylinder` en `Air`) sous le lac, sinon la surface de la mer (y = -1) se voit à travers l'eau en parts.
- Sol invisible `LakeFloor` (Transparency 1, CanQuery false) à 1 stud : on patauge au lieu de tomber au fond.
- Les pilotis des pontons descendent exactement jusqu'au plateau sous eux : `Plots.lakeBedTop(distance au centre)`.
- Les positions (arbres, nénuphars, décor du fond) évitent les terrains avec `inPlots(x, z, marge)` : on convertit le point dans le repère local de chaque terrain (`CFrame:PointToObjectSpace`) et on teste des rectangles.
- Pièces gagnées : arbres « Lite » (tronc + 2 touffes = 3 pièces), buissons de 2 pièces, lanternes en néon SANS lumière, 1 seule vraie lumière par terrain. Le script affiche le total de pièces au démarrage.

## À ne pas faire

- Ne pas empiler des disques pour un fond en gradins : le plus haut cache tous les autres.
- Ne pas laisser le lac à y = -1 sous le sol : l'eau serait invisible, et le client (`EffectsController.WATER_Y = -1`) ne voit pas la surface à 1,8 (éclaboussures à régler côté client).
- Ne pas mettre de Terrain d'eau dans le lac : double surface d'eau, reflets qui se battent avec les disques.
