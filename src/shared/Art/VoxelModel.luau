--!strict
-- Construit un modèle voxel / low-poly à partir d'une liste de blocs.
-- Sert aux poissons, aux statues et aux silhouettes : le même plan donne tous ces usages.
-- Convention : le modèle regarde vers -Z (comme CFrame.LookVector), le haut est +Y.

export type Box = {
	name: string?,
	pos: Vector3, -- centre du bloc, à l'échelle 1
	size: Vector3,
	color: Color3,
	material: Enum.Material?,
	rot: Vector3?, -- rotation en degrés (X, Y, Z)
	shape: Enum.PartType?,
	glow: boolean?, -- bloc lumineux (Neon)
	transparency: number?,
}

local VoxelModel = {}

function VoxelModel.build(name: string, boxes: { Box }, scale: number?): Model
	local s = scale or 1
	local model = Instance.new("Model")
	model.Name = name
	for i, box in boxes do
		local p = Instance.new("Part")
		p.Name = box.name or `Voxel{i}`
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CastShadow = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Shape = box.shape or Enum.PartType.Block
		p.Size = box.size * s
		p.Color = box.color
		p.Material = if box.glow then Enum.Material.Neon else (box.material or Enum.Material.SmoothPlastic)
		p.Transparency = box.transparency or 0
		local r = box.rot or Vector3.zero
		p.CFrame = CFrame.new(box.pos * s) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
		p.Parent = model
		if i == 1 then
			model.PrimaryPart = p
		end
	end
	return model
end

-- Ajoute la même pièce des deux côtés (gauche / droite) en miroir sur X.
function VoxelModel.mirror(boxes: { Box }, box: Box)
	table.insert(boxes, box)
	local r = box.rot or Vector3.zero
	local copy = table.clone(box)
	copy.pos = Vector3.new(-box.pos.X, box.pos.Y, box.pos.Z)
	copy.rot = Vector3.new(r.X, -r.Y, -r.Z)
	table.insert(boxes, copy)
end

-- Rend tout le modèle d'une seule couleur, en transparence (ombre sous l'eau, silhouette).
function VoxelModel.silhouette(model: Model, color: Color3, transparency: number)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Color = color
			d.Material = Enum.Material.SmoothPlastic
			d.Transparency = transparency
			d.CastShadow = false
		end
	end
end

-- Règle la transparence de toutes les pièces (pour un fondu), en gardant les pièces déjà transparentes.
function VoxelModel.fade(model: Model, alpha: number)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			local base = (d:GetAttribute("BaseTransparency") :: number?) or d.Transparency
			d:SetAttribute("BaseTransparency", base)
			d.Transparency = base + (1 - base) * alpha
		end
	end
end

return VoxelModel
