--!strict
-- Ouverture des crates. Le tirage se fait ici, avec Util/WeightedRandom ; le client ne fait que l'animer.
-- Seules les crates payées en pièces s'ouvrent pour l'instant (clés, Robux et événements : plus tard).
--
-- Remote : OpenCrate(crateId) -> (reward | nil, message)
--   reward = { itemType, itemId, amount, refund? } ; refund = pièces rendues pour une canne déjà possédée.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lookup = require(Shared.Data.Lookup)
local ShopConfig = require(Shared.Data.ShopConfig)
local WeightedRandom = require(Shared.Util.WeightedRandom)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)

local CrateService = {}

local rng = Random.new()
local lastOpen: { [Player]: number } = {}

local function grant(player: Player, reward: any): number?
	if reward.itemType == "Bait" then
		DataService.update(player, "baits", function(baits)
			baits[reward.itemId] = math.min((baits[reward.itemId] or 0) + reward.amount, ShopConfig.maxBaitStack)
			return baits
		end)
	elseif reward.itemType == "Coins" then
		DataService.update(player, "coins", function(coins)
			return coins + reward.amount
		end)
	elseif reward.itemType == "Rod" then
		local data = DataService.get(player) :: any
		if data.ownedRods[reward.itemId] then
			local refund = math.floor(Lookup.Rods[reward.itemId].price * ShopConfig.duplicateRodRefund)
			DataService.update(player, "coins", function(coins)
				return coins + refund
			end)
			return refund
		end
		DataService.update(player, "ownedRods", function(owned)
			owned[reward.itemId] = true
			return owned
		end)
	elseif reward.itemType == "Cosmetic" then
		DataService.update(player, "cosmetics", function(cosmetics)
			cosmetics[reward.itemId] = true
			return cosmetics
		end)
	end
	return nil
end

function CrateService.open(player: Player, crateId: unknown): (any?, string)
	local data = DataService.get(player)
	if not data or typeof(crateId) ~= "string" then
		return nil, "Crate inconnue."
	end
	local crate = Lookup.Crates[crateId :: string]
	if not crate then
		return nil, "Crate inconnue."
	end
	if crate.currency ~= "Coins" then
		return nil, "Bientôt disponible."
	end
	if os.clock() - (lastOpen[player] or -math.huge) < ShopConfig.crateCooldown then
		return nil, "Doucement, une crate à la fois !"
	end
	if data.coins < crate.price then
		return nil, `Il te manque {crate.price - data.coins} pièces.`
	end
	lastOpen[player] = os.clock()

	local reward = WeightedRandom.pick(crate.rewards, function(r)
		return r.weight
	end, rng)
	if not reward then
		return nil, "Crate vide."
	end
	-- Payer puis donner dans la même étape serveur, sans attente entre les deux.
	DataService.update(player, "coins", function(coins)
		return coins - crate.price
	end)
	local refund = grant(player, reward)
	return { itemType = reward.itemType, itemId = reward.itemId, amount = reward.amount, refund = refund }, "ok"
end

function CrateService.start()
	Remotes.func("OpenCrate").OnServerInvoke = function(player: Player, crateId: unknown)
		return CrateService.open(player, crateId)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastOpen[player] = nil
	end)
end

return CrateService
