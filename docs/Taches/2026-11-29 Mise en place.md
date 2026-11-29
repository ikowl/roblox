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

- Installer sur le PC d'Arthur : Rokit, Rojo, Wally (`wally install`), Studio MCP.
- Vérifier la version exacte de ProfileStore sur wally.run.
- Étape suivante : prototype de pêche (lancer, mini-jeu, prise, vente).
