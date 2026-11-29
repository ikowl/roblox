--!strict
-- Talents actifs des classes, côté serveur, et revenu de l'aquarium du Dompteur.
--
-- Le client demande UseAbility (touche R) ; le serveur vérifie la recharge, puis pose un effet
-- temporaire dans data.abilities. Les autres services lisent l'effet avec
-- AbilityService.multiplier(joueur, champ) et le consomment avec consumeUnit(joueur, unité).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lookup = require(Shared.Data.Lookup)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)

local AbilityService = {}

local INCOME_INTERVAL = 60

local function classOf(data: any): any
	return Lookup.Classes[data.classId] or Lookup.Classes.Angler
end

local function isActive(entry: any, ability: any): boolean
	if ability.unit == "Time" then
		return entry.expiresAt > os.time()
	end
	return entry.charges > 0
end

-- Produit des effets de talent actifs pour un champ (1 si aucun ne le touche).
-- Un talent reste actif même si le joueur change de classe ensuite : il vient de finir son effet.
function AbilityService.multiplier(player: Player, field: string): number
	local data = DataService.get(player)
	local result = 1
	if data then
		for _, class in Lookup.Classes do
			local entry = data.abilities[class.activeAbility.id]
			if entry and isActive(entry, class.activeAbility) then
				result *= (class.activeAbility.effect :: any)[field] or 1
			end
		end
	end
	return result
end

-- Retire un usage des talents actifs de cette unité ("Catches", "Sale" ou "Cook").
function AbilityService.consumeUnit(player: Player, unit: string)
	local data = DataService.get(player)
	if not data then
		return
	end
	local found = false
	for _, class in Lookup.Classes do
		local entry = data.abilities[class.activeAbility.id]
		if entry and class.activeAbility.unit == unit and entry.charges > 0 then
			found = true
		end
	end
	if not found then
		return
	end
	DataService.update(player, "abilities", function(abilities)
		for _, class in Lookup.Classes do
			local entry = abilities[class.activeAbility.id]
			if entry and class.activeAbility.unit == unit and entry.charges > 0 then
				entry.charges -= 1
			end
		end
		return abilities
	end)
end

local function useAbility(player: Player): (boolean, string)
	local data = DataService.get(player)
	if not data then
		return false, ""
	end
	local ability = classOf(data).activeAbility
	local entry = data.abilities[ability.id]
	local now = os.time()
	if entry and entry.readyAt > now then
		return false, `{ability.name} : encore {entry.readyAt - now} s.`
	end
	DataService.update(player, "abilities", function(abilities)
		abilities[ability.id] = {
			readyAt = now + ability.cooldownSeconds,
			expiresAt = if ability.unit == "Time" then now + ability.amount else 0,
			charges = if ability.unit == "Time" then 0 else ability.amount,
		}
		return abilities
	end)
	return true, `{ability.name} ! {ability.description}`
end

-- Dompteur : l'aquarium rapporte des pièces à intervalle fixe, tant que le joueur est connecté.
local function payAquariumIncome()
	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		if data then
			local perFish = classOf(data).passive.aquariumIncome
			local fish = #data.inventory
			if perFish and fish > 0 then
				local gain = math.floor(perFish * fish * (INCOME_INTERVAL / 60))
				if gain > 0 then
					DataService.update(player, "coins", function(coins)
						return coins + gain
					end)
				end
			end
		end
	end
end

function AbilityService.start()
	Remotes.func("UseAbility").OnServerInvoke = useAbility
	task.spawn(function()
		while true do
			task.wait(INCOME_INTERVAL)
			payAquariumIncome()
		end
	end)
end

return AbilityService
