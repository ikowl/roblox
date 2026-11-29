---
date: 2026-11-29
agent: coordinateur
pr: peche-prototype
---

# Prototype de pêche jouable (Baie des débuts)

## Fait

- Décor provisoire construit au lancement : île de sable, mer en Terrain, ponton, 3 points de pêche, stand du marchand.
- Pêche côté serveur : prompt « Pêcher », attente, touche, mini-jeu, tirage de la prise (rareté, poids, mutation), sac, codex, records, XP et niveaux, vente au marchand.
- Mini-jeu côté client : maintenir pour garder le poisson dans la zone ; marche à la souris, au tactile, à l'espace et à la manette.
- HUD provisoire : pièces, niveau, sac, fenêtre de prise, annonces serveur pour les légendaires.

## Décisions prises

- Le décor est généré en code tant qu'il n'y a pas de décor fait main ; un modèle `StarterBay` placé dans Workspace remplace la génération.
- La plaque `Baseplate` du modèle de Studio est retirée en jeu (elle cachait l'eau).
- Un appât est consommé par lancer s'il en reste ; sans appât on pêche quand même.
- Anti-triche minimal : le serveur refuse une réussite en moins de 1,5 s ou après le délai.

## Reste à faire

- Tester dans Studio (pas d'outil Luau dans le cloud) et régler le mini-jeu.
- Canne visible en main, animations de lancer, sons SFXMint, modèles voxel.
- Boutique (cannes, appâts) et codex consultable.
