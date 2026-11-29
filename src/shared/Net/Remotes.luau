--!strict
-- Déclaration unique de tous les échanges client-serveur.
-- Le serveur crée les objets au démarrage ; le client les attend.
-- Règle : le client demande, le serveur décide. Aucune valeur (prise, argent) ne vient du client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EVENTS = {
	"DataChanged", -- serveur -> client : (key: string, value: any)
	"Announce", -- serveur -> clients : (message: string, color: Color3?)
	"FishingState", -- serveur -> client : (state: "Waiting" | "Bite" | "Result" | "Escaped" | "Message", payload: any?)
	"ReelResult", -- client -> serveur : (success: boolean) à la fin du mini-jeu
	"OpenKitchen", -- serveur -> client : () le joueur a utilisé le plan de travail
	"SirenEvent", -- serveur -> client : (kind: "Offer", payload: { ids: { string }, timeout: number })
	"ServiceEvent", -- serveur -> client : (kind: "Started" | "Arrive" | "Leave" | "Ended", payload)
}

local FUNCTIONS = {
	"GetData", -- client -> serveur : () -> PlayerData
	"BuyIngredient", -- client -> serveur : (ingredientId) -> (ok: boolean, message: string)
	"StartCooking", -- client -> serveur : (recipeId) -> (params | nil, message: string?)
	"FinishCooking", -- client -> serveur : (scores: { number }) -> (dish | nil, message: string?)
	"ToggleService", -- client -> serveur : () -> (state: "started" | "ended" | "none", message: string)
	"ChooseBlessing", -- client -> serveur : (blessingId) -> (ok: boolean, message: string)
	"ServeCustomer", -- client -> serveur : (customerId: number) -> (ok: boolean, message: string, result: { pay, tip }?)
}

local FOLDER_NAME = "Remotes"

local Remotes = {}

local function getFolder(): Folder
	if RunService:IsServer() then
		local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME) :: Folder?
		if not folder then
			local created = Instance.new("Folder")
			created.Name = FOLDER_NAME
			created.Parent = ReplicatedStorage
			folder = created
		end
		return folder :: Folder
	end
	return ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
end

-- À appeler une fois par le serveur au démarrage.
function Remotes.setup()
	assert(RunService:IsServer(), "Remotes.setup est réservé au serveur")
	local folder = getFolder()
	for _, name in EVENTS do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end
	for _, name in FUNCTIONS do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("RemoteFunction")
			remote.Name = name
			remote.Parent = folder
		end
	end
end

function Remotes.event(name: string): RemoteEvent
	assert(table.find(EVENTS, name), `RemoteEvent inconnu : {name}`)
	return getFolder():WaitForChild(name) :: RemoteEvent
end

function Remotes.func(name: string): RemoteFunction
	assert(table.find(FUNCTIONS, name), `RemoteFunction inconnue : {name}`)
	return getFolder():WaitForChild(name) :: RemoteFunction
end

return Remotes
