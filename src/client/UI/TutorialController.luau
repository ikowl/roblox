--!strict
-- Tutoriel, côté client : suivi d'objectif, flèche qui montre la cible dans le monde, dialogues des PNJ.
-- Le serveur (TutorialService) décide des étapes et de la récompense ; ici on affiche et on demande.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Tutorial = require(Shared.Data.Tutorial)
local Npcs = require(Shared.Data.Npcs)
local Remotes = require(Shared.Net.Remotes)

local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Dialog = require(script.Parent.Dialog)
local Menus = require(script.Parent.Menus)
local Fx = require(script.Parent.Fx)

local c = Kit.colors

local TutorialController = {}

local npcById: { [string]: Npcs.Npc } = {}
for _, npc in Npcs do
	npcById[npc.id] = npc
end
local stepIndex: { [string]: number } = {}
for i, step in Tutorial.steps do
	stepIndex[step.id] = i
end

local gui: ScreenGui
local getData: () -> any
local tracker: Frame
local trackerStep: TextLabel
local trackerText: TextLabel
local setTrackerBar: (number) -> ()
local skipButton: TextButton
local arrow: BillboardGui
local arrowDistance: TextLabel
local arrowGlyph: TextLabel

local currentId: string? = nil
local skipArmedUntil = 0
local skipped = false

local function currentStep(): Tutorial.Step?
	local data = getData()
	local i = data and stepIndex[data.tutorialStep]
	return if i then Tutorial.steps[i] else nil
end

---------------------------------------------------------------- flèche dans le monde

local function targetPart(target: string): BasePart?
	local kind, name = string.match(target, "^(%a+):(.+)$")
	if not name then
		return nil
	end
	if kind == "npc" then
		for _, model in CollectionService:GetTagged("Npc") do
			if model:GetAttribute("NpcId") == name and model:IsA("Model") then
				local head = model:FindFirstChild("Head")
				return if head and head:IsA("BasePart") then head else model.PrimaryPart
			end
		end
	elseif kind == "tag" then
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local best: BasePart? = nil
		local bestDistance = math.huge
		for _, inst in CollectionService:GetTagged(name) do
			local part = if inst:IsA("BasePart") then inst elseif inst:IsA("Model") then inst.PrimaryPart else nil
			if part then
				local d = if root then (part.Position - root.Position).Magnitude else 0
				if d < bestDistance then
					bestDistance = d
					best = part
				end
			end
		end
		return best
	end
	return nil
end

local function buildArrow()
	arrow = Kit.new("BillboardGui", {
		Name = "TutorialArrow",
		Size = UDim2.fromOffset(90, 100),
		StudsOffsetWorldSpace = Vector3.new(0, 4.5, 0),
		AlwaysOnTop = true,
		MaxDistance = math.huge,
		Enabled = false,
		ResetOnSpawn = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	}) :: BillboardGui
	arrowGlyph = Kit.text(arrow, {
		Size = UDim2.new(1, 0, 0, 60),
		Text = "▼",
		TextSize = 54,
		Font = Kit.fonts.title,
		TextColor3 = c.gold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0,
		TextWrapped = false,
	})
	arrowDistance = Kit.text(arrow, {
		Position = UDim2.fromOffset(0, 62),
		Size = UDim2.new(1, 0, 0, 24),
		TextSize = 20,
		Font = Kit.fonts.title,
		TextColor3 = c.sand,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0,
		TextWrapped = false,
	})
	task.spawn(function()
		while arrow.Parent do
			TweenService:Create(arrowGlyph, TweenInfo.new(0.45, Enum.EasingStyle.Sine), { Position = UDim2.fromOffset(0, 8) }):Play()
			task.wait(0.45)
			TweenService:Create(arrowGlyph, TweenInfo.new(0.45, Enum.EasingStyle.Sine), { Position = UDim2.fromOffset(0, 0) }):Play()
			task.wait(0.45)
		end
	end)
end

local function updateArrow()
	local step = currentStep()
	if not step or string.sub(step.target, 1, 5) == "menu:" or Dialog.isOpen() then
		arrow.Enabled = false
		return
	end
	local part = targetPart(step.target)
	if not part then
		arrow.Enabled = false
		return
	end
	arrow.Adornee = part
	arrow.Enabled = true
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		local d = (part.Position - root.Position).Magnitude
		arrowDistance.Text = `{math.floor(d)} m`
		arrow.Enabled = d > 6 -- sur place, plus besoin de la flèche
	end
