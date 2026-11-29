--!strict
-- Modèles 3D voxel des prises. Utilisé par le client (prise qui saute de l'eau, ombre sous l'eau)
-- et par le serveur (statues, trophées).
--
--   FishArt.build(catchId, length?) -> Model   (length = longueur voulue en studs)
--
-- Un poisson avec un modèle dédié a son fichier dans Art/Fish/<Id>.luau.
-- Les autres utilisent un modèle générique selon leur type (Fish, Creature, Junk, Treasure),
-- coloré par la palette ci-dessous. Remplacer un modèle généré par un vrai mesh (Blender) :
-- ajouter le mesh dans ReplicatedStorage.Assets.Catches.<Id>, il est pris en priorité.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VoxelModel = require(script.Parent.VoxelModel)
local Lookup = require(script.Parent.Parent.Data.Lookup)
type Box = VoxelModel.Box

type Spec = { boxes: { Box }, length: number }

local FishArt = {}

local custom: { [string]: Spec } = {}
for _, module in script.Parent.Fish:GetChildren() do
	if module:IsA("ModuleScript") then
		custom[module.Name] = require(module) :: any
	end
end

type Palette = { back: Color3, side: Color3, belly: Color3, fin: Color3, stripe: Color3? }

local PALETTES: { [string]: Palette } = {
	Sardine = { back = Color3.fromRGB(60, 100, 150), side = Color3.fromRGB(190, 205, 215), belly = Color3.fromRGB(240, 242, 245), fin = Color3.fromRGB(150, 170, 190) },
	Perch = { back = Color3.fromRGB(70, 100, 40), side = Color3.fromRGB(170, 175, 70), belly = Color3.fromRGB(230, 220, 170), fin = Color3.fromRGB(230, 100, 50), stripe = Color3.fromRGB(50, 70, 30) },
	Mackerel = { back = Color3.fromRGB(30, 110, 120), side = Color3.fromRGB(170, 200, 205), belly = Color3.fromRGB(240, 240, 235), fin = Color3.fromRGB(90, 120, 130), stripe = Color3.fromRGB(20, 50, 70) },
	SeaBass = { back = Color3.fromRGB(80, 95, 110), side = Color3.fromRGB(175, 185, 195), belly = Color3.fromRGB(235, 238, 240), fin = Color3.fromRGB(120, 130, 140) },
}

local function genericFish(p: Palette): Spec
	local boxes: { Box } = {
		{ name = "Body", pos = Vector3.zero, size = Vector3.new(1.4, 2.2, 3.6), color = p.side },
		{ name = "Back", pos = Vector3.new(0, 1.2, 0.1), size = Vector3.new(1.1, 0.4, 3.4), color = p.back },
		{ name = "Belly", pos = Vector3.new(0, -1.2, -0.1), size = Vector3.new(1.1, 0.3, 3.0), color = p.belly },
		{ name = "Head", pos = Vector3.new(0, 0, -2.2), size = Vector3.new(1.2, 1.6, 1.0), color = p.side },
		{ name = "Nose", pos = Vector3.new(0, -0.1, -2.85), size = Vector3.new(0.9, 0.9, 0.4), color = p.back },
		{ name = "Stalk", pos = Vector3.new(0, 0, 2.3), size = Vector3.new(0.7, 1.0, 1.2), color = p.side },
		{ name = "TailUpper", pos = Vector3.new(0, 0.6, 3.1), size = Vector3.new(0.2, 1.4, 0.8), color = p.fin, rot = Vector3.new(35, 0, 0) },
		{ name = "TailLower", pos = Vector3.new(0, -0.6, 3.1), size = Vector3.new(0.2, 1.4, 0.8), color = p.fin, rot = Vector3.new(-35, 0, 0) },
		{ name = "Dorsal", pos = Vector3.new(0, 1.7, 0), size = Vector3.new(0.18, 0.8, 1.6), color = p.fin, rot = Vector3.new(20, 0, 0) },
	}
	VoxelModel.mirror(boxes, { name = "Eye", pos = Vector3.new(0.62, 0.3, -2.3), size = Vector3.new(0.06, 0.4, 0.4), color = Color3.fromRGB(250, 250, 250) })
	VoxelModel.mirror(boxes, { name = "Pupil", pos = Vector3.new(0.66, 0.3, -2.35), size = Vector3.new(0.05, 0.22, 0.22), color = Color3.fromRGB(15, 15, 15) })
	VoxelModel.mirror(boxes, { name = "Pectoral", pos = Vector3.new(0.8, -0.5, -1.2), size = Vector3.new(0.5, 0.12, 0.7), color = p.fin, rot = Vector3.new(0, 0, -25) })
	if p.stripe then
		for i = -1, 1 do
			VoxelModel.mirror(boxes, { name = "Stripe", pos = Vector3.new(0.71, 0.3, i * 1.0), size = Vector3.new(0.05, 1.4, 0.3), color = p.stripe })
		end
	end
	return { boxes = boxes, length = 7 }
