--!strict
-- Cuisine, côté client : ouvre le plan de travail, achète les ingrédients, joue le mini-jeu.
-- Le serveur vérifie tout et crée le plat.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)

local Client = script.Parent.Parent
local Hud = require(Client.UI.Hud)
local KitchenPanel = require(Client.UI.KitchenPanel)
local CookingMinigame = require(Client.UI.CookingMinigame)
local DataController = require(script.Parent.DataController)

local KitchenController = {}

local busy = false
-- Le panneau ne se rouvre pas tout seul après le mini-jeu : un clic tardif tomberait sur le
-- bouton « Cuisiner » réapparu sous la souris et lancerait une recette non voulue.
-- Le joueur le rouvre avec le plan de travail (E).

local function cook(recipeId: string)
	if busy then
		return
	end
	busy = true
	local params, err = Remotes.func("StartCooking"):InvokeServer(recipeId)
	if not params then
		Hud.setStatus(err or "Impossible de cuisiner.", 3)
		busy = false
		return
	end
	KitchenPanel.hide()
	local gui = Players.LocalPlayer.PlayerGui:WaitForChild("AbyssesHud") :: ScreenGui
	local scores = CookingMinigame.run(gui, params)
	local dish, finishErr = Remotes.func("FinishCooking"):InvokeServer(scores)
	if dish then
		Hud.setStatus(`{params.recipeName} prêt ! Qualité x{dish.quality}, {dish.price} pièces au comptoir. Reviens au plan de travail pour cuisiner encore.`, 5)
	else
		Hud.setStatus(finishErr or "La préparation a échoué.", 3)
	end
	busy = false
end

function KitchenController.start()
	local gui = Players.LocalPlayer.PlayerGui:WaitForChild("AbyssesHud") :: ScreenGui
	KitchenPanel.create(gui, {
		onBuy = function(ingredientId: string)
			local ok, text = Remotes.func("BuyIngredient"):InvokeServer(ingredientId)
			Hud.setStatus(text, 2)
			if ok then
				KitchenPanel.refresh(DataController.get())
			end
		end,
		onCook = cook,
	})

	Remotes.event("OpenKitchen").OnClientEvent:Connect(function()
		if not busy then
			KitchenPanel.show(DataController.get())
		end
	end)
	DataController.changed:Connect(function()
		if KitchenPanel.isOpen() then
			KitchenPanel.refresh(DataController.get())
		end
	end)
end

return KitchenController
