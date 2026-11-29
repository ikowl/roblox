--!strict
-- Réglages de la pêche. Tous les chiffres du mini-jeu, des délais et de l'XP sont ici.

local FishingConfig = {
	-- Attente avant la touche, en secondes (divisée par lureSpeed de la canne et de l'appât).
	biteDelay = { min = 3, max = 8 },
	-- Durée maximale du mini-jeu ; au-delà, le poisson s'échappe.
	reelTimeout = 15,
	-- En dessous de ce temps, une victoire est refusée (anti-triche).
	minReelSeconds = 1.5,
	-- Délai entre deux lancers.
	castCooldown = 1,
	-- Distance max entre le joueur et son point de pêche pendant la pêche.
	maxDistanceFromSpot = 25,

	-- Le marchand du port rachète le poisson cru à une fraction de sa valeur :
	-- cuisiner doit rapporter nettement plus (voir Recipes.luau).
	rawSellMultiplier = 0.6,

	-- Mini-jeu : la zone du joueur doit suivre le poisson.
	minigame = {
		zoneWidth = 0.28, -- fraction de la barre, multipliée par control et divisée par hookDifficulty
		fishSpeed = 0.6, -- vitesse de base du poisson, multipliée par rarity.order ^ 0.35
		startProgress = 0.3,
		gainPerSecond = 0.35,
		lossPerSecond = 0.25,
		acceleration = 3.2, -- accélération de la zone quand on maintient / relâche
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
