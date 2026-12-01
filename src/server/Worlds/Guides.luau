--!strict
-- PNJ de la baie (données : Data/Npcs.luau). Construits au démarrage par TutorialService.
--
-- Chaque PNJ est un Model tagué « Npc », attribut NpcId, avec un ProximityPrompt « Parler » (touche F).
-- Pour un PNJ fait main : placer un Model « Npc_<id> » dans Workspace (il est utilisé tel quel, il
-- suffit qu'il ait une partie principale) ou dans ReplicatedStorage.Assets.Npcs.<id> (il est posé à sa place).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Npcs = require(ReplicatedStorage:WaitForChild("Shared").Data.Npcs)

local Guides = {}

local IDLE_ANIMATION = "rbxassetid://507766666" -- animation d'attente R15 fournie par Roblox

local folder: Folder

local function anchorCFrame(anchor: string): CFrame?
	if anchor == "Spawn" then
		for _, d in Workspace:GetDescendants() do
			if d:IsA("SpawnLocation") then
				return d.CFrame
			end
		end
		return nil
	end
	local tagged = CollectionService:GetTagged(anchor)[1]
	if tagged and tagged:IsA("BasePart") then
		return tagged.CFrame
	elseif tagged and tagged:IsA("Model") then
		return tagged:GetPivot()
	end
	return nil
end

local function groundY(position: Vector3): number?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { folder }
	-- On part de 4 studs au-dessus du point (pas plus haut : le toit du marchand serait touché en premier).
	local hit = Workspace:Raycast(position + Vector3.new(0, 4, 0), Vector3.new(0, -40, 0), params)
	return hit and hit.Position.Y
end

-- Personnage R15 aux couleurs du PNJ ; bonhomme en blocs si Roblox refuse (hors ligne, etc.).
local function buildBody(npc: Npcs.Npc): Model
	local desc = Instance.new("HumanoidDescription")
	desc.HeadColor = npc.skin
	desc.LeftArmColor = npc.skin
	desc.RightArmColor = npc.skin
	desc.TorsoColor = npc.shirt
	desc.LeftLegColor = npc.pants
	desc.RightLegColor = npc.pants
	local ok, result = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if ok and result then
		return result
	end

	local model = Instance.new("Model")
	local function block(name: string, size: Vector3, offset: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = CFrame.new(offset)
		p.Color = color
		p.Anchored = true
		p.Parent = model
		return p
	end
	local root = block("HumanoidRootPart", Vector3.new(2, 2, 1), Vector3.new(0, 3, 0), npc.shirt)
	root.Transparency = 1
	block("Torso", Vector3.new(2, 2, 1), Vector3.new(0, 3, 0), npc.shirt)
	block("Head", Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, 4.6, 0), npc.skin)
	block("LeftLeg", Vector3.new(1, 2, 1), Vector3.new(-0.5, 1, 0), npc.pants)
	block("RightLeg", Vector3.new(1, 2, 1), Vector3.new(0.5, 1, 0), npc.pants)
	block("LeftArm", Vector3.new(1, 2, 1), Vector3.new(-1.5, 3, 0), npc.skin)
	block("RightArm", Vector3.new(1, 2, 1), Vector3.new(1.5, 3, 0), npc.skin)
	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = model
	model.PrimaryPart = root
	return model
end

local tagCount = 0

local function nameTag(npc: Npcs.Npc, adornee: BasePart)
	tagCount += 1
	local tag = Instance.new("BillboardGui")
	tag.Name = "NameTag"
	tag.Size = UDim2.new(0, 170, 0, 46)
	-- Hauteur alternée d'un PNJ à l'autre (et portée plus courte) : deux PNJ voisins ne superposent pas leurs étiquettes.
	tag.StudsOffsetWorldSpace = Vector3.new(0, 2.2 + (tagCount % 3) * 1.7, 0)
	tag.MaxDistance = 38
	tag.AlwaysOnTop = false
	tag.Adornee = adornee
	tag.Parent = adornee
	local function line(text: string, y: number, h: number, color: Color3, font: Enum.Font)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, 0, 0, h)
		l.Position = UDim2.new(0, 0, 0, y)
		l.Text = text
		l.TextScaled = true
		l.Font = font
		l.TextColor3 = color
		l.TextStrokeTransparency = 0.4
		l.Parent = tag
	end
	line(npc.name, 0, 26, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
	line(npc.title, 26, 20, Color3.fromRGB(255, 215, 120), Enum.Font.GothamMedium)
end

local function setup(npc: Npcs.Npc, model: Model)
	model.Name = `Npc_{npc.id}`
	local root = (model.PrimaryPart or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildWhichIsA("BasePart")) :: BasePart?
	if not root then
		warn(`[Guides] PNJ {npc.id} sans partie`)
		return
	end
	local humanoid = model:FindFirstChildWhichIsA("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end
	root.Anchored = true
	-- Corps sans collision : on ne peut ni monter sur le PNJ ni rester coincé dedans (le prompt et les tags suffisent).
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanTouch = false
		end
	end

	local head = model:FindFirstChild("Head")
	nameTag(npc, if head and head:IsA("BasePart") then head else root)

	local pp = Instance.new("ProximityPrompt")
	pp.Name = "TalkPrompt"
	pp.ActionText = "Parler"
	pp.ObjectText = npc.name
	pp.KeyboardKeyCode = Enum.KeyCode.F
	pp.GamepadKeyCode = Enum.KeyCode.ButtonY
	pp.HoldDuration = 0
	pp.MaxActivationDistance = 10
	pp.RequiresLineOfSight = false
	pp.Parent = root

	model:SetAttribute("NpcId", npc.id)
	CollectionService:AddTag(model, "Npc")

	-- Animation d'attente (sans importance si elle ne charge pas).
	local animator = humanoid and humanoid:FindFirstChildWhichIsA("Animator")
	if animator then
		task.spawn(function()
			local anim = Instance.new("Animation")
			anim.AnimationId = IDLE_ANIMATION
			local ok, track = pcall(function()
				return animator:LoadAnimation(anim)
			end)
			if ok and track then
				track.Looped = true
				track:Play()
			end
		end)
	end
end

local function place(npc: Npcs.Npc, model: Model)
	local anchor = anchorCFrame(npc.anchor)
	if not anchor then
		warn(`[Guides] ancre {npc.anchor} introuvable pour {npc.id}`)
		model:Destroy()
		return
	end
	local position = anchor:PointToWorldSpace(npc.offset)
	local lookAt = anchor:PointToWorldSpace(npc.lookAt)
	model:PivotTo(CFrame.lookAt(position, Vector3.new(lookAt.X, position.Y, lookAt.Z)))
	model.Parent = folder
	-- Pose les pieds au sol.
	local y = groundY(position)
	if y then
		local box, size = model:GetBoundingBox()
		local bottom = box.Position.Y - size.Y / 2
		model:PivotTo(model:GetPivot() + Vector3.new(0, y - bottom, 0))
	end
end

function Guides.start()
	folder = Instance.new("Folder")
	folder.Name = "Npcs"
	folder.Parent = Workspace

	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local custom = assets and assets:FindFirstChild("Npcs")
	for _, npc in Npcs do
		local existing = Workspace:FindFirstChild(`Npc_{npc.id}`)
		if existing and existing:IsA("Model") then
			setup(npc, existing)
			continue
		end
		local template = custom and custom:FindFirstChild(npc.id)
		local model = if template and template:IsA("Model") then template:Clone() else buildBody(npc)
		setup(npc, model)
		place(npc, model)
	end
end

return Guides
