--!strict
-- Attribue un terrain (1 à Plots.slotCount) à chaque joueur et le libère à son départ.
-- Le terrain affiche le nom de son propriétaire ; les terrains sont visibles de tous.
-- Aucune donnée joueur n'est modifiée ici.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Plots = require(ReplicatedStorage:WaitForChild("Shared").Data.Plots)

local PlotService = {}

local owners: { [number]: Player } = {} -- slot -> joueur
local slotOf: { [Player]: number } = {}

local function plotModel(slot: number): Model?
	local island = Workspace:FindFirstChild("Island")
	local plots = island and island:FindFirstChild("Plots")
	local found = plots and plots:FindFirstChild(`Plot{slot}`)
	return if found and found:IsA("Model") then found else nil
end

local function setLabel(slot: number, userId: number, text: string)
	local model = plotModel(slot)
	if not model then
		return
	end
	model:SetAttribute("OwnerUserId", userId)
	local plate = model:FindFirstChild("NamePlate")
	local gui = plate and plate:FindFirstChild("NameGui")
	local label = gui and gui:FindFirstChild("Label")
	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end

local function assign(player: Player)
	if slotOf[player] then
		return
	end
	for slot = 1, Plots.slotCount do
		if not owners[slot] then
			owners[slot] = player
			slotOf[player] = slot
			setLabel(slot, player.UserId, `Restaurant de {player.DisplayName}`)
			return
		end
	end
	warn("[PlotService] aucun terrain libre pour " .. player.Name)
end

local function release(player: Player)
	local slot = slotOf[player]
	if not slot then
		return
	end
	slotOf[player] = nil
	owners[slot] = nil
	setLabel(slot, 0, "Terrain libre")
end

-- Terrain du joueur (nil si aucun terrain libre au moment de son arrivée).
function PlotService.get(player: Player): Model?
	local slot = slotOf[player]
	return if slot then plotModel(slot) else nil
end

function PlotService.slot(player: Player): number?
	return slotOf[player]
end

function PlotService.start()
	Players.PlayerAdded:Connect(assign)
	Players.PlayerRemoving:Connect(release)
	for _, player in Players:GetPlayers() do
		assign(player)
	end
end

return PlotService
