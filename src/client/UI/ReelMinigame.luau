--!strict
-- Ferrage et combat, en un seul bouton (clic, toucher, espace, A ou le gros bouton à l'écran).
--
-- 1. Touche : « Ça mord ! » et le bouton devient « RAMENER ! » pendant `biteWindow` secondes.
-- 2. Combat : maintenir = ramener le poisson (la distance monte, la tension aussi).
--    Quand le poisson tire (la jauge rougit, « RELÂCHE ! »), relâcher fait baisser la tension ;
--    maintenir la fait grimper : tension pleine = « glissade » (distance perdue, tension ramenée),
--    et la ligne ne casse qu'après plusieurs glissades. Distance pleine = prise.
--    Aide (params.assistOn) : remontée automatique lente et tension plus douce.
--    Première prise (`assisted`) : le poisson ne tire pas.
--
-- ReelMinigame.run(gui, params, callbacks?) -> boolean   (bloque jusqu'à la fin)
-- callbacks (tous facultatifs, pour les sons et la canne) : onHook(), onWarn(), onPull(), onCalm(),
-- onSlip(slips, maxSlips) quand la tension est pleine, onTension(tension: number, holding: boolean) à chaque image, onEnd(result: "caught" | "snap" | "lost" | "late").

local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Kit = require(script.Parent.Kit)
local c = Kit.colors

local ReelMinigame = {}

export type Callbacks = {
	onHook: (() -> ())?,
	onWarn: (() -> ())?,
	onPull: (() -> ())?,
	onCalm: (() -> ())?,
	onTension: ((tension: number, holding: boolean) -> ())?,
	-- À chaque image : distance 0..1 (1 = pris), tension 0..1, phase "calm" | "warn" | "pull". Pour un affichage alternatif (jauge verticale).
	onFrame: ((distance: number, tension: number, phase: string) -> ())?,
	onSlip: ((slips: number, maxSlips: number) -> ())?,
	onEnd: ((result: string) -> ())?,
}

local function lerpColor(t: number): Color3
	if t < 0.5 then
		return c.good:Lerp(c.gold, t * 2)
	end
	return c.gold:Lerp(c.bad, (t - 0.5) * 2)
end

function ReelMinigame.run(gui: ScreenGui, params: { [string]: any }, callbacks: Callbacks?): boolean
	local cb: Callbacks = callbacks or {}
	local rng = Random.new()

	-- Panneau du bas : indication, distance, tension.
	local root = Kit.frame(gui, {
		Name = "ReelMinigame",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -200),
		Size = UDim2.new(0.5, 0, 0, 110),
		BackgroundTransparency = 1,
	})
	Kit.new("UISizeConstraint", { MinSize = Vector2.new(260, 0), MaxSize = Vector2.new(560, 200), Parent = root })

	local hint = Kit.text(root, {
		Name = "Hint",
		Size = UDim2.new(1, 0, 0, 40),
		Font = Kit.fonts.title,
		TextSize = 30,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.3,
		Text = "Ça mord !",
		TextColor3 = c.gold,
	})
	local hintScale = Kit.new("UIScale", { Parent = hint }) :: UIScale

	local barsHolder = Kit.frame(root, {
		Name = "Bars",
		Position = UDim2.fromOffset(0, 46),
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundTransparency = 1,
		Visible = false,
	})
	Kit.text(barsHolder, { Size = UDim2.fromOffset(70, 22), Text = "Distance", TextSize = 14, Font = Kit.fonts.bold, TextColor3 = c.sand })
	local distTrack, _ = Kit.bar(barsHolder, {
		Position = UDim2.fromOffset(74, 3),
		Size = UDim2.new(1, -74, 0, 16),
	}, c.foam)
	local distFill = distTrack:FindFirstChild("Fill") :: Frame
	Kit.text(barsHolder, { Position = UDim2.fromOffset(0, 32), Size = UDim2.fromOffset(70, 22), Text = "Tension", TextSize = 14, Font = Kit.fonts.bold, TextColor3 = c.sand })
	local tensionTrack, _ = Kit.bar(barsHolder, {
		Position = UDim2.fromOffset(74, 35),
		Size = UDim2.new(1, -74, 0, 16),
	}, c.good)
	local tensionFill = tensionTrack:FindFirstChild("Fill") :: Frame
	local tensionStroke = Kit.stroke(tensionTrack, c.bad, 0, 1)

	-- Gros bouton, en bas à droite : tenu pour ramener.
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
		root:Destroy()
		if cb.onEnd then
			cb.onEnd(result)
		end
	end

	if not hooked then
		cleanup("late")
		return false
	end

	-- Phase 2 : combat.
	pulse:Cancel()
	button.Size = UDim2.fromOffset(120, 120)
	button.Text = "MAINTIENS"
	button.TextSize = 18
	-- Avec une jauge verticale branchée (onFrame), les barres horizontales sont masquées.
	barsHolder.Visible = cb.onFrame == nil
	hint.Text = "Maintiens pour ramener"
	hint.TextColor3 = c.sand
	pop()
	if cb.onHook then
		cb.onHook()
	end

	local assisted: boolean = params.assisted == true
	local distance: number = params.startDistance or 0.1
	local tension = 0
	local phase = "calm"
	local phaseLeft: number = rng:NextNumber(params.calmDuration[1], params.calmDuration[2])
	local sincePull = 0
	local slips = 0
	local assistOn: boolean = params.assistOn == true
	local elapsed = 0
	local result: string? = nil

	local function setPhase(name: string)
		phase = name
		if name == "calm" then
			phaseLeft = rng:NextNumber(params.calmDuration[1], params.calmDuration[2])
			hint.Text = "Maintiens pour ramener"
			hint.TextColor3 = c.sand
			button.BackgroundColor3 = c.coral
			if cb.onCalm then
				cb.onCalm()
			end
		elseif name == "warn" then
			phaseLeft = params.warnTime
			hint.Text = "Il va tirer !"
			hint.TextColor3 = c.gold
			pop()
			if cb.onWarn then
				cb.onWarn()
			end
		else
			phaseLeft = rng:NextNumber(params.pullDuration[1], params.pullDuration[2])
			sincePull = 0
			hint.Text = "RELÂCHE !"
			hint.TextColor3 = c.bad
			button.BackgroundColor3 = c.bad
			pop()
			if cb.onPull then
				cb.onPull()
			end
		end
	end

	local conn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		phaseLeft -= dt
		if phase == "pull" then
			sincePull += dt
		end
		if phaseLeft <= 0 then
			if phase == "calm" and not assisted then
				setPhase("warn")
			elseif phase == "warn" then
				setPhase("pull")
			elseif phase == "pull" then
				setPhase("calm")
			else
				phaseLeft = 1
			end
		end

		if holding then
			if phase == "pull" then
				distance -= params.pullSlip * dt
				if sincePull > params.reactionGrace then
					tension += params.pullRise * dt
				else
					tension += params.tensionRise * dt
				end
			else
				distance += params.reelPerSecond * dt
				tension += params.tensionRise * dt * (if assisted then 0.3 elseif assistOn then params.assistTensionFactor else 1)
			end
		else
			tension -= params.tensionFall * dt
			if phase == "pull" then
				distance -= params.pullSlip * dt
			elseif assistOn then
				distance += params.assistAutoReel * dt
			end
		end
		if assisted then
			tension = math.min(tension, 0.8)
		end
		tension = math.clamp(tension, 0, 1.05)
		distance = math.clamp(distance, 0, 1)

		distFill.Size = UDim2.new(distance, 0, 1, 0)
		tensionFill.Size = UDim2.new(math.min(tension, 1), 0, 1, 0)
		tensionFill.BackgroundColor3 = lerpColor(tension)
		-- Pendant un tir, le contour de la jauge clignote.
		tensionStroke.Thickness = if phase == "pull" then 3 else 0
		tensionStroke.Transparency = if phase == "pull" then 0.5 + 0.5 * math.sin(elapsed * 20) else 1
		if cb.onTension then
			cb.onTension(tension, holding)
		end
		if cb.onFrame then
			cb.onFrame(distance, math.min(tension, 1), phase)
		end

		if tension >= 1 and distance < 1 then
			-- Pas de casse brutale : le poisson gagne du terrain, la tension retombe.
			slips += 1
			if slips >= params.maxSlips then
				result = "snap"
			else
				distance = math.max(0, distance - params.slipDistance)
				tension = params.slipTension
				if cb.onSlip then
					cb.onSlip(slips, params.maxSlips)
				end
			end
		end
		if result ~= nil then
			-- déjà décidé (casse)
		elseif distance >= 1 then
			result = "caught"
		elseif distance <= 0 or elapsed >= params.duration then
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
