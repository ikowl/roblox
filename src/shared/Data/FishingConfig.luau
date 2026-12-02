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

	-- Combat « maintenir pour ramener, relâcher quand le poisson tire ».
	-- Ramener : la distance monte (0 = loin, 1 = au bord). Maintenir fait monter la tension ;
	-- elle redescend quand on relâche. Tension pleine = la ligne casse.
	fight = {
		reelPerSecond = 0.2, -- distance gagnée par seconde en maintenant (5 s sans tirs)
		tensionRise = 0.22, -- tension gagnée par seconde en maintenant, hors tir (divisée par control)
		tensionFall = 0.7, -- tension perdue par seconde en relâchant
		pullRise = 1.2, -- tension gagnée par seconde en maintenant pendant un tir
		pullSlip = 0.06, -- distance perdue par seconde pendant un tir (même en relâchant)
		warnTime = 0.5, -- avertissement avant un tir (la ligne rougit)
		pullDuration = { min = 0.8, max = 1.3 },
		calmDuration = { min = 1.3, max = 2.4 }, -- divisée par la difficulté
		startDistance = 0.1,
		-- Grâce après le début d'un tir : relâcher dans ce délai ne coûte rien.
		reactionGrace = 0.25,
		-- Pas de casse brutale : tension pleine = « glissade » (distance perdue, tension ramenée),
		-- la ligne ne casse qu'après `maxSlips` glissades.
		maxSlips = 4,
		slipDistance = 0.12,
		slipTension = 0.5,
		-- Aide optionnelle (réglage « Aide » du joueur) : remontée automatique lente, tension plus douce.
		assistAutoReel = 0.06, -- distance gagnée par seconde sans rien faire (hors tir)
		assistTensionFactor = 0.6,
	},

	-- Lancer en jauge : maintenir fait osciller la jauge (0..1), relâcher lance.
	-- Zone parfaite centrée sur `center` ; sa largeur, la vitesse et le bonus viennent de la canne (Rods.luau).
	-- Le multiplicateur de chance s'applique à la prise (jamais en dessous de `correct` : aucun échec possible).
	cast = {
		center = 0.8,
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
