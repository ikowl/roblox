--!strict
-- Vitrine de l'art, construite seulement dans Studio (jamais en jeu publié) :
-- une plateforme au large (x = 220) avec toutes les formes de base, toutes les prises
-- et les 6 paliers de rareté, pour vérifier les modèles d'un coup d'œil.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Art = ReplicatedStorage:WaitForChild("Shared").Art
local Archetypes = require(Art.Archetypes)
local FishArt = require(Art.FishArt)
local RarityFx = require(Art.RarityFx)
local VoxelModel = require(Art.VoxelModel)
local Catches = require(ReplicatedStorage.Shared.Data.Catches)

local ArtGallery = {}

local ORIGIN = Vector3.new(220, 2, 0)
local SPACING = 14
local RARITIES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Divine", "Cosmic", "Secret", "Abyssal" }
local SHAPES = { "Fusiform", "Tall", "Flat", "Eel", "Round", "Shark", "Ray", "Jelly", "Crab", "Octopus", "Squid", "Shell", "Boot", "Bottle", "Chest" }

local DEMO_LOOK: Archetypes.Look = {
	shape = "Fusiform",
	back = Color3.fromRGB(40, 90, 140),
	side = Color3.fromRGB(90, 170, 200),
	belly = Color3.fromRGB(235, 240, 240),
	fin = Color3.fromRGB(240, 140, 60),
	accent = Color3.fromRGB(250, 230, 90),
	pattern = "Spots",
}

local function label(parent: Instance, position: Vector3, text: string)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Transparency = 1
	p.Size = Vector3.one
	p.Position = position
	p.Parent = parent
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(200, 36)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 400
	gui.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.3
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Text = text
	t.Parent = gui
end

local function place(parent: Instance, model: Model, position: Vector3, name: string)
	local size = model:GetExtentsSize()
	model:PivotTo(CFrame.new(position + Vector3.new(0, size.Y / 2 + 1, 0)) * CFrame.Angles(0, math.rad(90), 0))
	model.Parent = parent
	label(parent, position + Vector3.new(0, size.Y + 3, 0), name)
end

function ArtGallery.start()
	if not RunService:IsStudio() then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "ArtGallery"
	folder.Parent = Workspace

	local rows = { #SHAPES, #Catches, #RARITIES }
	local width = math.max(table.unpack(rows)) * SPACING + SPACING
	local floor = Instance.new("Part")
	floor.Anchored = true
	floor.Size = Vector3.new(width, 1, 3 * 22 + 10)
	floor.Position = ORIGIN + Vector3.new(width / 2 - SPACING, -0.5, 22)
	floor.Color = Color3.fromRGB(60, 60, 70)
	floor.Material = Enum.Material.Slate
	floor.Parent = folder

	-- Rangée 1 : les formes de base avec une apparence de démonstration.
	for i, shape in SHAPES do
		local look = table.clone(DEMO_LOOK)
		look.shape = shape
		local spec = (Archetypes :: any)[shape](look)
		local model = VoxelModel.build(shape, spec.boxes, 6 / spec.length)
		place(folder, model, ORIGIN + Vector3.new((i - 1) * SPACING, 0, 0), shape)
	end
	-- Rangée 2 : toutes les prises du jeu, à leur apparence réelle.
	for i, catch in Catches do
		place(folder, FishArt.build(catch.id, 6), ORIGIN + Vector3.new((i - 1) * SPACING, 0, 22), catch.name)
	end
	-- Rangée 3 : les 6 paliers de rareté sur le même poisson.
	for i, rarityId in RARITIES do
		local model = FishArt.build("SeaBass", 6 * RarityFx.sizeMultiplier(rarityId))
		place(folder, model, ORIGIN + Vector3.new((i - 1) * SPACING * 1.4, 0, 44), rarityId)
		RarityFx.apply(model, rarityId)
	end
end

return ArtGallery
