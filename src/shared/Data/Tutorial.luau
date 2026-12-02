--!strict
-- Tutoriel de début de partie : une suite d'étapes guidées par les PNJ (voir Npcs.luau).
--
-- complete : condition vérifiée par le serveur (TutorialService).
--   "talk"     parler au PNJ `npc` (les répliques `lines` s'affichent à ce moment-là)
--   "catch"    une prise de plus dans le sac
--   "sell"     des pièces en plus (vente au marchand)
--   "buyBait"  des appâts en plus (achat en boutique)
--   "ui"       ouvrir le menu `menu` (seule étape validée par le client : elle ne rapporte rien)
-- Pour les autres étapes, `lines` s'affichent quand l'étape commence.
-- target : ce que la flèche montre dans le monde ("npc:<id>" ou "tag:<tag>") ou dans l'interface ("menu:<nom>").

export type Step = {
	id: string,
	npc: string, -- qui parle
	objective: string, -- texte court du suivi d'objectif
	complete: "talk" | "catch" | "sell" | "buyBait" | "ui",
	menu: string?,
	target: string,
	lines: { string },
}

local Tutorial = {
	-- Valeur de PlayerData.tutorialStep une fois le tutoriel fini ou passé.
	doneId = "Done",
	-- Étapes retirées : le joueur qui y était reprend à l'étape indiquée (sinon retour au début).
	movedSteps = { Bag = "Sell", Codex = "Reward", Classes = "Reward" } :: { [string]: string },
	-- Récompense de fin (pas donnée si le joueur passe le tutoriel).
	reward = { coins = 150, baits = { Shrimp = 5 } :: { [string]: number } },

	steps = {
		{
			id = "Meet",
			npc = "Captain",
			objective = "Parle au Capitaine Mérou",
			complete = "talk",
			target = "npc:Captain",
			lines = {
				"Ahoy, matelot ! Ici, on pêche et on vend sa pêche pour s'équiper.",
				"Je te montre en 2 minutes. Tu peux passer le tutoriel quand tu veux.",
			},
		},
		{
			id = "Catch",
			npc = "Captain",
			objective = "Pêche ta première prise au bout du ponton",
			complete = "catch",
			target = "tag:FishingSpot",
			lines = {
				"Va au bout du ponton, près d'un cercle bleu.",
				"Maintiens le gros bouton LANCER et relâche quand la barre blanche est tout en haut. Pas de panique : tu ne peux pas rater !",
				"Quand le « ! » apparaît, appuie vite, puis maintiens ou relâche pour garder le curseur dans la zone verte.",
			},
		},
		{
			id = "Sell",
			npc = "Margot",
			objective = "Vends ta pêche au comptoir de Margot",
			complete = "sell",
			target = "tag:Merchant",
			lines = {
				"Le Capitaine m'envoie un client ? Viens à mon comptoir, sur la plage.",
				"Je t'achète tout ton poisson d'un coup. Les gros et les rares valent plus cher !",
			},
		},
		{
			id = "Shop",
			npc = "Hector",
			objective = "Achète des appâts dans la boutique",
			complete = "buyBait",
			target = "menu:Shop",
			lines = {
				"Des pièces en poche ? Les appâts font mordre plus vite et attirent les poissons rares.",
				"Ouvre la Boutique et prends quelques vers. Un appât est utilisé à chaque lancer.",
			},
		},
		{
			id = "Reward",
			npc = "Captain",
			objective = "Retourne voir le Capitaine Mérou",
			complete = "talk",
			target = "npc:Captain",
			lines = {
				"Tu as tout compris, matelot ! Voici de quoi bien démarrer.",
				"Cuisine tes prises en sushis au restaurant : ils valent bien plus cher. Bonne pêche !",
			},
		},
	} :: { Step },
}

return Tutorial
