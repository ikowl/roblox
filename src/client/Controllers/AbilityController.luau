--!strict
-- Touche R : active le talent de la classe. Le serveur décide (recharge, effet) et répond par un message.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared").Net.Remotes)

local Hud = require(script.Parent.Parent.UI.Hud)

local AbilityController = {}

function AbilityController.start()
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed or input.KeyCode ~= Enum.KeyCode.R then
			return
		end
		local _, text = Remotes.func("UseAbility"):InvokeServer()
		if text and text ~= "" then
			Hud.setStatus(text, 3)
		end
	end)
end

return AbilityController
