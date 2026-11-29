--!strict
-- Silhouette voxel d'un client du restaurant (client uniquement), aux couleurs de son type.
-- Origine du modèle : au sol, sous le centre du corps ; il regarde vers -Z (comme les poissons).
-- Provisoire : à remplacer par de vrais personnages quand l'art sera fait.

local Customers = require(script.Parent.Parent.Data.Customers)
local VoxelModel = require(script.Parent.VoxelModel)

local CustomerArt = {}

function CustomerArt.build(typeId: string): Model
	local look
	for _, c in Customers do
		if c.id == typeId then
			look = c
		end
	end
	look = look or Customers[1]
	local pants = Color3.fromRGB(55, 60, 80)
	local boxes: { VoxelModel.Box } = {
		{ name = "Torso", pos = Vector3.new(0, 3, 0), size = Vector3.new(2, 2, 1), color = look.shirt },
		{ name = "Head", pos = Vector3.new(0, 4.6, 0), size = Vector3.new(1.3, 1.3, 1.3), color = look.skin },
		{ name = "Hair", pos = Vector3.new(0, 5.15, 0.1), size = Vector3.new(1.4, 0.5, 1.4), color = look.hair },
		{ name = "Eye", pos = Vector3.new(-0.3, 4.7, -0.67), size = Vector3.new(0.2, 0.25, 0.1), color = Color3.fromRGB(25, 25, 30) },
		{ name = "Eye", pos = Vector3.new(0.3, 4.7, -0.67), size = Vector3.new(0.2, 0.25, 0.1), color = Color3.fromRGB(25, 25, 30) },
		{ name = "LegL", pos = Vector3.new(-0.5, 1, 0), size = Vector3.new(0.9, 2, 0.9), color = pants },
		{ name = "LegR", pos = Vector3.new(0.5, 1, 0), size = Vector3.new(0.9, 2, 0.9), color = pants },
		{ name = "ArmL", pos = Vector3.new(-1.4, 3, 0), size = Vector3.new(0.8, 1.9, 0.8), color = look.shirt },
		{ name = "ArmR", pos = Vector3.new(1.4, 3, 0), size = Vector3.new(0.8, 1.9, 0.8), color = look.shirt },
	}
	return VoxelModel.build(`Customer_{typeId}`, boxes)
end

return CustomerArt