end

---------------------------------------------------------------- suivi d'objectif

local function buildTracker()
	tracker = Kit.frame(gui, {
		Name = "TutorialTracker",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 120),
		Size = UDim2.fromOffset(280, 118),
		BackgroundColor3 = c.night,
		BackgroundTransparency = 0.08,
		Visible = false,
	})
	Kit.corner(tracker, 16)
	Kit.gradient(tracker, Color3.new(1, 1, 1), Color3.fromRGB(150, 160, 190))
	Kit.stroke(tracker, c.gold, 3, 0.1)
	trackerStep = Kit.text(tracker, { Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 16), TextSize = 12, Font = Kit.fonts.bold, TextColor3 = c.gold, TextWrapped = false })
	trackerText = Kit.text(tracker, { Position = UDim2.fromOffset(14, 26), Size = UDim2.new(1, -28, 0, 46), TextSize = 18, Font = Kit.fonts.title })
	local track, set = Kit.bar(tracker, { Position = UDim2.fromOffset(14, 76), Size = UDim2.new(1, -28, 0, 8) }, c.gold)
	track.Name = "Progress"
	setTrackerBar = set
	skipButton = Kit.button(tracker, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -10, 1, -7),
		Size = UDim2.fromOffset(150, 22),
		Text = "Passer le tutoriel",
		BackgroundColor3 = c.sea,
	}, function()
		if os.clock() > skipArmedUntil then
			-- Premier clic : on demande confirmation (pas de récompense si on passe).
			skipArmedUntil = os.clock() + 3
			skipButton.Text = "Sûr ? Clique encore"
			skipButton.BackgroundColor3 = c.bad
			task.delay(3, function()
				if os.clock() >= skipArmedUntil then
					skipButton.Text = "Passer le tutoriel"
					skipButton.BackgroundColor3 = c.sea
				end
			end)
			return
		end
		skipped = true
		task.spawn(function()
			pcall(function()
				Remotes.func("TutorialSkip"):InvokeServer()
			end)
		end)
	end)
end

local function celebrate()
	local splash = Kit.frame(gui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromOffset(420, 150),
		BackgroundColor3 = c.night,
		ZIndex = 40,
	})
	Kit.corner(splash, 20)
	Kit.stroke(splash, c.gold, 4, 0)
	Kit.gradient(splash, Color3.fromRGB(40, 60, 100), c.night)
	Kit.text(splash, { Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 44), Text = "Tutoriel terminé !", TextSize = 36, Font = Kit.fonts.title, TextColor3 = c.gold, TextXAlignment = Enum.TextXAlignment.Center })
	local baitCount = 0
	for _, n in Tutorial.reward.baits do
		baitCount += n
	end
	Kit.text(splash, { Position = UDim2.fromOffset(20, 66), Size = UDim2.new(1, -40, 0, 30), Text = `+{Tutorial.reward.coins} pièces   +{baitCount} crevettes`, TextSize = 24, Font = Kit.fonts.bold, TextXAlignment = Enum.TextXAlignment.Center })
	Kit.text(splash, { Position = UDim2.fromOffset(20, 104), Size = UDim2.new(1, -40, 0, 30), Text = "À toi la baie. Bonne pêche, matelot !", TextSize = 18, TextColor3 = c.muted, TextXAlignment = Enum.TextXAlignment.Center })
	Fx.rays(splash, c.gold, 520).ZIndex = 0
	Kit.pop(splash)
	Kit.sound("success")
	Fx.confetti(splash.AbsolutePosition + splash.AbsoluteSize / 2, { c.gold, c.foam, c.coral, c.good, Color3.new(1, 1, 1) }, 50)
	task.delay(4.5, function()
		TweenService:Create(splash, TweenInfo.new(0.5), { BackgroundTransparency = 1, Position = UDim2.fromScale(0.5, 0.3) }):Play()
		task.wait(0.5)
		splash:Destroy()
	end)
end

