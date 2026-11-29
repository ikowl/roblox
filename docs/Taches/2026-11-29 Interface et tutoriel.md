---
date: 2026-11-29
agent: interface
pr: claude/project-thread-v0rczj
---

# Interface complète et tutoriel de début de partie

## Fait

- **Kit d'interface** (`UI/Kit.luau`) : couleurs, polices, boutons avec survol et son, barres, adaptation à la taille d'écran (téléphone compris).
- **HUD refait** : pièces (qui défilent, « +N » flottant), niveau, barre d'XP et classe en haut au centre (le chat de Roblox reste libre en haut à gauche, ce qui règle le chevauchement signalé), boutons de menu à gauche avec raccourcis, notifications, fenêtre de prise avec modèle 3D et contour qui pulse pour les raretés hautes.
- **5 fenêtres** (`UI/Menus/`) : Sac (tri récent / valeur / rareté / poids), Boutique (cannes avec barres de stats, appâts par lots de 1 et 10), Classes (bonus, niveau requis, choix), Crates (taux affichés, ouverture animée, résultat serveur), Codex (silhouettes « ??? », record de poids, progression).
- **Serveur** : `ShopService` (achat, équipement, classe), `CrateService` (tirage serveur, paiement et récompense dans la même étape ; canne déjà possédée = remboursement partiel), `TutorialService`.
- **Tutoriel en 8 étapes** (`Data/Tutorial.luau`) guidé par 3 PNJ : parler au Capitaine, pêcher, ouvrir le sac, vendre chez Margot, acheter des appâts chez Hector, codex, classes, récompense (150 pièces, 5 crevettes). Flèche dorée dans le monde, bouton de menu qui clignote, suivi d'objectif à droite, dialogues avec texte qui s'écrit, « Passer le tutoriel » avec confirmation.
- **PNJ** (`Worlds/Guides.luau`, `Data/Npcs.luau`) : personnages R15 colorés, nom au-dessus de la tête, prompt « Parler » (F). Hors tutoriel, ils disent une réplique et proposent leur menu.
- Nouvelle clé joueur `tutorialStep` (les anciens profils démarrent le tutoriel). Nouvelle crate « Crate de capitaine ».

## Habillage « qui donne envie » (2e passe)

- Icônes dessinées en code (`Icons.luau`) à la place des emojis (carrés vides sur certains appareils).
- Boutons glossy (dégradé, reflet, contour sombre, rebond), panneaux dégradés, cartes qui grossissent au survol et apparaissent en cascade, flou de l'arrière-plan à l'ouverture d'une fenêtre.
- Prises : fenêtre agrandie avec disque lumineux, rayons qui tournent (rare et plus), ruban de rareté, tampon « NOUVEAU / RECORD », confettis (épique et plus), flash d'écran (légendaire et plus).
- Gains : pluie de pièces vers le compteur, « +N » flottant, bandeau « Niveau N » avec rayons. Crates : confettis à l'ouverture. Fin du tutoriel : rayons et confettis.
- Cartes rares : bande de lumière qui passe de temps en temps (sac et codex).

## Décisions prises

- Le serveur valide lui-même les étapes qui ont de la valeur (prise, vente, achat). Seules « parler » et « ouvrir un menu » sont déclarées par le client, et seulement pour l'étape en cours, après un vrai dialogue pour « parler ».
- Les raccourcis : Q aquarium, B boutique, V crates, C codex, K classes (F pour parler).
- Les PNJ peuvent être remplacés par des modèles faits main (`Npc_<id>` ou `ReplicatedStorage.Assets.Npcs.<id>`) sans toucher au code.
- Le sac est devenu le menu « Aquarium » (capacité `Aquarium.capacity`, sushis prêts affichés) après la fusion de la PR 3.

## Reste à faire / pour la tâche suivante

- Tester dans Studio (rien n'a pu être exécuté dans le cloud) : raccourcis, ouverture des fenêtres, flèche, achat, crate, tutoriel complet.
- Étape de tutoriel pour la cuisine (demande un poisson à garder après la vente), raccourci pour le plan de travail.
- Talents actifs des classes (affichés « bientôt »), crates payantes en Robux (seulement cosmétiques, décision en attente).
- Vrais sons d'interface et musique ; icônes dessinées à la place des pictogrammes.
