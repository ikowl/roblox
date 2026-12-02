--!strict
-- Accès par id aux tables de données (les tables sont des listes pour garder l'ordre d'affichage).

local Data = script.Parent

local function byId<T>(list: { T }): { [string]: T }
	local map = {}
	for _, item in list do
		local id = (item :: any).id
		assert(map[id] == nil, `id en double : {id}`)
		map[id] = item
	end
	return map
end

local Lookup = {
	Catches = byId(require(Data.Catches)),
	Worlds = byId(require(Data.Worlds)),
	Bosses = byId(require(Data.Bosses)),
	Rods = byId(require(Data.Rods)),
	Baits = byId(require(Data.Baits)),
	Classes = byId(require(Data.Classes)),
	Crates = byId(require(Data.Crates)),
	Cosmetics = byId(require(Data.Cosmetics)),
	Companions = byId(require(Data.Companions)),
	Recipes = byId(require(Data.Recipes)),
	Ingredients = byId(require(Data.Ingredients)),
	Customers = byId(require(Data.Customers)),
	Blessings = byId(require(Data.Blessings)),
}

-- Vérifie au chargement que les tables se référencent correctement : une faute de frappe
-- dans un id fait planter le jeu dès le démarrage dans Studio, pas en pleine partie.
local Rarities = require(Data.Rarities)
for id, catch in Lookup.Catches do
	assert(Rarities[catch.rarity], `prise {id} : rareté inconnue {catch.rarity}`)
	assert(Lookup.Worlds[catch.world], `prise {id} : monde inconnu {catch.world}`)
	assert(catch.weightKg.min <= catch.weightKg.max, `prise {id} : poids min > max`)
end
for id, world in Lookup.Worlds do
	if world.bossId then
		assert(Lookup.Bosses[world.bossId], `palier {id} : boss inconnu {world.bossId}`)
	end
end
for id, boss in Lookup.Bosses do
	assert(Lookup.Worlds[boss.worldId], `boss {id} : palier inconnu {boss.worldId}`)
	assert(Lookup.Catches[boss.catchId], `boss {id} : prise inconnue {boss.catchId}`)
	local total = 0
	for _, phase in boss.phases do
		total += phase.hp
		assert(phase.specialHp <= phase.hp, `boss {id} : coup spécial plus gros que la phase`)
	end
	assert(total == 100, `boss {id} : les phases doivent faire 100 de vie (total {total})`)
end
for id, crate in Lookup.Crates do
	for _, reward in crate.rewards do
		if reward.itemType == "Bait" then
			assert(Lookup.Baits[reward.itemId], `crate {id} : appât inconnu {reward.itemId}`)
		elseif reward.itemType == "Rod" then
			assert(Lookup.Rods[reward.itemId], `crate {id} : canne inconnue {reward.itemId}`)
		elseif reward.itemType == "Cosmetic" then
			assert(Lookup.Cosmetics[reward.itemId], `crate {id} : cosmétique inconnu {reward.itemId}`)
		elseif reward.itemType == "Companion" then
			assert(Lookup.Companions[reward.itemId], `crate {id} : compagnon inconnu {reward.itemId}`)
			-- Règle Roblox / design : les crates en Robux ne contiennent que du cosmétique, pas de bonus de jeu.
			assert(crate.currency ~= "Robux", `crate {id} : un compagnon (avec bonus) ne peut pas être vendu en Robux`)
		end
	end
end

for id, recipe in Lookup.Recipes do
	assert(Lookup.Catches[recipe.fish], `recette {id} : poisson inconnu {recipe.fish}`)
	for ingredientId in recipe.ingredients do
		assert(Lookup.Ingredients[ingredientId], `recette {id} : ingrédient inconnu {ingredientId}`)
	end
end

return Lookup
