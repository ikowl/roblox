--!strict
-- Boutique et choix du joueur dans les menus : acheter une canne ou des appâts, équiper une canne,
-- changer de classe. Le serveur vérifie tout (prix, niveau, possession) ; le client ne fait que demander.
--
-- Remotes : ShopBuy, EquipRod, ChooseClass (voir docs/Interfaces.md).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lookup = require(Shared.Data.Lookup)
local ShopConfig = require(Shared.Data.ShopConfig)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)

local ShopService = {}

local lastClassChange: { [Player]: number } = {}

local function buyRod(player: Player, data: any, rodId: string): (boolean, string)
	local rod = Lookup.Rods[rodId]
	if not rod then
		return false, "Canne inconnue."
	end
	if data.ownedRods[rodId] then
		return false, "Tu as déjà cette canne."
	end
	if data.coins < rod.price then
		return false, `Il te manque {rod.price - data.coins} pièces.`
	end
	-- Payer, donner et équiper sans attente entre les étapes.
	DataService.update(player, "coins", function(coins)
		return coins - rod.price
	end)
	DataService.update(player, "ownedRods", function(owned)
		owned[rodId] = true
		return owned
	end)
	DataService.update(player, "equippedRodId", function()
		return rodId
	end)
	return true, `{rod.name} achetée et équipée !`
end

local function buyBait(player: Player, data: any, baitId: string, amount: unknown): (boolean, string)
	local bait = Lookup.Baits[baitId]
	if not bait then
		return false, "Appât inconnu."
	end
	if typeof(amount) ~= "number" or not table.find(ShopConfig.baitPacks, amount) then
		return false, "Quantité invalide."
	end
	local count = amount :: number
	local owned = data.baits[baitId] or 0
	if owned + count > ShopConfig.maxBaitStack then
		return false, "Ton sac d'appâts est plein."
	end
	local price = bait.price * count
	if data.coins < price then
		return false, `Il te manque {price - data.coins} pièces.`
	end
	DataService.update(player, "coins", function(coins)
		return coins - price
	end)
	DataService.update(player, "baits", function(baits)
		baits[baitId] = (baits[baitId] or 0) + count
		return baits
	end)
	return true, `+{count} {bait.name}`
end

function ShopService.buy(player: Player, kind: unknown, id: unknown, amount: unknown): (boolean, string)
	local data = DataService.get(player)
	if not data or typeof(id) ~= "string" then
		return false, "Achat impossible."
	end
	if kind == "Rod" then
		return buyRod(player, data, id :: string)
	elseif kind == "Bait" then
		return buyBait(player, data, id :: string, amount)
	end
	return false, "Achat impossible."
end

function ShopService.equipRod(player: Player, rodId: unknown): (boolean, string)
	local data = DataService.get(player)
	if not data or typeof(rodId) ~= "string" or not Lookup.Rods[rodId :: string] then
		return false, "Canne inconnue."
	end
	if not data.ownedRods[rodId :: string] then
		return false, "Tu n'as pas cette canne."
	end
	DataService.update(player, "equippedRodId", function()
		return rodId
	end)
	return true, `{Lookup.Rods[rodId :: string].name} équipée.`
end

function ShopService.equipCosmetic(player: Player, cosmeticId: unknown): (boolean, string)
	local data = DataService.get(player)
	if not data or typeof(cosmeticId) ~= "string" then
		return false, "Cosmétique inconnu."
	end
	if cosmeticId == "" then
		DataService.update(player, "equippedBobber", function()
			return ""
		end)
		return true, "Bouchon de base équipé."
	end
	local cosmetic = Lookup.Cosmetics[cosmeticId :: string]
	if not cosmetic or cosmetic.kind ~= "Bobber" then
		return false, "Cosmétique inconnu."
	end
	if not data.cosmetics[cosmetic.id] then
		return false, "Tu ne possèdes pas ce cosmétique."
	end
	DataService.update(player, "equippedBobber", function()
		return cosmetic.id
	end)
	return true, `{cosmetic.name} équipé.`
end

function ShopService.chooseClass(player: Player, classId: unknown): (boolean, string)
	local data = DataService.get(player)
	if not data or typeof(classId) ~= "string" then
		return false, "Classe inconnue."
	end
	local class = Lookup.Classes[classId :: string]
	if not class then
		return false, "Classe inconnue."
	end
	if data.classId == classId then
		return false, "C'est déjà ta classe."
	end
	local required = ShopConfig.classRequiredLevel[class.id] or 1
	if data.level < required then
		return false, `Niveau {required} requis.`
	end
	if os.clock() - (lastClassChange[player] or -math.huge) < ShopConfig.classChangeCooldown then
		return false, "Attends un peu avant de rechanger."
	end
	lastClassChange[player] = os.clock()
	DataService.update(player, "classId", function()
		return class.id
	end)
	DataService.update(player, "classLevels", function(levels)
		levels[class.id] = levels[class.id] or 1
		return levels
	end)
	return true, `Tu es maintenant {class.name} !`
end

function ShopService.start()
	Remotes.func("ShopBuy").OnServerInvoke = function(player: Player, kind: unknown, id: unknown, amount: unknown)
		return ShopService.buy(player, kind, id, amount)
	end
	Remotes.func("EquipRod").OnServerInvoke = function(player: Player, rodId: unknown)
		return ShopService.equipRod(player, rodId)
	end
	Remotes.func("EquipCosmetic").OnServerInvoke = function(player: Player, cosmeticId: unknown)
		return ShopService.equipCosmetic(player, cosmeticId)
	end
	Remotes.func("ChooseClass").OnServerInvoke = function(player: Player, classId: unknown)
		return ShopService.chooseClass(player, classId)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastClassChange[player] = nil
	end)
end

return ShopService
