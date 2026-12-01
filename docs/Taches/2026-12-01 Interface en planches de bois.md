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
- `Icons` : `captain`, `hourglass`, ids d'images. `UiController` : icône et couleur de chaque bouton (Aquarium = poisson).

## Décisions prises

- Cadres et textes codés en Frames. Les 10 icônes de menu sont des PNG illustrés (`assets/ui-icons/avec-contour/`, contour blanc intégré), importés dans Roblox ; leurs ids (type Image, pas Decal) sont dans `IMAGE_IDS` de `Icons.luau`. Les icônes dessinées en code servent de secours si un id est vide.
- Boutons de menu : fond uni sans contour ni reflet ; le contour de clignotement du tutoriel reste mais invisible.
- Le dialogue passe sous les fenêtres (ZIndex 15).
- Aucune logique ni remote touchés. Les 8 menus existants restent tous accessibles (la maquette n'en montre que 6).
- La planche du haut affiche niveau et XP (pas de Pass du pêcheur dans le jeu).
- Récompenses et bouton « Récupérer » de la maquette : non faits, aucune logique serveur ne les porte.

## Reste à faire / pour la tâche suivante

- Playtests faits sur le PC d'Arthur (session Remote Control), sans erreur Luau ; à revérifier : chevauchement avec le chat Roblox en haut à gauche.
- Habiller les autres menus (boutique, crates, classes...) dans le même style ; ils gardent leurs cartes bleues.
- Si Arthur veut Pass du pêcheur, Missions, Récompenses d'index : tâche gameplay à part.
