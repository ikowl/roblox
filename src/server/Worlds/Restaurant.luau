--!strict
-- Restaurant provisoire sur l'île de la Baie des débuts : plan de travail, comptoir de vente
-- et aquarium. Séparé de StarterBay pour que le décor de l'île puisse évoluer à part.
-- Si un modèle « Restaurant » existe déjà dans Workspace, on ne construit rien.
--
-- Contrat avec CookingService (tags CollectionService + ProximityPrompt) :
--   Kitchen (« Cuisiner »), SushiCounter (« Vendre les sushis »), AquariumTank (« Agrandir »)
-- Contrat avec RestaurantService et RestaurantController (service du soir) :
--   RestaurantSign (prompt « Ouvrir / fermer »), RestaurantSeat x6 (attribut Index, orientée vers la table),
--   RestaurantDoor (porte) et RestaurantSpawn (où apparaissent les clients, côté ponton)

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local Restaurant = {}

-- Emplacement libre sur l'île, à l'est du village : entre le séchoir (12, 11), la lanterne
-- (26, -6) et le début du ponton (x = 30). Ne pas le déplacer sans vérifier le décor de StarterBay.
local ORIGIN = Vector3.new(19.5, 0, 2.5)

-- Hauteur du sol de l'île sous le restaurant, mesurée sur le Terrain (le décor de l'île peut
-- changer sans que le restaurant ne s'enterre). Les hauteurs ci-dessous supposent un sol à y = 1 :
-- tout est donc décalé de (sol - 1), pour que le plancher soit à ras du sol.
local groundOffset = 0

local function measureGround(): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain }
	params.IgnoreWater = true
	-- Le point le plus haut de l'emprise (x 12 à 27, z -12 à 9) : le plancher ne s'enterre nulle part.
	-- Sol de l'île de départ (GROUND_Y = 2 dans StarterBay) + 0,05, comme la place du village : valeur de repli
	-- si le Terrain n'est pas encore généré ou si le rayon ne le touche pas (le test a montré un plancher enterré).
	local highest = 2.05
	for _, x in { 12, 19.5, 27 } do
		for _, z in { -12, -8, -4, 2.5, 9 } do
			local hit = Workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -120, 0), params)
			if hit and hit.Position.Y > highest then
				highest = hit.Position.Y
			end
		end
	end
	return highest
end

local function part(parent: Instance, props: { [string]: any }): Part
	if props.Position then
		props.Position += Vector3.new(0, groundOffset, 0)
	end
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		(p :: any)[key] = value
	end
	p.Parent = parent
	return p
end

local function station(p: BasePart, tag: string, action: string, object: string, key: Enum.KeyCode?)
	local pp = Instance.new("ProximityPrompt")
	if key then
		-- Deux prompts sur la même touche se cachent : le plus proche du joueur gagne. L'enseigne a
		-- sa propre touche pour ne pas être masquée par le comptoir ou le plan de travail voisins.
		pp.KeyboardKeyCode = key
		pp.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow
	end
	pp.ActionText = action
	pp.ObjectText = object
	pp.HoldDuration = 0
	pp.MaxActivationDistance = 10
	pp.RequiresLineOfSight = false
	pp.Parent = p
	CollectionService:AddTag(p, tag)
end

