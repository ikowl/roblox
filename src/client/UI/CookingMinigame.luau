--!strict
-- Mini-jeu de cuisine : pour chaque geste (Couper, Rouler...), un curseur va et vient sur une
-- barre ; on appuie (clic, doigt, espace, A) quand il passe dans la cible. Plus on est proche du
-- centre, meilleure est la note du geste (0 à 1). Sans appui avant le délai, le geste vaut 0.
--
-- CookingMinigame.run(gui, params) -> { number }   (une note par geste ; bloque jusqu'à la fin)

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CookingMinigame = {}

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

local function isPress(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
		or input.KeyCode == Enum.KeyCode.Space
		or input.KeyCode == Enum.KeyCode.ButtonA
end

local function playGesture(root: Frame, title: TextLabel, name: string, cfg: any, speed: number, rng: Random): number
	title.Text = `{name} !`
	local track = frame(root, {
		Name = "Track",
		Position = UDim2.new(0, 10, 0, 50),
		Size = UDim2.new(1, -20, 0, 30),
		BackgroundColor3 = Color3.fromRGB(70, 55, 45),
	})
	local center = rng:NextNumber(0.2, 0.8)
	frame(track, {
		Name = "Target",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(center, 0, 0, 0),
		Size = UDim2.new(cfg.targetWidth, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(90, 220, 120),
		BackgroundTransparency = 0.25,
	})
	local cursor = frame(track, {
		Name = "Cursor",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(0, 6, 1, 10),
		BackgroundColor3 = Color3.new(1, 1, 1),
	})

	local t, pos = 0, 0
	local pressed = false
	local conn = UserInputService.InputBegan:Connect(function(input)
		if isPress(input) then
			pressed = true
		end
	end)
	local step = RunService.RenderStepped:Connect(function(dt)
		t += dt
		-- Va-et-vient : 0 -> 1 -> 0, `speed` allers-retours par seconde.
		local phase = (t * speed) % 1
		pos = if phase < 0.5 then phase * 2 else 2 - phase * 2
		cursor.Position = UDim2.new(pos, 0, 0.5, 0)
	end)

	while not pressed and t < cfg.timeoutSeconds do
		task.wait()
	end
	step:Disconnect()
	conn:Disconnect()

	local score = 0
	if pressed then
		score = math.clamp(1 - math.abs(pos - center) / (cfg.targetWidth * 1.5), 0, 1)
	end
	title.Text = if score >= 0.85 then "Parfait !" elseif score >= 0.5 then "Bien" elseif score > 0 then "Bof..." else "Raté"
	task.wait(0.5)
	track:Destroy()
	return score
end

function CookingMinigame.run(gui: ScreenGui, params: any): { number }
	local root = frame(gui, {
		Name = "CookingMinigame",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.6, 0),
		Size = UDim2.new(0.6, 0, 0, 100),
		BackgroundColor3 = Color3.fromRGB(40, 30, 25),
		BackgroundTransparency = 0.1,
	})
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.new(0, 10, 0, 6)
	title.Size = UDim2.new(1, -20, 0, 36)
	title.Font = Enum.Font.GothamBold
	title.TextColor3 = Color3.new(1, 1, 1)
	title.TextScaled = true
	title.Text = params.recipeName
	title.Parent = root

	-- Petite pause : le clic qui a lancé la recette ne doit pas compter comme premier geste.
	task.wait(0.6)

	local rng = Random.new()
	local scores = {}
	local speed = params.gesture.cursorSpeed
	for _, gesture in params.gestures do
		table.insert(scores, playGesture(root, title, gesture, params.gesture, speed, rng))
		speed *= 1.15
	end
	root:Destroy()
	return scores
end

return CookingMinigame
