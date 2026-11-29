---
date: 2026-11-29
agent: coordinateur
pr: mise-en-place
---

# Mise en place du dépôt

## Fait

- Structure Rojo (`default.project.json`), outils (`rokit.toml`), dépendances (`wally.toml` : ProfileStore).
- Tables de données : raretés, mutations, prises (10 pour la Baie des débuts), mondes, cannes, appâts, classes, crates, modèle de données joueur.
- Base serveur : remotes, `DataService` (ProfileStore, ou mémoire si absent), validation des données au démarrage.
- Base client : `DataController`.
- Ce vault.

## Reste à faire

- Testé sur le PC d'Arthur le 2026-11-29 : `rojo build` passe, `rojo serve` tourne, Studio ouvert sur le projet.
- `wally.lock` à commiter depuis le PC d'Arthur (généré par `wally install`).
- Étape suivante : prototype de pêche (lancer, mini-jeu, prise, vente).