local function refreshTracker()
	local step = currentStep()
	if not step then
		tracker.Visible = false
		Hud.setHighlight(nil)
		return
	end
	local i = stepIndex[step.id]
	tracker.Visible = true
	trackerStep.Text = `TUTORIEL  {i} / {#Tutorial.steps}`
	trackerText.Text = step.objective
	setTrackerBar((i - 1) / #Tutorial.steps)
	local menuId = string.match(step.target, "^menu:(.+)$")
	Hud.setHighlight(menuId)
end

---------------------------------------------------------------- étapes

local function onStepChanged(newId: string, firstLoad: boolean)
	local previous = currentId
	currentId = newId
	refreshTracker()

	if newId == Tutorial.doneId then
		Dialog.close()
		if previous and previous ~= Tutorial.doneId then
			if skipped then
				Hud.toast("Tutoriel passé. Tu peux toujours parler aux PNJ.", nil)
			else
				celebrate()
			end
		end
		return
	end

	local step = currentStep()
	if not step then
		return
	end
	local npc = npcById[step.npc]
	if firstLoad then
		-- Nouveau joueur : consignes de la première étape, puis le dialogue se range (il cacherait « Lancer »).
		if step.id == Tutorial.steps[1].id then
			task.delay(1.5, function()
				if currentId == step.id and not Dialog.isOpen() then
					Dialog.say(npc, step.lines)
					task.delay(9, function()
						if currentId == step.id and Dialog.isOpen() then
							Dialog.close()
						end
					end)
				end
			end)
		end
		return
	end
	if step.complete == "ui" and step.menu and Menus.current() == step.menu then
		task.spawn(function()
			pcall(function()
				Remotes.func("TutorialAdvance"):InvokeServer(step.id)
			end)
		end)
		return
	end
	if step.complete ~= "talk" then
		-- Les répliques de l'étape s'affichent quand elle commence.
		task.delay(0.8, function()
			if currentId == step.id then
				Dialog.say(npc, step.lines)
				task.delay(9, function()
					if currentId == step.id and Dialog.isOpen() then
						Dialog.close()
					end
				end)
			end
		end)
	end
end

local function onNpcTalk(npcId: string)
	if Dialog.isOpen() or Menus.current() then
		return
	end
	local npc = npcById[npcId]
	if not npc then
		return
	end
	local step = currentStep()
	if step and step.complete == "talk" and step.npc == npcId then
		Dialog.say(npc, step.lines, {
			onDone = function()
				task.spawn(function()
					pcall(function()
						Remotes.func("TutorialAdvance"):InvokeServer(step.id)
					end)
				end)
			end,
		})
		return
	end
	local line = npc.lines[math.random(1, #npc.lines)] -- simple variété d'affichage, aucun enjeu de jeu
	local action = npc.action
	Dialog.say(npc, { line }, {
		actionLabel = npc.actionLabel,
		onAction = if action then function()
			Menus.open(action)
		end else nil,
	})
end

function TutorialController.start(screenGui: ScreenGui, dataGetter: () -> any, dataChanged: RBXScriptSignal)
	gui = screenGui
	getData = dataGetter
	Dialog.init(gui)
	-- Embarquer est refusé par le serveur avant la fin du tutoriel : on explique pourquoi.
	game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
		local data = getData()
		if prompt.ActionText == "Embarquer" and data and data.tutorialStep ~= Tutorial.doneId then
			Hud.toast("Le bateau part quand tu as fini ta première pêche !", nil)
		end
	end)
	buildTracker()
	buildArrow()

	local data = getData()
	if data and data.tutorialStep then
		onStepChanged(data.tutorialStep, true)
	end
	dataChanged:Connect(function(key: string, value: any)
		if key == "tutorialStep" and value ~= currentId then
			onStepChanged(value, false)
		end
	end)

	Menus.opened:Connect(function(id: string)
		local step = currentStep()
		if step and step.complete == "ui" and step.menu == id and not Dialog.isOpen() then
			task.spawn(function()
				pcall(function()
					Remotes.func("TutorialAdvance"):InvokeServer(step.id)
				end)
			end)
		end
	end)

	Remotes.event("NpcTalk").OnClientEvent:Connect(onNpcTalk)

	local accumulated = 0
	RunService.Heartbeat:Connect(function(dt)
		accumulated += dt
		if accumulated > 0.2 then
			accumulated = 0
			updateArrow()
		end
	end)
end

return TutorialController
