--!strict
-- Rocher et sirène (voxel, provisoire) au large, au nord-est du ponton.
-- Contrat avec SirenService : build() renvoie un modèle avec un ProximityPrompt « Offrir un plat ».
-- SirenService le place dans Workspace seulement pendant ses visites.

local VoxelModel = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Art.VoxelModel)

local Siren = {}

local POSITION = Vector3.new(38, 2.5, -15)

function Siren.build(): Model
	local rock = Color3.fromRGB(95, 100, 115)
	local skin = Color3.fromRGB(245, 205, 180)
	local scale = Color3.fromRGB(60, 210, 200)
	local hair = Color3.fromRGB(190, 90, 220)
	local boxes: { VoxelModel.Box } = {
		{ name = "Rock", pos = Vector3.new(0, 0.5, 0), size = Vector3.new(9, 3, 8), color = rock, material = Enum.Material.Slate },
		{ name = "Rock2", pos = Vector3.new(-1, 2, 0.5), size = Vector3.new(5, 2, 5), color = rock, material = Enum.Material.Slate },
		{ name = "Tail", pos = Vector3.new(1.2, 3.4, 0), size = Vector3.new(3.4, 1.2, 1.2), color = scale, glow = true },
		{ name = "Fin", pos = Vector3.new(3.4, 3.6, 0), size = Vector3.new(1.6, 2.2, 0.4), color = scale, glow = true },
		{ name = "Hips", pos = Vector3.new(-0.2, 3.8, 0), size = Vector3.new(1.8, 1.6, 1.4), color = scale },
		{ name = "Torso", pos = Vector3.new(-0.4, 5.2, 0), size = Vector3.new(1.6, 1.6, 1.2), color = skin },
		{ name = "Head", pos = Vector3.new(-0.4, 6.6, 0), size = Vector3.new(1.3, 1.3, 1.3), color = skin },
		{ name = "Hair", pos = Vector3.new(-0.4, 6.9, 0.3), size = Vector3.new(1.6, 1.5, 1.4), color = hair },
		{ name = "HairLong", pos = Vector3.new(-0.4, 5.6, 0.8), size = Vector3.new(1.4, 2.6, 0.5), color = hair },
		{ name = "Glow", pos = Vector3.new(-0.4, 8.2, 0), size = Vector3.new(0.8, 0.3, 0.8), color = Color3.fromRGB(150, 255, 250), glow = true },
	}
	local model = VoxelModel.build("Siren", boxes)
	for _, part in model:GetChildren() do
		(part :: BasePart).Anchored = true
	end

	local altar = model:FindFirstChild("Torso") :: BasePart
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Offrir un plat"
	prompt.ObjectText = "Sirène"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 16
	prompt.RequiresLineOfSight = false
	prompt.Parent = altar

	model:PivotTo(CFrame.lookAt(POSITION, Vector3.new(0, POSITION.Y, 0)))
	return model
end

return Siren