function Restaurant.start()
	if Workspace:FindFirstChild("Restaurant") then
		return
	end
	groundOffset = measureGround() - 1
	local model = Instance.new("Model")
	model.Name = "Restaurant"

	local wood = Color3.fromRGB(150, 110, 70)
	part(model, { Name = "Floor", Size = Vector3.new(15, 1, 13), Position = ORIGIN + Vector3.new(0, 0.5, 0), Color = wood, Material = Enum.Material.WoodPlanks })

	local kitchen = part(model, { Name = "Kitchen", Size = Vector3.new(6, 3, 3), Position = ORIGIN + Vector3.new(-3.5, 2.5, -1), Color = Color3.fromRGB(220, 220, 215), Material = Enum.Material.Marble })
	part(model, { Name = "CuttingBoard", Size = Vector3.new(2.5, 0.2, 1.6), Position = ORIGIN + Vector3.new(-3.5, 4.1, -1), Color = Color3.fromRGB(190, 150, 100), Material = Enum.Material.Wood })
	station(kitchen, "Kitchen", "Cuisiner", "Plan de travail")

	local counter = part(model, { Name = "SushiCounter", Size = Vector3.new(6, 3, 2), Position = ORIGIN + Vector3.new(4, 2.5, -3.5), Color = Color3.fromRGB(170, 40, 40), Material = Enum.Material.Wood })
	part(model, { Name = "Noren", Size = Vector3.new(6, 2, 0.2), Position = ORIGIN + Vector3.new(4, 7, -5), Color = Color3.fromRGB(30, 40, 90), Material = Enum.Material.Fabric })
	for _, dx in { 1, 7 } do
		part(model, { Name = "Pole", Size = Vector3.new(0.4, 7, 0.4), Position = ORIGIN + Vector3.new(dx, 4.5, -5), Color = Color3.fromRGB(60, 40, 25) })
	end
	station(counter, "SushiCounter", "Vendre les sushis", "Comptoir")

	-- Aquarium : une cuve de verre ; les poissons du joueur y sont affichés côté client.
	part(model, { Name = "TankBase", Size = Vector3.new(9, 1.5, 2), Position = ORIGIN + Vector3.new(0, 1.75, 5), Color = Color3.fromRGB(60, 45, 30), Material = Enum.Material.Wood })
	local tank = part(model, {
		Name = "AquariumTank",
		Size = Vector3.new(9, 5, 2),
		Position = ORIGIN + Vector3.new(0, 5, 5),
		Color = Color3.fromRGB(120, 200, 255),
		Material = Enum.Material.Glass,
		Transparency = 0.65,
		CanCollide = true,
	})
	station(tank, "AquariumTank", "Agrandir", "Aquarium")

	-- Terrasse au nord du restaurant : 3 tables, 6 chaises (RestaurantSeat, attribut Index 1 à 6).
	-- Le client (RestaurantController) y fait asseoir les clients ; le serveur ne connaît que leur nombre.
	local terraceZ = -8
	part(model, { Name = "Terrace", Size = Vector3.new(13, 1, 8), Position = Vector3.new(18.5, 0.5, terraceZ), Color = Color3.fromRGB(170, 125, 80), Material = Enum.Material.WoodPlanks })
	local seatIndex = 0
	for i, x in { 14.5, 18.5, 22.5 } do
		part(model, { Name = `Table{i}`, Size = Vector3.new(2, 0.3, 2), Position = Vector3.new(x, 2.2, terraceZ), Color = Color3.fromRGB(235, 225, 205), Material = Enum.Material.Wood })
		part(model, { Name = `TableLeg{i}`, Size = Vector3.new(0.5, 1.2, 0.5), Position = Vector3.new(x, 1.6, terraceZ), Color = Color3.fromRGB(80, 55, 35), Material = Enum.Material.Wood })
		for _, side in { -1, 1 } do
			local z = terraceZ + side * 2.2
			part(model, { Name = "Stool", Size = Vector3.new(1.1, 1, 1.1), Position = Vector3.new(x, 1.5, z), Color = Color3.fromRGB(160, 55, 45), Material = Enum.Material.Wood })
			-- Repère de chaise (invisible) : position d'assise, orienté vers la table.
			seatIndex += 1
			local seat = part(model, { Name = `Seat{seatIndex}`, Size = Vector3.new(1, 0.2, 1), Position = Vector3.new(x, 2.05, z), Transparency = 1, CanCollide = false, CanQuery = false })
			seat.CFrame = CFrame.lookAt(seat.Position, Vector3.new(x, seat.Position.Y, terraceZ))
			seat:SetAttribute("Index", seatIndex)
			CollectionService:AddTag(seat, "RestaurantSeat")
		end
	end

	-- Entrée côté ponton : les clients apparaissent à RestaurantSpawn, passent par RestaurantDoor.
	local door = part(model, { Name = "Door", Size = Vector3.new(1, 0.2, 1), Position = Vector3.new(25.8, 1.1, terraceZ), Transparency = 1, CanCollide = false, CanQuery = false })
	CollectionService:AddTag(door, "RestaurantDoor")
	local entrance = part(model, { Name = "Entrance", Size = Vector3.new(1, 0.2, 1), Position = Vector3.new(30.5, 1.1, terraceZ), Transparency = 1, CanCollide = false, CanQuery = false })
	CollectionService:AddTag(entrance, "RestaurantSpawn")

	-- Enseigne : un poteau avec un panneau, qui ouvre et ferme le service.
	part(model, { Name = "SignPost", Size = Vector3.new(0.5, 6, 0.5), Position = Vector3.new(25, 3.5, -4.5), Color = Color3.fromRGB(80, 55, 35), Material = Enum.Material.Wood })
	local sign = part(model, { Name = "Sign", Size = Vector3.new(3.4, 1.8, 0.3), Position = Vector3.new(25, 6.2, -4.5), Color = Color3.fromRGB(30, 40, 90), Material = Enum.Material.Wood })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.Parent = sign
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.TextColor3 = Color3.fromRGB(255, 235, 190)
	text.Text = "SUSHI"
	text.Parent = gui
	local signBack = gui:Clone()
	signBack.Face = Enum.NormalId.Back
	signBack.Parent = sign
	station(sign, "RestaurantSign", "Ouvrir / fermer", "Restaurant", Enum.KeyCode.F)

	model.Parent = Workspace
end

return Restaurant
