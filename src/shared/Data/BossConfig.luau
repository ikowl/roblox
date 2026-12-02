--!strict
-- Réglages communs des duels de boss (voir Bosses.luau pour chaque boss).

local BossConfig = {
	announceSeconds = 2, -- annonce de l'attaque avant le combat de la phase
	biteWindow = 4, -- temps pour ferrer (appui) au début d'une phase
	reelTimeout = 30, -- durée maximale du combat d'une phase
	minReelSeconds = 2.5, -- une phase gagnée plus vite est refusée (anti-triche)
	specialWindow = 2.2, -- temps pour le coup spécial (appui quand le boss saute)
	specialGrace = 0.6, -- tolérance réseau côté serveur
	retryDelay = 2.5, -- pause avant de réessayer après un échec
	-- Accessibilité : après `easeAfterFails` échecs, chaque échec de plus aide (jusqu'à `maxEase` fois).
	easeAfterFails = 2,
	maxEase = 4,
	easeZone = 0.12, -- zone verte plus grande par cran
	easeSpeed = 0.08, -- zone plus lente par cran
	easeDrain = 0.2, -- prise qui se vide moins par cran
	easeTime = 0.2, -- annonce et coup spécial plus longs par cran
	maxDistanceFromSpot = 25, -- au-delà, le duel est abandonné (la progression des phases est gardée)
	startDistance = 8, -- distance max pour défier le boss (bouton « Défier » affiché seulement tout près du point de pêche)
}

return BossConfig
