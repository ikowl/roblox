--!strict
-- La sirène et ses bénédictions, côté serveur.
--
-- Déroulé : la sirène apparaît à heure fixe du serveur (SirenConfig) -> le joueur utilise le prompt
-- « Offrir un plat » -> le serveur tire 3 bénédictions et envoie SirenEvent("Offer")
-- -> le client appelle ChooseBlessing(id) -> le serveur retire le plat et active la bénédiction.
-- Les autres services lisent les effets avec SirenService.multiplier(joueur, champ).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Blessings = require(Shared.Data.Blessings)
local SirenConfig = require(Shared.Data.SirenConfig)
local Lookup = require(Shared.Data.Lookup)
local WeightedRandom = require(Shared.Util.WeightedRandom)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)
local Siren = require(script.Parent.Parent.Worlds.Siren)

local SirenService = {}

type Offer = { ids: { string }, dishUid: string, cycle: number, expiresAt: number }

local offers: { [Player]: Offer } = {}
local blessedCycle: { [Player]: number } = {}
local rng = Random.new()
local model: Model
local present = false

local function say(player: Player, text: string)
	Remotes.event("FishingState"):FireClient(player, "Message", text)
end

local function cycleOf(): number
	return math.floor(Workspace:GetServerTimeNow() / SirenConfig.cycleSeconds)
end

local function isPresent(): boolean
	return Workspace:GetServerTimeNow() % SirenConfig.cycleSeconds < SirenConfig.presentSeconds
end

local function isActive(entry: any, blessing: Blessings.Blessing): boolean
	if blessing.unit == "Time" then
		return entry.expiresAt > os.time()
	end
	return entry.charges > 0
end

-- Produit des effets actifs pour un champ (1 si aucune bénédiction ne le touche).
function SirenService.multiplier(player: Player, field: string): number
	local data = DataService.get(player)
	local result = 1
	if data then
		for id, entry in data.blessings do
			local blessing = Lookup.Blessings[id]
			if blessing and isActive(entry, blessing) then
				result *= (blessing.effect :: any)[field] or 1
			end
		end
	end
	return result
end

-- Retire une charge de chaque bénédiction active de cette unité ("Catches" ou "Service").
function SirenService.consumeUnit(player: Player, unit: string)
	local data = DataService.get(player)
	if not data then
		return
	end
	local any = false
	for id, entry in data.blessings do
		local blessing = Lookup.Blessings[id]
		if blessing and blessing.unit == unit and entry.charges > 0 then
			any = true
		end
	end
	if not any then
		return
	end
	DataService.update(player, "blessings", function(blessings)
		for id, entry in blessings do
			local blessing = Lookup.Blessings[id]
			if blessing and blessing.unit == unit and entry.charges > 0 then
				entry.charges -= 1
			end
		end
		return blessings
	end)
end

local function bestDish(data: any): (number?, any)
	local bestIndex, best = nil, nil
	for i, dish in data.dishes do
		if dish.quality >= SirenConfig.minDishQuality and (not best or dish.quality > best.quality) then
			bestIndex, best = i, dish
		end
	end
	return bestIndex, best
end

local function drawChoices(): { string }
	local pool = {}
	for _, blessing in Blessings do
		if blessing.enabled then
			table.insert(pool, blessing)
		end
	end
	local ids = {}
	for _ = 1, math.min(SirenConfig.choices, #pool) do
		local pick = WeightedRandom.pick(pool, function(b)
			return b.weight
		end, rng)
		if not pick then
			break
		end
		table.insert(ids, pick.id)
		table.remove(pool, table.find(pool, pick) :: number)
	end
	return ids
end

local function onOffer(player: Player)
	local data = DataService.get(player)
	if not data or not present then
		return
	end
	local cycle = cycleOf()
	if blessedCycle[player] == cycle then
		say(player, "La sirène t'a déjà béni. Reviens à sa prochaine visite.")
		return
	end
	local _, dish = bestDish(data)
	if not dish then
		say(player, "La sirène ne veut pas de poisson : offre-lui un sushi bien préparé.")
		return
	end
	local offer: Offer = {
		ids = drawChoices(),
		dishUid = dish.uid,
		cycle = cycle,
		expiresAt = os.clock() + SirenConfig.offerTimeoutSeconds,
	}
	offers[player] = offer
	Remotes.event("SirenEvent"):FireClient(player, "Offer", { ids = offer.ids, timeout = SirenConfig.offerTimeoutSeconds })
end

local function chooseBlessing(player: Player, blessingId: unknown): (boolean, string)
	local offer = offers[player]
	offers[player] = nil
	local data = DataService.get(player)
	if not offer or not data or os.clock() > offer.expiresAt then
		return false, "La sirène s'est lassée d'attendre."
	end
	if type(blessingId) ~= "string" or not table.find(offer.ids, blessingId) then
		return false, "Choix invalide."
	end
	local blessing = Lookup.Blessings[blessingId]
	local index
	for i, dish in data.dishes do
		if dish.uid == offer.dishUid then
			index = i
		end
	end
	if not blessing or not index then
		return false, "Ton plat n'est plus là."
	end

	DataService.update(player, "dishes", function(dishes)
		table.remove(dishes, index)
		return dishes
	end)
	DataService.update(player, "blessings", function(blessings)
		-- Retire d'abord les bénédictions finies, puis active (ou renouvelle) celle-ci.
		for id, entry in blessings do
			local other = Lookup.Blessings[id]
			if not other or not isActive(entry, other) then
				blessings[id] = nil
			end
		end
		if blessing.unit == "Time" then
			blessings[blessing.id] = { expiresAt = os.time() + blessing.amount, charges = 0 }
		else
			blessings[blessing.id] = { expiresAt = 0, charges = blessing.amount }
		end
		return blessings
	end)
	blessedCycle[player] = offer.cycle
	return true, `La sirène te bénit : {blessing.name} !`
end

local function setPresent(value: boolean)
	if value == present then
		return
	end
	present = value
	model.Parent = if value then Workspace else nil
	if value then
		Remotes.event("Announce"):FireAllClients("Une sirène est apparue près du ponton... offre-lui un sushi réussi.", Color3.fromRGB(120, 230, 230))
	else
		for player in offers do
			offers[player] = nil
		end
	end
end

function SirenService.start()
	model = Siren.build()
	local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then
		prompt.Triggered:Connect(onOffer)
	end
	Remotes.func("ChooseBlessing").OnServerInvoke = chooseBlessing

	task.spawn(function()
		while true do
			setPresent(isPresent())
			task.wait(1)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		offers[player] = nil
		blessedCycle[player] = nil
	end)
end

return SirenService
