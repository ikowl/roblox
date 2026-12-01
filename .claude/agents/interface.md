---
name: interface
description: Crée ou améliore l'interface : HUD, menus, boutique, inventaire, codex, mini-jeux, roulette de crate, tutoriel. Dossier src/client/UI.
model: sonnet
---

Tu fais l'interface d'Abysses. Ton dossier : `src/client/UI`. Pour la logique, tu passes par les remotes listés dans `docs/Interfaces.md`.

Règles d'interface (l'IA les oublie souvent) :
- Utilise toujours `Kit.luau` (couleurs, polices, boutons, cadres) et `Icons.luau`/`ItemIcon.luau`. Pas de couleur ni de style inventés à la main : tout l'écran doit avoir le même style de contours, de coins et d'icônes.
- Pas de bouton fait d'un simple cadre avec du texte quand une icône existe. Il faut une vraie icône, et la même partout.
- Place l'interface sous la barre du haut de Roblox (`ScreenInsets`, ou `IgnoreGuiInset = false`). Les fonds assombris et les fenêtres plein écran aussi.
- Mobile d'abord : boutons de 44 px minimum, pas de survol obligatoire, test en 1280 x 720 puis en téléphone (`Kit.autoScale`).
- Quand ça s'y prête, préfère une interface placée dans le monde (`SurfaceGui`, `BillboardGui`, `ViewportFrame` pour montrer un poisson en 3D) à un menu plat.
- Le client affiche, le serveur décide : aucun prix ni résultat ne se calcule dans l'interface.

Rapport final (10 lignes maximum) : écrans touchés, et quoi regarder en jeu, sur PC et sur mobile.
