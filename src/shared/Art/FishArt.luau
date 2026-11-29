--!strict
-- Modèles 3D voxel des prises. Utilisé par le client (prise qui saute de l'eau, ombre sous l'eau)
-- et par le serveur (statues, trophées).
--
--   FishArt.build(catchId, length?) -> Model   (length = longueur voulue en studs)
--
-- Un poisson avec un modèle dédié a son fichier dans Art/Fish/<Id>.luau.
-- Les autres sont construits à partir d'une forme de base (Archetypes) et de leur apparence (Looks). Remplacer un modèle généré par un vrai mesh (Blender) :
-- ajouter le mesh dans ReplicatedStorage.Assets.Catches.<Id>, il est pris en priorité.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VoxelModel = require(script.Parent.VoxelModel)
local Archetypes = require(script.Parent.Archetypes)
local Looks = require(script.Parent.Looks)
local Lookup = require(script.Parent.Parent.Data.Lookup)
type Box = VoxelModel.Box

type Spec = Archetypes.Spec

local FishArt = {}

local custom: { [string]: Spec } = {}
for _, module in script.Parent.Fish:GetChildren() do
	if module:IsA("ModuleScript") then
		custom[module.Name] = require(module) :: any
	end
end

local function specFor(catchId: string): Spec
	if custom[catchId] then
		return custom[catchId]
	end
	local look = Looks[catchId]
	if not look then
		local catch = Lookup.Catches[catchId]
		look = (Looks :: any).default[if catch then catch.kind else "Fish"] or (Looks :: any).default.Fish
	end
	local build = Archetypes[look.shape] or Archetypes.Fusiform
	return build(look)
end

-- Construit le modèle d'une prise, à la longueur voulue (en studs).
function FishArt.build(catchId: string, length: number?): Model
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Catches")
	local mesh = folder and folder:FindFirstChild(catchId)
	if mesh and (mesh:IsA("Model") or mesh:IsA("BasePart")) then
		local copy: Model
		if mesh:IsA("Model") then
			copy = mesh:Clone()
		else
			copy = Instance.new("Model")
			copy.Name = catchId
			local part = mesh:Clone() :: BasePart
			part.Parent = copy
			copy.PrimaryPart = part
		end
		for _, d in copy:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
			end
		end
		if length then
			local size = copy:GetExtentsSize()
			copy:ScaleTo(copy:GetScale() * length / math.max(size.X, size.Y, size.Z))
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
