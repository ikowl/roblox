---
date: 2026-11-29
agent: coordinateur
pr: restaurant-service
---

# Restaurant : clients et service du soir

## Fait

- Service de 2 minutes par joueur, ouvert par l'enseigne de la terrasse (il faut au moins un plat prêt).
- Clients (4 types) qui arrivent par le ponton, marchent jusqu'à leur chaise, commandent une recette et s'impatientent.
- Servir = prix du plat x 1,4 + pourboire selon la rapidité ; le serveur choisit le meilleur plat de la recette.
- Réputation persistante (`reputation`) : 5 niveaux, plus de clients et de nouveaux types à chaque niveau.
- Interface : barre du service, bulles de commande avec patience, bilan de fin de service.
- Terrasse du décor : 3 tables, 6 chaises, entrée côté ponton.

## Décisions prises

- Chaque joueur a son propre service ; les clients sont dessinés côté client (pas de conflit entre joueurs).
- Un client n'est servable qu'une fois assis (3 s de marche), pour éviter les clics au vol.
- L'interface du service est séparée du Hud principal (ServiceHud) : elle n'entre pas en conflit avec le travail du fil interface.

## Reste à faire

- Tester dans Studio ; régler patience, délais et paiements.
- Sirène (étape suivante, autre PR) : un plat offert contre une bénédiction.
- Employé qui sert, améliorations du restaurant, vrais personnages, sons.
