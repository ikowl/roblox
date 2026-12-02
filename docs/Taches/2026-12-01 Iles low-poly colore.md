---
date: 2026-12-01
agent: session principale (mondes, gameplay)
pr: claude/project-thread-p2vcvl
---

# Îles en low-poly coloré

## Fait

- Île du tutoriel (StarterBay) refaite de zéro en low-poly coloré : lac central, falaises, cascade en trois chutes, embarcadère, ponton et barque (`b196779`, `f427aa0`, `f3f6a66`, `30e2bb2`).
- Grande île refaite en low-poly coloré : île ovale, lac creusé à fond en gradins, 8 pontons et 8 terrains au lieu de 14 (`7770c5f`).
- Effets de pêche qui suivent la hauteur du bouchon, sur les lacs des deux îles (`76a1a9b`).
- Hall décalé en x = 36 ; arrivée caméra et PNJ sans collision ; couleurs du fond du lac saturées (`e997ea6`, `30e2bb2`).
- Budgets de pièces : tuto ~1073/1300, grande île ~2517/2600.
- Testé dans Studio sur `e997ea6` : tuto 8/8, Embarquer OK, pêche OK, aucune erreur de script. `30e2bb2` non testé en jeu.

## Décisions prises

- Direction artistique : `docs/DirectionArtistique.md` est la référence officielle des deux îles.
- Plan de l'île de la grande île porté par `Plots.luau` ; rendu par `LowPoly.luau` et `IslandArt.luau`.
- Grande île à 8 terrains : 8 joueurs max par serveur, à régler dans les réglages du place.

## Reste à faire / défauts connus

- Tutoriel : parle d'un « cercle bleu » alors que les points de pêche sont des rectangles.
- Valeur aquarium 9 contre vente 5 : risque de blocage à l'étape 5 avec un petit poisson.
- Jauge « Poisson mystère » reste affichée sous la fenêtre Aquarium ; le dialogue de Margot la recouvre.
- Bouton LANCER visible en même temps que le prompt Embarquer.
- Message « Une sirène est apparue près du ponton » affiché sur la grande île.
- Message d'asset `rbxassetid://203785492` (3 occurrences, absent de `src`) à retirer ou corriger.
- UI (références HUD et Index) à traiter plus tard.
- Restaurants de terrain sans tags `RestaurantSeat` : le service du soir n'est pas rattaché aux terrains.
- Valider `30e2bb2` en jeu (arrivée caméra, PNJ, couleurs du lac, embarcadère).
