--!strict
-- Compagnons : équiper l'un d'eux et lire ses bonus. Un seul compagnon à la fois.
--   EquipCompanion(id) -> (ok, message) ; "" = le retirer.
-- Les autres services lisent le bonus avec CompanionService.multiplier(joueur, champ).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lookup = require(Shared.Data.Lookup)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)

local CompanionService = {}

local lastEquip: { [Player]: number } = {}

-- Bonus du compagnon équipé pour un champ (1 si aucun).
function CompanionService.multiplier(player: Player, field: string): number
	local data = DataService.get(player)
	if not data or data.equippedCompanion == "" then
		return 1
	end
	local companion = Lookup.Companions[data.equippedCompanion]
	return if companion then (companion.perk :: any)[field] or 1 else 1
end

local function equip(player: Player, companionId: unknown): (boolean, string)
	local data = DataService.get(player)
	if not data or type(companionId) ~= "string" then
		return false, "Compagnon inconnu."
	end
	if os.clock() - (lastEquip[player] or -math.huge) < 1 then
		return false, "Doucement."
	end
	lastEquip[player] = os.clock()
	if companionId == "" then
		DataService.update(player, "equippedCompanion", function()
			return ""
		end)
		return true, "Compagnon retiré."
	end
	local companion = Lookup.Companions[companionId]
	if not companion or not data.companions[companionId] then
		return false, "Tu ne possèdes pas ce compagnon."
	end
	DataService.update(player, "equippedCompanion", function()
		return companionId
	end)
	return true, `{companion.name} t'accompagne.`
end

function CompanionService.start()
	Remotes.func("EquipCompanion").OnServerInvoke = equip
	Players.PlayerRemoving:Connect(function(player)
		lastEquip[player] = nil
	end)
end

return CompanionService
