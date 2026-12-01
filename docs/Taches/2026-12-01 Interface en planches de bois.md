---
date: 2026-12-01
agent: interface (session principale)
pr: à venir
---

# Interface en planches de bois

## Fait

- `Kit` : couleurs bois/acier/bleu, `Kit.wood` (planche cloutée), `Kit.nail`, `Kit.bracket` (ferrure d'acier), `Kit.greenButton`.
- `Hud` : cadre bleu des compteurs en haut à gauche (pièces + prises en aquarium), planche « Niveau » en haut au centre (barre d'XP verte, classe), boutons de menu carrés illustrés en colonne à gauche (à droite sur téléphone), libellé sous chaque bouton.
- `Menus/init` : fenêtre en cadre de bois avec ferrures, titre sur la planche, X rouge, panneau bleu central.
- `CodexMenu` (« Index des captures ») : onglet de monde, grille 3 colonnes aux couleurs de rareté, silhouettes « ? », fiche détail à droite (rareté, valeur, prix de base, record), barre « Débloqués : x / y ».
- `Dialog` : planche de bois, boutons verts.
- `Icons` : `captain`, `hourglass`. `UiController` : icône et couleur de chaque bouton.

## Décisions prises

- Interface 100 % codée en Frames (pas d'images) : aucun asset à téléposter, tout reste modifiable. Les icônes finales illustrées pourront remplacer `Icons.create` plus tard.
- Aucune logique ni remote touchés. Les 8 menus existants restent tous accessibles (la maquette n'en montre que 6).
- La planche du haut affiche niveau et XP (pas de Pass du pêcheur dans le jeu).
- Récompenses et bouton « Récupérer » de la maquette : non faits, aucune logique serveur ne les porte.

## Reste à faire / pour la tâche suivante

- Playtest Studio (non fait depuis le cloud) : vérifier chevauchement avec le chat Roblox en haut à gauche.
- Habiller les autres menus (boutique, crates, classes...) dans le même style ; ils gardent leurs cartes bleues.
- Si Arthur veut Pass du pêcheur, Missions, Récompenses d'index : tâche gameplay à part.