end

local function crab(): Spec
	local shell = Color3.fromRGB(210, 80, 50)
	local dark = Color3.fromRGB(150, 50, 30)
	local boxes: { Box } = {
		{ name = "Body", pos = Vector3.zero, size = Vector3.new(3, 1, 2.2), color = shell },
		{ name = "Top", pos = Vector3.new(0, 0.6, 0.1), size = Vector3.new(2.4, 0.3, 1.8), color = dark },
	}
	VoxelModel.mirror(boxes, { name = "Eye", pos = Vector3.new(0.5, 1.0, -1.0), size = Vector3.new(0.25, 0.6, 0.25), color = Color3.fromRGB(20, 20, 20) })
	VoxelModel.mirror(boxes, { name = "Arm", pos = Vector3.new(1.7, 0.1, -1.4), size = Vector3.new(0.35, 0.35, 1.2), color = shell, rot = Vector3.new(0, -30, 0) })
	VoxelModel.mirror(boxes, { name = "Claw", pos = Vector3.new(2.1, 0.2, -2.2), size = Vector3.new(0.9, 0.6, 0.9), color = dark })
	for i = -1, 1 do
		VoxelModel.mirror(boxes, { name = "Leg", pos = Vector3.new(1.8, -0.4, i * 0.6), size = Vector3.new(1.0, 0.2, 0.2), color = shell, rot = Vector3.new(0, 0, -30) })
	end
	return { boxes = boxes, length = 5 }
end

local function octopus(): Spec
	local skin = Color3.fromRGB(190, 70, 120)
	local boxes: { Box } = {
		{ name = "Head", pos = Vector3.new(0, 1.2, 0.3), size = Vector3.new(2.2, 2.4, 2.4), color = skin },
		{ name = "Base", pos = Vector3.new(0, -0.2, 0), size = Vector3.new(2.4, 0.8, 2.4), color = skin },
	}
	VoxelModel.mirror(boxes, { name = "Eye", pos = Vector3.new(0.6, 0.6, -1.21), size = Vector3.new(0.5, 0.5, 0.06), color = Color3.fromRGB(255, 230, 120), glow = true })
	for i = 0, 7 do
		local a = i * math.pi / 4
		table.insert(boxes, {
			name = "Tentacle",
			pos = Vector3.new(math.cos(a) * 1.6, -0.7, math.sin(a) * 1.6),
			size = Vector3.new(0.4, 0.3, 1.8),
			color = skin,
			rot = Vector3.new(0, -math.deg(a) + 90, 0),
		})
	end
	return { boxes = boxes, length = 4.5 }
end

local function boot(): Spec
	local leather = Color3.fromRGB(90, 60, 40)
	return {
		boxes = {
			{ name = "Leg", pos = Vector3.new(0, 1, 0.5), size = Vector3.new(1.2, 2.4, 1.2), color = leather, material = Enum.Material.Leather },
			{ name = "Foot", pos = Vector3.new(0, -0.2, -0.4), size = Vector3.new(1.2, 0.9, 2.6), color = leather, material = Enum.Material.Leather },
			{ name = "Sole", pos = Vector3.new(0, -0.75, -0.4), size = Vector3.new(1.3, 0.2, 2.7), color = Color3.fromRGB(40, 30, 25) },
			{ name = "Weed", pos = Vector3.new(0.4, 2.4, 0.6), size = Vector3.new(0.15, 1.0, 0.15), color = Color3.fromRGB(60, 140, 60), rot = Vector3.new(0, 0, 20) },
		},
		length = 3,
	}
