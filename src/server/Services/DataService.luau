--!strict
-- Sauvegarde des données joueur avec ProfileStore (verrouillage de session = pas de duplication d'objets).
-- Si le paquet ProfileStore n'est pas installé dans ServerPackages (`wally install`), on bascule sur une mémoire
-- temporaire pour pouvoir tester dans Studio. Rien n'est alors sauvegardé.
--
-- API pour les autres services :
--   DataService.get(player) -> PlayerData?            lecture
--   DataService.update(player, key, fn)               seule façon de modifier une valeur
--   DataService.playerReady:Connect(fn(player, data)) quand les données sont chargées
--   DataService.changed:Connect(fn(player, key, value)) après chaque update

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PlayerTemplate = require(Shared.Data.PlayerTemplate)
local Remotes = require(Shared.Net.Remotes)

type PlayerData = PlayerTemplate.PlayerData

local STORE_NAME = "PlayerData_v1"

local DataService = {}

local readyEvent = Instance.new("BindableEvent")
DataService.playerReady = readyEvent.Event

local changedEvent = Instance.new("BindableEvent")
-- (player, key, newValue) après chaque DataService.update.
DataService.changed = changedEvent.Event

local profiles: { [Player]: any } = {}

local function deepCopy<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value :: any do
		copy[k] = deepCopy(v)
	end
	return copy :: any
end

-- Mémoire temporaire, même interface minimale qu'un profil ProfileStore.
local function memoryProfile(): any
	return {
		Data = deepCopy(PlayerTemplate),
		EndSession = function() end,
		OnSessionEnd = { Connect = function() end },
	}
end

local function loadProfileStore(): any?
	local packages = ServerScriptService:FindFirstChild("ServerPackages")
	local module = packages and packages:FindFirstChild("ProfileStore")
	if module and module:IsA("ModuleScript") then
		return require(module) :: any
	end
	warn("[DataService] ProfileStore absent : données en mémoire seulement, rien n'est sauvegardé.")
	return nil
end

local ProfileStore = loadProfileStore()
local store = ProfileStore and ProfileStore.New(STORE_NAME, PlayerTemplate)

local function onPlayerAdded(player: Player)
	local profile
	if store then
		profile = store:StartSessionAsync(`{player.UserId}`, {
			Cancel = function()
				return player.Parent ~= Players
			end,
		})
		if profile == nil then
			player:Kick("Impossible de charger tes données, reconnecte-toi.")
			return
		end
		profile:AddUserId(player.UserId)
		profile:Reconcile()
		profile.OnSessionEnd:Connect(function()
			profiles[player] = nil
			player:Kick("Ta session a été ouverte ailleurs.")
		end)
	else
		profile = memoryProfile()
	end

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	profiles[player] = profile
	readyEvent:Fire(player, profile.Data)
end

local function onPlayerRemoving(player: Player)
	local profile = profiles[player]
	profiles[player] = nil
	if profile then
		profile:EndSession()
	end
end

function DataService.get(player: Player): PlayerData?
	local profile = profiles[player]
	return profile and profile.Data
end

-- Modifie une clé et prévient le client. `fn` reçoit l'ancienne valeur et renvoie la nouvelle.
function DataService.update(player: Player, key: string, fn: (any) -> any)
	local data = DataService.get(player)
	assert(data, `données non chargées pour {player.Name}`)
	assert((PlayerTemplate :: any)[key] ~= nil, `clé inconnue : {key}`)
	local newValue = fn((data :: any)[key])
	;(data :: any)[key] = newValue
	Remotes.event("DataChanged"):FireClient(player, key, newValue)
	changedEvent:Fire(player, key, newValue)
end

function DataService.start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	Remotes.func("GetData").OnServerInvoke = function(player: Player)
		local deadline = os.clock() + 15
		while not profiles[player] and player.Parent == Players and os.clock() < deadline do
			task.wait(0.1)
		end
		return DataService.get(player)
	end
end

return DataService
