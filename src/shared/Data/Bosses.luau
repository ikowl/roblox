--!strict
-- Boss de palier : duel à phases en pêchant (GDD « Boss : duel à phases »).
-- Chaque phase = une annonce d'attaque, puis le combat « zone verte » (même geste que la pêche) avec
-- ses réglages ; la barre de vie du boss baisse avec la prise. Une phase `special` finit par un coup
-- spécial : un appui au bon moment pendant que le boss saute.
-- Les facteurs multiplient FishingConfig.fight ; les chiffres communs sont dans BossConfig.luau.

export type Phase = {
	attack: string, -- annonce affichée avant la phase
	hp: number, -- part de la barre de vie (les phases font 100 au total)
	specialHp: number, -- part de `hp` retirée par le coup spécial (0 = pas de coup spécial)
	zoneFactor: number, -- taille de la zone verte
	speedFactor: number, -- vitesse de la zone
	drainFactor: number, -- perte de prise hors zone
}

export type Boss = {
	id: string,
	name: string,
	worldId: string, -- palier qu'il garde ; le vaincre débloque le palier suivant
	catchId: string, -- prise dont le modèle sert d'ombre au boss (Catches.luau)
	recommendedRodTier: number, -- affiché avant le combat, jamais obligatoire
	phases: { Phase },
	rewardCoins: number,
	rewardXp: number,
}

local Bosses: { Boss } = {
	{
		id = "OldPike",
		name = "Le Vieux Brochet",
		worldId = "StarterBay",
		catchId = "OldPike",
		recommendedRodTier = 1,
		phases = {
			{ attack = "Il tourne autour de ta ligne...", hp = 30, specialHp = 0, zoneFactor = 1, speedFactor = 1, drainFactor = 1 },
			{ attack = "Il plonge dans les profondeurs !", hp = 30, specialHp = 0, zoneFactor = 0.9, speedFactor = 1.2, drainFactor = 1 },
			{ attack = "Il prend son élan : il va sauter !", hp = 40, specialHp = 15, zoneFactor = 0.85, speedFactor = 1.3, drainFactor = 1.1 },
		},
		rewardCoins = 500,
		rewardXp = 400,
	},
}

return Bosses