end

local function bottle(): Spec
	local glass = Color3.fromRGB(120, 200, 150)
	return {
		boxes = {
			{ name = "Glass", pos = Vector3.zero, size = Vector3.new(1, 1, 2.4), color = glass, material = Enum.Material.Glass, transparency = 0.35 },
			{ name = "Neck", pos = Vector3.new(0, 0, -1.6), size = Vector3.new(0.45, 0.45, 0.9), color = glass, material = Enum.Material.Glass, transparency = 0.35 },
			{ name = "Cork", pos = Vector3.new(0, 0, -2.15), size = Vector3.new(0.4, 0.4, 0.3), color = Color3.fromRGB(170, 120, 70) },
			{ name = "Letter", pos = Vector3.zero, size = Vector3.new(0.6, 0.6, 1.6), color = Color3.fromRGB(240, 225, 180) },
		},
		length = 3,
	}
end

local function chest(): Spec
	local wood = Color3.fromRGB(110, 70, 40)
	local rust = Color3.fromRGB(150, 85, 45)
	local gold = Color3.fromRGB(255, 200, 60)
	return {
		boxes = {
			{ name = "Box", pos = Vector3.zero, size = Vector3.new(3, 1.6, 2), color = wood, material = Enum.Material.WoodPlanks },
			{ name = "Lid", pos = Vector3.new(0, 1.15, 0.2), size = Vector3.new(3, 0.7, 2), color = wood, material = Enum.Material.WoodPlanks, rot = Vector3.new(-15, 0, 0) },
			{ name = "BandL", pos = Vector3.new(-1.1, 0.3, 0), size = Vector3.new(0.25, 2.3, 2.1), color = rust, material = Enum.Material.CorrodedMetal },
			{ name = "BandR", pos = Vector3.new(1.1, 0.3, 0), size = Vector3.new(0.25, 2.3, 2.1), color = rust, material = Enum.Material.CorrodedMetal },
			{ name = "Gold", pos = Vector3.new(0, 0.85, 0), size = Vector3.new(2.6, 0.3, 1.7), color = gold, glow = true },
			{ name = "Lock", pos = Vector3.new(0, 0.6, -1.05), size = Vector3.new(0.5, 0.6, 0.15), color = gold, material = Enum.Material.Metal },
		},
		length = 3.5,
	}
end

local function specFor(catchId: string): Spec
	if custom[catchId] then
		return custom[catchId]
	end
	local catch = Lookup.Catches[catchId]
	if catchId == "Crab" then
		return crab()
	elseif catchId == "Octopus" then
		return octopus()
	elseif catch and catch.kind == "Junk" then
		return boot()
	elseif catchId == "BottleMessage" then
		return bottle()
	elseif catch and catch.kind == "Treasure" then
		return chest()
	end
	return genericFish(PALETTES[catchId] or PALETTES.SeaBass)
end

-- Construit le modèle d'une prise, à la longueur voulue (en studs).
function FishArt.build(catchId: string, length: number?): Model
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Catches")
	local mesh = folder and folder:FindFirstChild(catchId)
	if mesh and mesh:IsA("Model") then
		local copy = mesh:Clone()
		if length then
			local size = copy:GetExtentsSize()
			copy:ScaleTo(length / math.max(size.X, size.Y, size.Z))
		end
		return copy
	end
	local spec = specFor(catchId)
	local scale = if length then length / spec.length else 1
	return VoxelModel.build(catchId, spec.boxes, scale)
end

-- Vrai si la prise a un modèle fait sur mesure (sinon elle utilise un modèle générique).
function FishArt.hasCustomModel(catchId: string): boolean
	return custom[catchId] ~= nil
end

return FishArt
