--!strict
-- Ferrage et combat, en un seul geste : clic, toucher, espace, A ou le gros bouton à l'écran.
--
-- 1. Touche : « Ça mord ! » et le bouton devient « RAMENER ! » pendant `biteWindow` secondes.
-- 2. Combat : une barre verticale avec une zone verte qui bouge (le poisson).
--    Maintenir fait monter le curseur, relâcher le fait descendre : garde-le dans le vert.
--    Dans le vert, la prise se remplit ; hors du vert, elle se vide lentement. Prise pleine = gagné.
--    Aucune règle cachée : pas de tir à éviter, pas de casse. Première prise (`assisted`) : zone très large, rien ne se vide.
--
-- ReelMinigame.run(gui, params, callbacks?) -> boolean   (bloque jusqu'à la fin)
-- callbacks (tous facultatifs, pour les sons et la canne) : onHook(),
-- onTension(tension: number, holding: boolean) à chaque image (0,3 dans le vert, 0,8 en dehors, pour la pose de la canne),
-- onFrame(progress: number, inZone: boolean) à chaque image, onEnd(result: "caught" | "lost" | "late").

local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Kit = require(script.Parent.Kit)
local c = Kit.colors

local ReelMinigame = {}

export type Callbacks = {
	onHook: (() -> ())?,
	onTension: ((tension: number, holding: boolean) -> ())?,
	onFrame: ((progress: number, inZone: boolean) -> ())?,
	onEnd: ((result: string) -> ())?,
}

local BAR_HEIGHT = 300

function ReelMinigame.run(gui: ScreenGui, params: { [string]: any }, callbacks: Callbacks?): boolean
	local cb: Callbacks = callbacks or {}
	local rng = Random.new()

	-- Indication au-dessus de la barre.
	local hint = Kit.text(gui, {
		Name = "ReelHint",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -200),
		Size = UDim2.fromOffset(420, 40),
		Font = Kit.fonts.title,
		TextSize = 30,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.3,
		Text = "Ça mord !",
		TextColor3 = c.gold,
		ZIndex = 10,
	})
	local hintScale = Kit.new("UIScale", { Parent = hint }) :: UIScale

	-- Barre verticale (cachée tant que la touche n'est pas ferrée).
	local barRoot = Kit.frame(gui, {
		Name = "ReelBar",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 170, 0.45, 0),
		Size = UDim2.fromOffset(120, BAR_HEIGHT),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Visible = false,
	})
	local track = Kit.frame(barRoot, {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 60, 1, 0),
		BackgroundColor3 = Color3.fromRGB(30, 60, 90),
		ZIndex = 10,
	})
	Kit.corner(track, 24)
	Kit.stroke(track, Color3.fromRGB(10, 15, 25), 5, 0)
	track.ClipsDescendants = true
	local zone = Kit.frame(track, {
		Size = UDim2.fromScale(1, 0.3),
		BackgroundColor3 = c.good,
		BorderSizePixel = 0,
		ZIndex = 11,
	})
	Kit.gradient(zone, Color3.fromRGB(150, 255, 110), Color3.fromRGB(40, 190, 70))
	local zoneStroke = Kit.stroke(zone, Color3.new(1, 1, 1), 3, 0.1)
	local cursor = Kit.frame(barRoot, {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(78, 16),
		Position = UDim2.fromScale(0, 0.9),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 13,
	})
	Kit.corner(cursor, 8)
	Kit.stroke(cursor, Color3.fromRGB(10, 15, 25), 3, 0)
	-- Prise : barre fine à droite, se remplit de bas en haut.
	local catchTrack = Kit.frame(barRoot, {
		Position = UDim2.fromOffset(88, 20),
		Size = UDim2.new(0, 18, 1, -40),
		BackgroundColor3 = Color3.fromRGB(30, 60, 90),
		ZIndex = 10,
	})
	Kit.corner(catchTrack, 9)
	Kit.stroke(catchTrack, Color3.fromRGB(10, 15, 25), 3, 0)
	catchTrack.ClipsDescendants = true
	local catchFill = Kit.frame(catchTrack, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.3),
		BackgroundColor3 = c.gold,
		BorderSizePixel = 0,
		ZIndex = 11,
	})

	-- Gros bouton : tenu pour faire monter le curseur.
	local button = Kit.button(gui, {
		Name = "ReelButton",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(120, 120),
		ZIndex = 10, -- sous les fenêtres de menu (ZIndex 20 et plus)
		TextWrapped = false,
		BackgroundColor3 = c.coral,
		Text = "RAMENER",
		TextSize = 22,
	})
	local gloss = button:FindFirstChild("Gloss")
	if gloss then
		gloss:Destroy()
	end
	local corner = button:FindFirstChildOfClass("UICorner")
	if corner then
		corner.CornerRadius = UDim.new(0.5, 0)
	end
	local pulse = TweenService:Create(button, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromOffset(136, 136) })
	pulse:Play()

	-- Entrées : clic / toucher / espace / A n'importe où, ou le bouton lui-même.
	local holding = false
	local pressedOnce = false
	local function isReelInput(input: InputObject): boolean
		return input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
	end
	local function press()
		holding = true
		pressedOnce = true
	end
	local connections: { RBXScriptConnection } = {}
	table.insert(connections, UserInputService.InputBegan:Connect(function(input, processed)
		if isReelInput(input) and not processed then
			press()
		end
	end))
	-- Espace / A : on avale la touche pour que le personnage ne saute pas.
	ContextActionService:BindActionAtPriority("ReelHold", function(_, state)
		if state == Enum.UserInputState.Begin then
			press()
		elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
			holding = false
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	table.insert(connections, button.InputBegan:Connect(function(input)
		if isReelInput(input) then
			press()
		end
	end))
	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if isReelInput(input) then
			holding = false
		end
	end))

	local function pop()
		hintScale.Scale = 1.35
		TweenService:Create(hintScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end
	pop()

	-- Phase 1 : attendre l'appui (fenêtre de touche).
	local biteWindow: number = params.biteWindow or 3
	local waited = 0
	local hooked = false
	while waited < biteWindow do
		local dt = task.wait()
		waited += dt
		if pressedOnce then
			hooked = true
			break
		end
	end

	local function cleanup(result: string)
		for _, conn in connections do
			conn:Disconnect()
		end
		ContextActionService:UnbindAction("ReelHold")
		pulse:Cancel()
		button:Destroy()
		hint:Destroy()
		barRoot:Destroy()
		if cb.onEnd then
			cb.onEnd(result)
		end
	end

	if not hooked then
		cleanup("late")
		return false
	end

	-- Phase 2 : garder le curseur dans la zone verte.
	pulse:Cancel()
	button.Size = UDim2.fromOffset(120, 120)
	button.Text = "MAINTIENS"
	button.TextSize = 18
	barRoot.Visible = true
	hint.Text = "Reste dans le vert !"
	hint.TextColor3 = c.sand
	pop()
	if cb.onHook then
		cb.onHook()
	end

	local assisted: boolean = params.assisted == true
	local assistOn: boolean = params.assistOn == true
	local size: number = math.clamp(params.zoneSize * (if assisted then params.assistedZoneFactor elseif assistOn then params.assistZoneFactor else 1), 0.1, 0.8)
	local zoneSpeed: number = params.zoneSpeed * (if assisted then 0.6 else 1)
	local drain: number = if assisted then 0 else params.drainRate * (if assistOn then params.assistDrainFactor else 1)
	zone.Size = UDim2.fromScale(1, size)

	local cursorPos = 0.15 -- 0 = bas, 1 = haut
	local cursorVel = 0
	local zoneCenter = 0.5
	local zoneTarget = rng:NextNumber(size / 2, 1 - size / 2)
	local zonePause = 0
	local progress: number = params.startProgress
	local elapsed = 0
	local result: string? = nil

	zone.Position = UDim2.fromScale(0, 1 - (zoneCenter + size / 2))

	local conn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt

		-- Le poisson : la zone glisse vers une cible, fait une pause, repart.
		if zonePause > 0 then
			zonePause -= dt
		else
			local diff = zoneTarget - zoneCenter
			local step = zoneSpeed * dt
			if math.abs(diff) <= step then
				zoneCenter = zoneTarget
				zoneTarget = rng:NextNumber(size / 2, 1 - size / 2)
				zonePause = rng:NextNumber(params.pauseMin, params.pauseMax)
			else
				zoneCenter += math.sign(diff) * step
			end
		end

		-- Le curseur : monte en maintenant, descend en relâchant (avec un peu d'inertie).
		local targetVel = if holding then params.cursorRise else -params.cursorFall
		cursorVel += (targetVel - cursorVel) * math.min(1, 10 * dt)
		cursorPos = math.clamp(cursorPos + cursorVel * dt, 0, 1)

		local inZone = math.abs(cursorPos - zoneCenter) <= size / 2
		if inZone then
			progress += params.fillRate * dt
		else
			progress -= drain * dt
		end
		progress = math.clamp(progress, 0, 1)

		zone.Position = UDim2.fromScale(0, 1 - (zoneCenter + size / 2))
		cursor.Position = UDim2.fromScale(0, 1 - cursorPos)
		catchFill.Size = UDim2.fromScale(1, progress)
		catchFill.BackgroundColor3 = c.gold:Lerp(c.good, progress)
		zoneStroke.Thickness = if inZone then 5 else 3
		hint.Text = if inZone then "Parfait, continue !" else (if cursorPos < zoneCenter then "Maintiens pour monter" else "Relâche pour descendre")
		hint.TextColor3 = if inZone then c.good else c.sand

		if cb.onTension then
			cb.onTension(if inZone then 0.3 else 0.8, holding)
		end
		if cb.onFrame then
			cb.onFrame(progress, inZone)
		end

		if progress >= 1 then
			result = "caught"
		elseif elapsed >= params.duration or (progress <= 0 and elapsed > 2) then
			result = "lost"
		end
	end)

	while result == nil do
		task.wait()
	end
	conn:Disconnect()
	local outcome: string = result :: string
	cleanup(outcome)
	return outcome == "caught"
end

return ReelMinigame
