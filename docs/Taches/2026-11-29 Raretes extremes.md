---
date: 2026-11-29
agent: Game design et gameplay pêche
pr: Raretés extrêmes (base : PR 11 de l'interface)
---

# Raretés extrêmes 1/N

## Fait

- Quatre paliers au-dessus de Mythique : Divin, Cosmique, Secret, Abyssal (poids 1e-4 à 1e-7, soit environ 1/1 M à 1/1 milliard par lancer sans bonus).
- Une prise par palier dans la Baie des débuts, avec les effets visuels de RarityFx.
- La chance (cannes, appâts, potions, bénédictions) est plafonnée : `Odds.boost`, x25 maximum sur un palier, partagé par le tirage et l'affichage.
- Annonce dans tous les serveurs pour les prises à 1/10 M et plus (MessagingService).
- Nombres affichés avec espaces dans les annonces (1 000 000).

## Décisions prises

- On part du travail de l'interface (PR 11 : `Odds.oneIn`, révélation, annonces) sans le refaire.
- Les six premiers paliers gardent leurs poids : la chance de chaque prise est calculée, pas écrite à la main.
- Prix très élevés pour ces prises (jackpots) ; à rééquilibrer si l'économie dérape.

## Reste à faire / pour la tâche suivante

- Test Studio : forcer un tirage (poids temporaire) pour voir la révélation et l'annonce ; MessagingService ne marche qu'en jeu publié.
- Modèles 3D uniques de ces 4 prises (fil art).
- Conflit probable avec la PR 10 (Sirène) sur FishingService : fusionner `main` dans la branche.
