---
type: gdd
statut: v2, proposée le 02/12/2026, à valider par Arthur
---

# Abysses : document de conception (v2)

Cette note **remplace** la v1 (boucle pêche → sushis → restaurant). Elle garde seulement les décisions validées par Arthur ; les chiffres iront dans `src/shared/Data`.

## Vision

Un jeu de pêche **à grind intensif**, chaleureux et accessible à tous. Pêcher pour gagner de l'argent, acheter une meilleure canne, pêcher de meilleurs poissons, et descendre toujours plus profond dans le lac. Autour de cette boucle : des quêtes agréables, des cosmétiques, des boss à affronter **en pêchant** et des compétitions où tout le monde gagne quelque chose.

## Boucle principale

1. **Pêcher** au ponton ou à la plage du palier débloqué.
2. **Vendre** ses prises (prix selon espèce × rareté × mutation × poids).
3. **S'équiper** : canne (puissance, vitesse de remontée, marge de combat), appâts (orientent vers certaines raretés ou espèces), petites améliorations.
4. **Accéder** à des poissons plus rares, puis au palier suivant.
5. Recommencer, avec des objectifs parallèles à tout moment.

## Le lac en paliers de profondeur (10 au lancement, extensible)

Le lac central est la carte, du clair au foncé (cf. `DirectionArtistique.md`). **10 paliers au lancement**, puis de nouveaux paliers ajoutés par mises à jour. Les anciens noms de mondes sont abandonnés.

Noms **provisoires**, à valider par Arthur :

