--!strict
-- Pêche, côté client : affiche l'état envoyé par le serveur et joue le mini-jeu.
-- Le lancer se fait par le prompt « Pêcher » du point de pêche (géré par le serveur).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)

local Client = script.Parent.Parent
local Hud = require(Client.UI.Hud)
local ReelMinigame = require(Client.UI.ReelMinigame)
local DataController = require(script.Parent.DataController)

local FishingController = {}

function FishingController.start()
	local gui = Hud.create()

	local function refresh()
		local data = DataController.get()
		if data then
			Hud.setStats(data)
			Hud.setInventory(data.inventory)
		end
	end
	DataController.changed:Connect(refresh)
	refresh()

	Remotes.event("Announce").OnClientEvent:Connect(function(text: string, color: Color3?)
		Hud.announce(text, color)
	end)

	Remotes.event("FishingState").OnClientEvent:Connect(function(state: string, payload: any)
		if state == "Waiting" then
			Hud.setStatus("En attente d'une touche...")
		elseif state == "Bite" then
			Hud.setStatus("Ça mord ! Maintiens pour garder le poisson dans la zone.")
			local success = ReelMinigame.run(gui, payload)
			Remotes.event("ReelResult"):FireServer(success)
			Hud.setStatus(if success then "" else "Raté...", 2)
		elseif state == "Result" then
			Hud.setStatus("", 0)
			Hud.showCatch(payload)
		elseif state == "Escaped" then
			Hud.setStatus("Le poisson s'est échappé...", 2.5)
		elseif state == "Message" then
			Hud.setStatus(payload, 3)
		end
	end)
end

return FishingController
