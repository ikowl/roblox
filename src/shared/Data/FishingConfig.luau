--!strict
-- Réglages de la pêche. Tous les chiffres du mini-jeu, des délais et de l'XP sont ici.

local FishingConfig = {
	-- Attente avant la touche, en secondes (divisée par lureSpeed de la canne et de l'appât).
	biteDelay = { min = 2, max = 6 },
	-- Temps laissé pour appuyer quand ça mord ; passé ce délai, le poisson repart.
	biteWindow = 3,
	-- Durée maximale du combat (après la touche) ; au-delà, le poisson s'échappe.
	reelTimeout = 25,
	-- En dessous de ce temps depuis la touche, une victoire est refusée (anti-triche).
	minReelSeconds = 2,
	-- Délai entre deux lancers.
	castCooldown = 1,
	-- Distance max entre le joueur et son point de pêche pendant la pêche.
	maxDistanceFromSpot = 25,
	-- Distance max pour lancer depuis le bouton « Lancer » (le prompt a la sienne).
	castButtonDistance = 14,

	-- Première prise du joueur (codex vide) : touche rapide, le poisson ne tire pas.
	-- Objectif : premier poisson en moins de 20 s.
	assist = { biteDelay = 2 },

	-- Le marchand du port rachète le poisson cru à une fraction de sa valeur :
	-- cuisiner doit rapporter nettement plus (voir Recipes.luau).
	rawSellMultiplier = 0.6,

	-- Série de prises réussies : chaque prise ajoute `perCatch` au multiplicateur de vente, plafonné à `cap`.
	-- Une ligne cassée ou un poisson perdu remet la série à zéro (la série n'est pas sauvegardée).
	streak = { perCatch = 0.02, cap = 1.5 },

	-- Combat « garde le curseur dans la zone verte » (voir UI/ReelMinigame.luau).
	-- Une barre verticale : maintenir fait monter le curseur, relâcher le fait descendre.
	-- Dans la zone verte, la prise se remplit ; en dehors, elle se vide lentement. Prise pleine = gagné.
	-- Positions de 0 (bas) à 1 (haut). Pas de casse, pas de tir à éviter.
	fight = {
		zoneSize = 0.3, -- taille de la zone verte (multipliée par le contrôle de la canne)
		zoneSpeed = 0.2, -- déplacement du poisson par seconde (multiplié par la difficulté)
		pauseMin = 0.3, -- pause de la zone entre deux déplacements
		pauseMax = 0.9,
		cursorRise = 0.9, -- montée du curseur par seconde en maintenant
		cursorFall = 0.8, -- descente du curseur par seconde en relâchant
		fillRate = 0.22, -- prise gagnée par seconde dans la zone (4 à 5 s pour un combat parfait)
		drainRate = 0.12, -- prise perdue par seconde hors zone
		startProgress = 0.3,
		-- Aide optionnelle (réglage « Aide » du joueur) : zone plus large, la prise se vide moins.
		assistZoneFactor = 1.35,
		assistDrainFactor = 0.4,
		-- Première prise : zone très large et rien ne se vide.
		assistedZoneFactor = 1.6,
	},

	-- Lancer en jauge : maintenir fait osciller la jauge (0..1), relâcher lance.
	-- Zone parfaite centrée sur `center` ; sa largeur, la vitesse et le bonus viennent de la canne (Rods.luau).
	-- Le multiplicateur de chance s'applique à la prise (jamais en dessous de `correct` : aucun échec possible).
	cast = {
		center = 0.92, -- zone parfaite tout en haut de la barre (jauge verticale)
		goodExtra = 0.12, -- largeur ajoutée de chaque côté de la zone parfaite pour la zone « bien »
		maxHold = 6, -- au-delà, le lancer part tout seul
		multipliers = { perfect = 1.5, good = 1.2, correct = 1 },
	},

	-- Révélation d'une prise rare : à partir de « 1 chance sur N ».
	reveal = {
		badge = 100, -- la fenêtre de prise affiche « 1/N »
		big = 2000, -- révélation plein écran
		huge = 100000, -- révélation plein écran en grand, avec annonce
		global = 10000000, -- annonce à tous les serveurs (MessagingService)
	},

	-- XP gagnée par rareté.
	-- La chance (cannes, appâts, potions, bénédictions) multiplie le poids d'une rareté par luck^(ordre-1),
	-- sans dépasser ce plafond : les paliers extrêmes ne deviennent jamais « faciles ».
	maxLuckBoost = 25,

	xpByRarity = { Common = 5, Uncommon = 10, Rare = 25, Epic = 60, Legendary = 200, Mythic = 1000, Divine = 5000, Cosmic = 20000, Secret = 60000, Abyssal = 250000 },
}

-- XP nécessaire pour passer du niveau `level` au suivant.
function FishingConfig.xpToNextLevel(level: number): number
	return math.floor(100 * level ^ 1.5)
end

return FishingConfig
