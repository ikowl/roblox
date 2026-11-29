---
date: 2026-11-29
agent: coordinateur
pr: aquarium-cuisine
---

# Aquarium et cuisine de sushis

## Fait

- Le sac devient l'aquarium : capacité 20 places au départ, 5 niveaux (prompt « Agrandir » sur la cuve).
- Les poissons de l'aquarium nagent dans la cuve du restaurant (affichage local, cubes voxel provisoires).
- 4 recettes, ingrédients achetables (riz, algue), mini-jeu de cuisine par gestes, qualité 0,5 à 1,5.
- Comptoir « Vendre les sushis ». Le marchand du port vend toujours le poisson cru.
- Classe Alchimiste remplacée par Chef (qualité x1,15).
- Nouvelles clés de données : `aquariumLevel`, `ingredients`, `dishes` (remplies automatiquement pour les anciens joueurs).

## Décisions prises

- Le serveur choisit le meilleur poisson de l'espèce pour la recette et le réserve pendant la préparation.
- Le panneau de cuisine ne se rouvre pas tout seul après le mini-jeu (un clic tardif relançait une recette) : on le rouvre avec le plan de travail.
- Les notes de gestes viennent du client ; le serveur vérifie le nombre, les bornes et une durée minimale.

## Reste à faire

- Tester dans Studio.
- Service du soir avec clients PNJ (étape Restaurant).
- Plus de recettes et de poissons.