| Palier | Nom proposé | Ambiance |
| --- | --- | --- |
| 1 | Les Hauts-Fonds | eau claire, sable, nénuphars (île de départ) |
| 2 | L'Herbier | prairies d'algues, petits poissons |
| 3 | Le Récif | coraux colorés |
| 4 | La Forêt de varech | grandes algues, lumière filtrée |
| 5 | Les Grottes bleues | cavernes, reflets |
| 6 | Les Ruines englouties | épaves, coffres, statues |
| 7 | Le Jardin de cristal | cristaux lumineux |
| 8 | Les Cheminées de lave | roche volcanique, chaleur |
| 9 | La Zone de minuit | noir, créatures lumineuses |
| 10 | La Fosse | fond connu, gardien final (pour l'instant) |
| 11+ | mises à jour | plus profond encore |

Chaque palier a un boss gardien (le Vieux Brochet garde le palier 1), ses poissons, son ambiance et ses conditions spéciales (heure, météo, appât). Pour descendre : **canne au niveau requis + boss du palier battu**.

## Pêche simplifiée (accessible à tous)

Le combat garde un seul geste (maintenir = ramener), mais devient plus fluide et plus indulgent :

- **Signaux lisibles** : quand le poisson va tirer, alerte 0,5 s avant (ligne qui rougit, son, vibration mobile). On relâche, puis on reprend.
- **Pas de casse brutale** sur les poissons normaux : une erreur fait perdre de la distance, et seule une longue série d'erreurs fait fuir le poisson.
- **La canne aide** : une meilleure canne élargit les fenêtres et ralentit la montée de tension.
- **Aide optionnelle** (réglage) : remontée automatique plus lente, pour les plus jeunes ou sur mobile.
- **Lancer en jauge avec multiplicateur de chance** : maintenir fait osciller une jauge, relâcher lance. Une **zone parfaite** étroite donne le plus gros multiplicateur de chance (meilleures raretés) pour cette prise ; autour, des zones « bien » et « correct » donnent moins. Exemple de départ : Parfait ×1,5, Bien ×1,2, Correct ×1 (chiffres dans `Data`).
- **La canne règle le lancer** : largeur de la zone parfaite, vitesse de la jauge et multiplicateur maximal varient selon la canne. Une meilleure canne = timing plus facile et bonus plus fort.
- La force du lancer donne aussi la distance, qui compte pour le classement « plus long lancer ».

## Raretés (12) et intention des modèles 3D

### Échelle des raretés

Les 10 raretés du code (`Data/Rarities.luau`) sont gardées, avec les mêmes ids, et 2 raretés ultimes sont ajoutées au sommet. Les noms des 2 nouvelles sont provisoires.

| # | Rareté | Chance indicative |
| --- | --- | --- |
| 1 | Commun | très fréquent |
| 2 | Peu commun | fréquent |
| 3 | Rare | ~1/10 |
| 4 | Épique | ~1/25 |
| 5 | Légendaire | ~1/100 |
| 6 | Mythique | ~1/1 000 |
| 7 | Divin | ~1/1 M |
| 8 | Cosmique | ~1/10 M |
| 9 | Secrète | ~1/100 M |
| 10 | Abyssal | ~1/1 milliard |
| 11 | Primordial (nouveau) | encore plus rare |
| 12 | Originel (nouveau) | la prise ultime du jeu |

- Les catégories thématiques du FishDex (insolites, préhistoriques, humoristiques) deviennent des familles, réparties sur plusieurs raretés : ce ne sont pas des raretés.
- Plus on descend dans le lac, plus les hautes raretés sont accessibles.

### Intention des modèles 3D : la rareté se voit

Low-poly coloré, cohérent avec la DA. Un modèle réellement distinct par créature, jamais un modèle recoloré. La rareté se lit d'abord à la silhouette et à la taille, avant la couleur.

- Commun, Peu commun : vrais poissons simplifiés, petits, couleurs naturelles, nage simple. Ils doivent être reconnaissables du premier coup d'œil.
- Rare, Épique : formes plus marquées (longues nageoires, motifs, couleurs vives), légère lueur.
- Légendaire, Mythique : grande taille, silhouette iconique, lueur et particules, animation propre à chaque créature.
- Divin à Abyssal : créatures fantastiques (cristal, néon, étoiles, matières impossibles), aura et traînée lumineuse, annonce à tout le serveur.
- Primordial et Originel, réellement grandioses :
  - taille colossale, plus grands que le ponton ;
  - la prise déclenche une petite cinématique (la caméra recule, l'eau se soulève, le ciel change), avec une musique dédiée ;
  - tout le serveur voit la créature surgir ;
  - un trophée géant peut être exposé dans le restaurant ;
  - combat de pêche spécial, plus spectaculaire mais toujours accessible.

### Créatures géantes dans l'aquarium

On réduit le poisson, mais pas sa présence : les géants doivent donner envie aux nouveaux joueurs.

- Vitrine d'honneur : Divin à Originel vont dans un bassin spécial, plus grand et éclairé, au centre du restaurant ou du terrain (pas dans l'aquarium normal).
- Le modèle est miniaturisé, mais l'aura, les particules et la lumière gardent leur taille réelle et débordent du bassin.
- Réveil périodique : un saut ou un éclat, puis une silhouette fantôme grandeur nature apparaît quelques secondes au-dessus du bassin.
- Plaque : nom, taille et poids réels, date, nom du pêcheur.
- Mur des légendes sur l'île principale : les plus grosses prises du serveur et de la semaine, en statue grandeur nature avec le nom du joueur.
- Titre au-dessus de la tête du joueur (ex. « Pêcheur d'Originel »).

## Tutoriel léger sur l'île de départ

Il doit être ultra facile et intuitif pour tous les âges : on apprend en jouant, pas en lisant.

- **Une seule consigne à la fois**, en quelques mots, avec une flèche ou une surbrillance sur ce qu'il faut toucher.
- **Étapes** : aller au ponton → lancer (jauge, première fois sans échec possible) → touche « ! » → ramener → vendre au marchand → acheter sa première amélioration. Environ 2 minutes.
- **Première prise garantie** (aide déjà prévue dans `FishingConfig.assist`).
- Pas de mur de texte, pas de menu ouvert d'office. Il peut être passé, et il reprend où on en était si on quitte la partie.
- Le système existant (`TutorialService`, `UI/TutorialController`) est à adapter, avec ses 3 défauts connus à corriger.

## Boss : duel à phases (débloque le palier suivant)

- Le boss est ferré comme un poisson, mais il a une **barre de vie** et 2 ou 3 phases.
- Ses attaques sont **annoncées** (il plonge, il saute, il charge) avec les mêmes signaux que la pêche normale : relâcher ou tenir au bon moment.
- **Coup spécial** : quand le boss saute hors de l'eau, un appui au bon moment inflige de gros dégâts.
- Ici, la ligne peut casser : on peut réessayer tout de suite, sans rien perdre d'autre que le temps.
- **Pour que ça reste accessible** :
  - le niveau de canne conseillé est affiché avant le combat ;
  - chaque phase gagnée est acquise : après une casse, on reprend à la phase atteinte ;
  - après quelques échecs, le boss ralentit et ses signaux durent plus longtemps ;
  - des amis peuvent pêcher à côté et lui retirer un peu de vie.
- Réglage de difficulté à faire en test, sur des joueurs de tous âges.
- Récompense : accès au palier suivant, trophée pour l'aquarium/restaurant, cosmétique unique.

## Événements de serveur (boss communs)

- À intervalle régulier, un boss géant surgit au centre du lac. Annonce à tout le serveur.
- Chaque prise faite dans la zone lui retire de la vie ; plus on pêche, plus on contribue.
- Récompense pour **tous les participants** selon la contribution (pièces, appâts rares, cosmétiques d'événement).

## Activités parallèles

- **Quêtes secondaires** de PNJ : courtes et agréables (« ramène-moi 3 truites », « attrape un poisson sous la pluie »), récompenses en pièces, appâts, cosmétiques.
- **FishDex** : récompenses pour chaque palier de complétion ; les secrets ne s'affichent pas comme des prises ordinaires.
- **Restaurant et sushis** : deviennent un **lieu à personnaliser** (déco, mobilier) et une source de **bonus et de quêtes** (commandes de clients), sans être obligatoires.
- **Caisses, compagnons, cosmétiques** : conservés.
- Sirène et bénédictions, classes et talents : à reclasser plus tard (bonus de grind ou retrait), **rien n'est supprimé sans accord d'Arthur**.

## Compétitions (pas de PvP)

Classements **par semaine** et **au global**, par catégorie :

- temps de jeu ;
- plus gros poisson pêché ;
- plus long lancer ;
- nombre de prises ;
- complétion du FishDex.

Pour que **tout le monde soit récompensé** : des paliers de participation chaque semaine (récompense dès qu'un seuil est atteint), plus des récompenses cosmétiques pour le haut du classement (titres, badges, effets).

## Ce qui change dans le code (vue d'ensemble, à détailler tâche par tâche)

- Pêche : refonte du combat (`FishingService`, `FishingController`, `FishingConfig.fight`) et ajout du lancer en jauge.
- Nouveau système de boss (duel à phases) et d'événement de serveur.
- Progression par paliers (`Data/Worlds` devient la liste des profondeurs).
- Quêtes, classements hebdomadaires et globaux.
- Restaurant : passage de l'activité obligatoire au lieu personnalisable.

## Feuille de route (une tâche = une branche = une PR)

1. GDD v2 (cette note).
2. Design des poissons (à discuter), puis premier lot de 10 communs en low-poly 3D.
3. Pêche simplifiée et lancer en jauge (multiplicateur de chance), puis tutoriel léger de l'île de départ.
4. Paliers de profondeur (10) et premier boss (Vieux Brochet).
5. Quêtes secondaires et classements.
6. Événement de boss de serveur.
7. Restaurant personnalisable.
8. Décors 3D des paliers (après fusion de la PR des îles).

## Historique

- 2026-11-29 : dépôt `ikowl/roblox`, chaîne Rojo + Git + Studio MCP + ProfileStore.
- 2026-11-29 (v1) : boucle pêche → aquarium → sushis → vente ; remplacée par la v2.
- 2026-12-02 (v2) : grind de pêche par paliers, boss en pêchant, événements communs, compétitions sans PvP, restaurant en bonus personnalisable.
- 2026-12-02 : 10 paliers au lancement (extensible), anciens noms de mondes abandonnés, multiplicateur de chance au lancer selon le timing et la canne, boss rendu plus accessible, tutoriel léger et intuitif sur l'île de départ. Design des poissons : à discuter plus tard.
- 2026-12-02 : 12 raretés (2 ultimes ajoutées) et intention des modèles 3D.
