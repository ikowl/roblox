--!strict
-- Récompenses journalières : une par jour (UTC), série de 7 jours qui se répète et s'améliore.
-- Remote : ClaimDaily() -> (ok, message, reward?)   reward = {day, coins, baits, crates}
-- L'état (série, dernier jour réclamé) est dans PlayerData ; le serveur décide de tout.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DailyRewards = require(Shared.Data.DailyRewards)
local Products = require(Shared.Data.Products)
local Daily = require(Shared.Util.Daily)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)
local CrateService = require(script.Parent.CrateService)
local ProductService = require(script.Parent.ProductService)

local DailyService = {}

local claiming: { [Player]: boolean } = {}

function DailyService.claim(player: Player): (boolean, string, any?)
	local data = DataService.get(player)
	if not data then
		return false, "Données non chargées.", nil
	end
	if claiming[player] then
		return false, "Un instant...", nil
	end
	local status = Daily.status(data, os.time())
	if not status.canClaim then
		return false, "Reviens demain pour la prochaine récompense !", nil
	end
	claiming[player] = true

	local reward = DailyRewards.days[status.day]
	local coins = if reward.coins then math.floor(reward.coins * status.bonus + 0.5) else 0
	local crates: { [string]: number } = {}
	for crateId, n in reward.crates or {} do
		crates[crateId] = n
	end
	-- Les VIP reçoivent une crate de plus chaque jour.
	if ProductService.hasVip(player) then
		crates[Products.vipDailyCrate] = (crates[Products.vipDailyCrate] or 0) + 1
	end

	-- Série et jour réclamé, puis la récompense, dans la même étape serveur.
	DataService.update(player, "dailyStreak", function()
		return status.newStreak
	end)
	DataService.update(player, "lastDailyClaim", function()
		return status.today
	end)
	if coins > 0 then
		DataService.update(player, "coins", function(c)
			return c + coins
		end)
	end
	if reward.baits then
		DataService.update(player, "baits", function(baits)
			for baitId, n in reward.baits :: { [string]: number } do
				baits[baitId] = (baits[baitId] or 0) + n
			end
			return baits
		end)
	end
	for crateId, n in crates do
		CrateService.give(player, crateId, n)
	end
	claiming[player] = nil
	return true, "Récompense réclamée !", { day = status.day, coins = coins, baits = reward.baits or {}, crates = crates }
end

function DailyService.start()
	Remotes.func("ClaimDaily").OnServerInvoke = function(player: Player)
		return DailyService.claim(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		claiming[player] = nil
	end)
end

return DailyService
