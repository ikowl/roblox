--!strict
-- Grande île d'Abysses : terrain, place centrale, végétation et les 14 terrains personnels.
-- Elle est construite à l'écart de la Baie des débuts (Data/Plots : island.center) pour ne pas casser
-- le tutoriel et les points de pêche actuels. On y va par le prompt « Embarquer » posé sur le sable
-- de la Baie, et dans Studio par le spawn si Plots.spawnOnNewIsland est vrai.
-- Si un modèle « Island » existe déjà dans Workspace, on ne construit rien.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Plots = require(ReplicatedStorage:WaitForChild("Shared").Data.Plots)
local Plot = require(script.Parent.Plot)
local Props = require(script.Parent.Props)

local Island = {}

local PAVING = Color3.fromRGB(226, 220, 206)
local PAVING_EDGE = Color3.fromRGB(200, 194, 180)

-- Le Terrain de Roblox aligne les surfaces sur des voxels de 4 studs, avec un décalage : mesuré sur
-- Studio, un cylindre de 8 studs d'épaisseur dont le sommet demandé est entre -3 et 0 donne une
-- surface à y = 2 (= groundY), et un sommet demandé à -4 donne une surface à y = -2 (sous l'eau).
-- On garde donc des cylindres de 8 studs : jamais d'épaisseur de 3 ou 12 (surface fausse, herbe absente).
local function buildTerrain()
	local terrain = Workspace.Terrain
	local c = Plots.island.center
	local waterY = Plots.island.waterLevel
	local sea = Plots.island.seaSize
	local r = Plots.island.radius
	terrain:FillBlock(CFrame.new(c + Vector3.new(0, waterY - 10, 0)), Vector3.new(sea, 20, sea), Enum.Material.Water)
	terrain:FillBlock(CFrame.new(c + Vector3.new(0, -24, 0)), Vector3.new(sea, 8, sea), Enum.Material.Sand)
	-- Haut-fond (surface -2, sous l'eau), plage et pelouse (surface 2).
	terrain:FillCylinder(CFrame.new(c + Vector3.new(0, -8, 0)), 8, r + 24, Enum.Material.Sand)
	terrain:FillCylinder(CFrame.new(c + Vector3.new(0, -5, 0)), 8, r, Enum.Material.Sand)
	terrain:FillCylinder(CFrame.new(c + Vector3.new(0, -5, 0)), 8, r - 14, Enum.Material.Grass)
	-- Relief : collines douces (sommet à 3 à 8 studs au-dessus du sol), loin des terrains et de la place ;
	-- rochers et dunes au rivage. Tirage fixe : le décor est identique à chaque lancement.
	local rng = Random.new(11)
	local ground = Plots.island.groundY
	for _ = 1, 9 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(50, 100)
		local size = rng:NextNumber(12, 20)
		local rise = rng:NextNumber(3, 8)
		terrain:FillBall(c + Vector3.new(math.cos(angle) * dist, ground + rise - size, math.sin(angle) * dist), size, Enum.Material.Grass)
	end
	for _ = 1, 40 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r - 4, r + 10)
		terrain:FillBall(c + Vector3.new(math.cos(angle) * dist, rng:NextNumber(-3, 0), math.sin(angle) * dist), rng:NextNumber(3, 5.5), if rng:NextNumber() < 0.5 then Enum.Material.Rock else Enum.Material.Sand)
	end
end

local function buildPlaza(model: Model)
	local c = Plots.island.center + Vector3.new(0, Plots.island.groundY, 0)
	local plaza = Instance.new("Model")
	plaza.Name = "Plaza"
	plaza.Parent = model
	-- Grande place pavée, avec un liseré plus sombre.
	local edge = Props.part(plaza, { Name = "PlazaEdge", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 62, 62), CFrame = CFrame.new(c + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = PAVING_EDGE, Material = Enum.Material.Cobblestone })
	edge.Name = "PlazaEdge"
	Props.part(plaza, { Name = "PlazaFloor", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 56, 56), CFrame = CFrame.new(c + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = PAVING, Material = Enum.Material.Cobblestone })
	-- Fontaine centrale provisoire.
	Props.part(plaza, { Name = "FountainBasin", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2, 14, 14), CFrame = CFrame.new(c + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(190, 184, 170), Material = Enum.Material.Slate })
	Props.part(plaza, { Name = "FountainWater", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 12, 12), CFrame = CFrame.new(c + Vector3.new(0, 2.25, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(80, 200, 230), Material = Enum.Material.Glass, Transparency = 0.35, CanCollide = false })
	Props.part(plaza, { Name = "FountainSpire", Size = Vector3.new(2, 7, 2), Position = c + Vector3.new(0, 5, 0), Color = Color3.fromRGB(200, 195, 182), Material = Enum.Material.Slate })
	-- Lanternes autour de la place.
	for i = 1, 8 do
		local a = i / 8 * math.pi * 2
		Props.lantern(plaza, c + Vector3.new(math.cos(a) * 27, 0.4, math.sin(a) * 27))
	end
	-- Spawn (désactivé tant que Plots.spawnOnNewIsland est faux).
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "IslandSpawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Position = c + Vector3.new(0, 0.8, 18)
	spawn.Color = PAVING
	spawn.Material = Enum.Material.Cobblestone
	spawn.Enabled = Plots.spawnOnNewIsland
	spawn.Parent = plaza
end

local function buildVegetation(model: Model)
	local folder = Instance.new("Model")
	folder.Name = "Vegetation"
	folder.Parent = model
	local c = Plots.island.center
	local rng = Random.new(23)
	local r = Plots.island.radius
	-- Palmiers sur la plage, jamais devant un ponton (les terrains sont sur l'arc).
	for _ = 1, 70 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r - 22, r - 8)
		local base = c + Vector3.new(math.cos(angle) * dist, Plots.island.groundY - 0.4, math.sin(angle) * dist)
		local nearPlot = false
		for slot = 1, Plots.slotCount do
			if (Plots.slotCFrame(slot).Position - base).Magnitude < 48 then
				nearPlot = true
				break
			end
		end
		if not nearPlot then
			Props.palm(folder, base, rng:NextNumber(11, 16), Vector3.new(math.cos(angle) * 2, 0, math.sin(angle) * 2))
		end
	end
	-- Grands arbres et lanternes dans l'intérieur de l'île.
	for _ = 1, 18 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(50, 105)
		Props.greatTree(folder, c + Vector3.new(math.cos(angle) * dist, Plots.island.groundY - 0.4, math.sin(angle) * dist), rng:NextNumber(14, 22))
	end
end

-- Prompt « Embarquer » sur la plage de la Baie des débuts : transporte vers la place de la grande île.
local function buildTravelPoint()
	local anchor = Props.part(Workspace, {
		Name = "BoardingPoint",
		Size = Vector3.new(6, 1, 6),
		Position = Vector3.new(-8, 2.6, -20),
		Color = Color3.fromRGB(80, 200, 255),
		Material = Enum.Material.Neon,
		Transparency = 0.4,
		CanCollide = false,
	})
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Embarquer"
	prompt.ObjectText = "Grande île"
	prompt.HoldDuration = 0.5
	prompt.MaxActivationDistance = 8
	prompt.Parent = anchor
	local destination = Plots.island.center + Vector3.new(0, Plots.island.groundY + 4, 12)
	prompt.Triggered:Connect(function(player)
		local character = player.Character
		if character then
			character:PivotTo(CFrame.new(destination))
		end
	end)
	CollectionService:AddTag(anchor, "BoardingPoint")
end

function Island.start()
	if Workspace:FindFirstChild("Island") then
		return
	end
	buildTerrain()
	local model = Instance.new("Model")
	model.Name = "Island"
	buildPlaza(model)
	buildVegetation(model)
	local plots = Instance.new("Folder")
	plots.Name = "Plots"
	plots.Parent = model
	for slot = 1, Plots.slotCount do
		Plot.build(plots, slot)
	end
	model.Parent = Workspace
	buildTravelPoint()
end

return Island
