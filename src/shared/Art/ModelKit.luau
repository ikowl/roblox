--!strict
-- Kit de vrais modèles 3D low-poly (arbres, rochers, buissons, palmier, cabane, restaurant...) fabriqués par
-- tools/meshgen (Python) et importés UNE FOIS dans Studio (voir docs/Savoir-faire/Kit-de-modeles-3d.md).
-- Tant que le kit n'est pas importé, `ModelKit.spawn` renvoie nil et les fonctions de LowPoly / IslandArt
-- retombent sur leurs versions en blocs : le jeu ne casse jamais.
--
-- Le kit vit dans ReplicatedStorage.ModelKit : un MeshPart par couleur, nommé « Modele__piece » (ex. TreeRound__trunk).
-- Le manifeste (Data/ModelKit.luau) donne pour chaque pièce son centre, sa taille, sa couleur et son matériau par défaut.
-- On ne se sert que du MeshId et de la taille du MeshPart importé : la position et l'échelle d'import n'ont pas d'importance.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Manifest = require(script.Parent.Parent.Data.ModelKit)

local ModelKit = {}

export type Collider = { size: Vector3, y: number }
export type Options = {
	tint: Color3?, -- couleur du feuillage / du rideau pour les pièces teintées
	colliders: { Collider }?, -- collisions invisibles (le mesh, lui, ne bloque jamais)
	castShadow: boolean?,
	name: string?,
}

local missing: { [string]: boolean } = {}

local function kitFolder(): Instance?
	return ReplicatedStorage:FindFirstChild("ModelKit")
end

local function template(folder: Instance, model: string, slot: string): MeshPart?
	local found = folder:FindFirstChild(model .. "__" .. slot, true)
	if found and found:IsA("MeshPart") then
		return found
	end
	return nil
end

-- Vrai si toutes les pièces du modèle sont présentes dans le kit importé.
function ModelKit.has(model: string): boolean
	local slots = Manifest[model]
	local folder = kitFolder()
	if not slots or not folder then
		return false
	end
	for _, slot in slots do
		if not template(folder, model, slot.name) then
			if not missing[model] then
				missing[model] = true
				warn(("[ModelKit] pièce manquante : %s__%s (modèle ignoré, version en blocs utilisée)"):format(model, slot.name))
			end
			return false
		end
	end
	return true
end

local function tinted(base: Color3, tint: Color3?, mode: string?): Color3
	if not tint or not mode then
		return base
	end
	if mode == "light" then
		return tint:Lerp(Color3.new(1, 1, 1), 0.16)
	elseif mode == "dark" then
		return tint:Lerp(Color3.new(0, 0, 0), 0.1)
	end
	return tint
end

-- Pose un modèle du kit. `cf` = pied du modèle (origine), `scale` = échelle uniforme. Renvoie nil si le kit n'est pas disponible.
function ModelKit.spawn(parent: Instance, modelName: string, cf: CFrame, scale: number, options: Options?): Model?
	local slots = Manifest[modelName]
	if not slots or not ModelKit.has(modelName) then
		return nil
	end
	local folder = kitFolder() :: Instance
	local opts = options or {}
	local m = Instance.new("Model")
	m.Name = opts.name or modelName
	for _, slot in slots do
		local tpl = template(folder, modelName, slot.name) :: MeshPart
		local part = tpl:Clone()
		-- Taille voulue = taille du manifeste x échelle (quel que soit le facteur d'import du MeshPart).
		local k = tpl.Size.Magnitude / math.max(slot.size.Magnitude, 0.001)
		part.Size = tpl.Size * (scale / k)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = opts.castShadow ~= false
		part.Color = tinted(slot.color, opts.tint, slot.tint)
		part.Material = slot.material
		part.TextureID = ""
		part.RenderFidelity = Enum.RenderFidelity.Performance
		part.CollisionFidelity = Enum.CollisionFidelity.Box
		part.Name = slot.name
		part.CFrame = cf * CFrame.new(slot.center * scale)
		part.Parent = m
	end
	for _, c in opts.colliders or {} do
		local box = Instance.new("Part")
		box.Name = "Collider"
		box.Anchored = true
		box.Transparency = 1
		box.CanQuery = false
		box.CanTouch = false
		box.CastShadow = false
		box.Size = c.size
		box.CFrame = cf * CFrame.new(0, c.y, 0)
		box.Parent = m
	end
	m.Parent = parent
	return m
end

return ModelKit
