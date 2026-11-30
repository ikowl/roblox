---
date: 2026-11-30
agent: interface
pr: claude/project-thread-u6ck8c
---

# Habillage des interfaces Q, B, V, C

## Fait

- Menus : ouverture et fermeture animées (fond, montée avec rebond, icône qui pivote), en-tête teinté par la couleur du menu avec liseré doré et bulles.
- `ItemIcon.luau` : une illustration par canne (3 échelons), appât, crate (palette par crate), compagnon, bouchon ; pièces et prises via Icons et Thumb.
- Nouvelles icônes : niveau, avertissement, info, aquarium, sushi.
- Notifications : icône (pièces, niveau, succès, alerte, info), entrée et sortie animées. Bandeau de niveau avec médaillon.
- Aquarium (Q) : cartes avec bandeau de rareté, prise qui tourne au survol, valeur avec pièce.
- Boutique (B) : plaques d'objets illustrées, échelons en étoiles, prix avec pièce, « il te manque N », stock d'appâts en pastille.
- Crates (V) : crate propre à chaque entrée, grande crate qui se balance, lots illustrés.
- Codex (C) : prise qui tourne au survol, médaille de découverte.
- Boutons : onde au clic, reflet au survol.

## Décisions

- Structure et fonctionnement des menus inchangés (demande d'Arthur).
- Les prises gardent leur modèle 3D (une image par espèce) ; les objets sont dessinés en code en attendant de vraies images.

## Reste à faire

- **Rien n'a été testé dans Studio** : test à grouper avec les autres.
- Autres menus (Classes, Quotidien, Compagnons, Premium) à aligner sur le même style.
- Vraies illustrations pour les objets, sons d'interface.
