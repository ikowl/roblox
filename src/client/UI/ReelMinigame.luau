--!strict
-- Mini-jeu de ferrage : maintenir clic / doigt / espace pour faire monter la zone verte
-- vers la droite, relâcher pour la laisser redescendre. Tant que le poisson est dans la zone,
-- la jauge monte ; sinon elle baisse. Une zone posée au bord sans rien faire ne compte pas. Jauge pleine = prise, jauge vide ou temps écoulé = raté.
--
-- ReelMinigame.run(gui, params) -> boolean   (bloque jusqu'à la fin)

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ReelMinigame = {}

local function frame(parent: Instance, props: { [string]: any }): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	for key, value in props do
		(f :: any)[key] = value
	end
	f.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = f
	return f
end

function ReelMinigame.run(gui: ScreenGui, params: { [string]: any }): boolean
	local root = frame(gui, {
		Name = "ReelMinigame",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -100),
		Size = UDim2.new(0.6, 0, 0, 60),
		BackgroundColor3 = Color3.fromRGB(20, 30, 45),
		BackgroundTransparency = 0.2,
	})
	local track = frame(root, {
		Name = "Track",
		Position = UDim2.new(0, 8, 0, 8),
		Size = UDim2.new(1, -16, 0, 26),
		BackgroundColor3 = Color3.fromRGB(40, 70, 100),
	})
	local zone = frame(track, {
		Name = "Zone",
		Size = UDim2.new(params.zoneWidth, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(90, 220, 120),
		BackgroundTransparency = 0.35,
	})
	local fish = frame(track, {
		Name = "Fish",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 10, 1, 6),
		BackgroundColor3 = Color3.fromRGB(255, 200, 60),
	})
	local barBack = frame(root, {
		Name = "Progress",
		Position = UDim2.new(0, 8, 0, 40),
		Size = UDim2.new(1, -16, 0, 12),
		BackgroundColor3 = Color3.fromRGB(60, 60, 70),
	})
	local bar = frame(barBack, {
		Name = "Fill",
		Size = UDim2.new(params.startProgress, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	})

	local holding = false
	local function isReelInput(input: InputObject): boolean
		return input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
			or input.KeyCode == Enum.KeyCode.Space
			or input.KeyCode == Enum.KeyCode.ButtonA
	end
	local began = UserInputService.InputBegan:Connect(function(input)
		if isReelInput(input) then
			holding = true
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input)
		if isReelInput(input) then
			holding = false
		end
	end)

	local zoneWidth: number = params.zoneWidth
	local zonePos, zoneVel = (1 - zoneWidth) / 2, 0
	local fishPos, fishTarget, retargetIn = 0.5, 0.5, 0
	local progress: number = params.startProgress
	local elapsed = 0
	local rng = Random.new()
	local result: boolean? = nil

	local conn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt

		-- Le poisson choisit régulièrement une nouvelle cible.
		retargetIn -= dt
		if retargetIn <= 0 then
			fishTarget = rng:NextNumber(0.05, 0.95)
			retargetIn = rng:NextNumber(0.5, 1.3) / params.fishSpeed
		end
		fishPos += (fishTarget - fishPos) * math.min(1, dt * 2.5 * params.fishSpeed)

		-- La zone accélère quand on maintient, redescend sinon, et s'arrête aux bords.
		zoneVel += (if holding then 1 else -1) * params.acceleration * dt
		zonePos += zoneVel * dt
		if zonePos < 0 then
			zonePos, zoneVel = 0, 0
		elseif zonePos > 1 - zoneWidth then
			zonePos, zoneVel = 1 - zoneWidth, 0
		end

		-- Une zone posée au bord gauche sans qu'on maintienne ne compte pas : sinon un joueur
		-- inactif gagnerait chaque fois que le poisson passe par là.
		local resting = zonePos <= 0 and not holding
		local inside = not resting and fishPos >= zonePos and fishPos <= zonePos + zoneWidth
		progress += (if inside then params.gainPerSecond else -params.lossPerSecond) * dt
		progress = math.clamp(progress, 0, 1)

		zone.Position = UDim2.new(zonePos, 0, 0, 0)
		zone.BackgroundColor3 = if inside then Color3.fromRGB(90, 220, 120) else Color3.fromRGB(220, 120, 90)
		fish.Position = UDim2.new(fishPos, 0, 0.5, 0)
		bar.Size = UDim2.new(progress, 0, 1, 0)

		if progress >= 1 then
			result = true
		elseif progress <= 0 or elapsed >= params.duration then
			result = false
		end
	end)

	while result == nil do
		task.wait()
	end
	conn:Disconnect()
	began:Disconnect()
	ended:Disconnect()
	root:Destroy()
	return result :: boolean
end

return ReelMinigame
