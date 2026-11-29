--!strict
-- Copie locale (lecture seule) des données du joueur, tenue à jour par le serveur.
--   DataController.get() -> PlayerData?
--   DataController.changed:Connect(fn(key, value))

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared").Net.Remotes)

local DataController = {}

local changedEvent = Instance.new("BindableEvent")
DataController.changed = changedEvent.Event

local data: any = nil

function DataController.get(): any
	return data
end

function DataController.start()
	Remotes.event("DataChanged").OnClientEvent:Connect(function(key: string, value: any)
		if data then
			data[key] = value
		end
		changedEvent:Fire(key, value)
	end)
	data = Remotes.func("GetData"):InvokeServer()
end

return DataController
