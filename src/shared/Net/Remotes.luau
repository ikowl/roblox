--!strict
-- Déclaration unique de tous les échanges client-serveur.
-- Le serveur crée les objets au démarrage ; le client les attend.
-- Règle : le client demande, le serveur décide. Aucune valeur (prise, argent) ne vient du client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EVENTS = {
	"NpcTalk", -- serveur -> client : (npcId: string) le joueur a parlé à un PNJ
	"DataChanged", -- serveur -> client : (key: string, value: any)
	"Announce", -- serveur -> clients : (message: string, color: Color3?)
	"FishingState", -- serveur -> client : (state: "Waiting" | "Bite" | "Result" | "Escaped" | "Message", payload: any?)
	"ReelResult", -- client -> serveur : (success: boolean) à la fin du combat
	"CastCharge", -- client -> serveur : (spot: BasePart) début du maintien du lancer en jauge (le serveur note l'heure)
	"CastRequest", -- client -> serveur : (spot: BasePart) relâche = lancer ; le serveur calcule la zone d'après le temps de maintien (CastCharge)
	"StreakChanged", -- serveur -> client : (count: number, multiplier: number, broke: boolean) série de prises
	"OpenKitchen", -- serveur -> client : () le joueur a utilisé le plan de travail
	"SirenEvent", -- serveur -> client : (kind: "Offer", payload: { ids: { string }, timeout: number })
	"BossState", -- serveur -> client : (state: "Phase" | "Special" | "PhaseDone" | "Failed" | "Victory" | "Ended", payload) duel de boss (BossService)
	"BossAction", -- client -> serveur : (kind: "Reel" | "Special" | "Quit", success: boolean?) résultat du combat de phase, coup spécial, abandon
	"ServiceEvent", -- serveur -> client : (kind: "Started" | "Arrive" | "Leave" | "Ended", payload)
}

local FUNCTIONS = {
	"ClaimDaily", -- client -> serveur : () -> (ok: boolean, message: string, reward: table?)
	"EquipCosmetic", -- client -> serveur : (cosmeticId: string) -> (ok: boolean, message: string) ; "" = bouchon de base
	"ShopBuy", -- client -> serveur : (kind: "Rod" | "Bait", id, amount?) -> (ok: boolean, message: string)
	"EquipRod", -- client -> serveur : (rodId) -> (ok: boolean, message: string)
	"EquipCompanion", -- client -> serveur : (companionId: string) -> (ok: boolean, message: string) ("" = retirer)
	"UseAbility", -- client -> serveur : () -> (ok: boolean, message: string) active le talent de la classe
	"ChooseClass", -- client -> serveur : (classId) -> (ok: boolean, message: string)
	"OpenCrate", -- client -> serveur : (crateId) -> (reward | nil, message: string)
	"TutorialAdvance", -- client -> serveur : (stepId) -> boolean ; seulement les étapes "talk" et "ui"
	"TutorialSkip", -- client -> serveur : () -> boolean
	"GetData", -- client -> serveur : () -> PlayerData
	"BuyIngredient", -- client -> serveur : (ingredientId) -> (ok: boolean, message: string)
	"StartCooking", -- client -> serveur : (recipeId) -> (params | nil, message: string?)
	"FinishCooking", -- client -> serveur : (scores: { number }) -> (dish | nil, message: string?)
	"ToggleService", -- client -> serveur : () -> (state: "started" | "ended" | "none", message: string)
	"ChooseBlessing", -- client -> serveur : (blessingId) -> (ok: boolean, message: string)
	"StartBoss", -- client -> serveur : (spot: BasePart) -> (ok: boolean, message: string, info: { name, recommendedRodTier, rodTier, resumePhase, phases }?)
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
