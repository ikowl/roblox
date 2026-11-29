--!strict
-- Offrande à la sirène : affiche les trois bénédictions proposées par le serveur et envoie le choix.
-- Le serveur décide de tout (tirage, plat retiré, durée) ; ici on affiche et on demande.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared").Net.Remotes)

local Client = script.Parent.Parent
local Hud = require(Client.UI.Hud)
local SirenPanel = require(Client.UI.SirenPanel)

local SirenController = {}

function SirenController.start()
	local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("AbyssesHud") :: ScreenGui
	SirenPanel.create(gui, function(blessingId: string)
		SirenPanel.hide()
		local _, text = Remotes.func("ChooseBlessing"):InvokeServer(blessingId)
		Hud.setStatus(text, 4)
	end)

	Remotes.event("SirenEvent").OnClientEvent:Connect(function(kind: string, payload: any)
		if kind == "Offer" then
			SirenPanel.show(payload.ids)
			task.delay(payload.timeout, function()
				SirenPanel.hide()
			end)
		end
	end)
end

return SirenController
