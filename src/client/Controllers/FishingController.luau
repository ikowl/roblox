--!strict
-- Pêche, côté client : affiche l'état envoyé par le serveur et joue le combat.
-- On lance avec le prompt « Pêcher » du point de pêche ou avec le gros bouton « Lancer » (près d'un spot).
-- Le serveur décide de tout ; ici : bouton, « ! » de touche, canne, sons et texte d'aide.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HapticService = game:GetService("HapticService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)
local FishingConfig = require(Shared.Data.FishingConfig)
local Sounds = require(Shared.Art.Sounds)
local Lookup = require(Shared.Data.Lookup)
local CastGauge = require(Shared.Util.CastGauge)

local Client = script.Parent.Parent
local Dialog = require(Client.UI.Dialog)
local Hud = require(Client.UI.Hud)
local Kit = require(Client.UI.Kit)
local Menus = require(Client.UI.Menus)
local ReelMinigame = require(Client.UI.ReelMinigame)
local CombatGauge = require(Client.UI.CombatGauge)
local StreakBar = require(Client.UI.StreakBar)
local DataController = require(script.Parent.DataController)
local RodPose = require(script.Parent.RodPose)

local FishingController = {}

local player = Players.LocalPlayer
local active = false -- vrai de « Waiting » à « Result » / « Escaped »
local assistOn = false -- réglage « Aide » : remontée automatique lente (aucun effet sur la chance)

local ZONE_TEXT = { perfect = "Lancer parfait !", good = "Beau lancer !", correct = "Lancer" }

-- Point d'exclamation au-dessus de la tête quand ça mord.
local function showBang()
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return
	end
	local board = Kit.new("BillboardGui", {
		Size = UDim2.fromOffset(120, 120),
		StudsOffset = Vector3.new(0, 4, 0),
		AlwaysOnTop = true,
		Adornee = head,
		Parent = player:WaitForChild("PlayerGui"),
	})
	local label = Kit.new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "!",
		Font = Kit.fonts.title,
		TextScaled = true,
		TextColor3 = Kit.colors.gold,
		TextStrokeTransparency = 0,
		TextStrokeColor3 = Color3.fromRGB(120, 30, 20),
		Parent = board,
	})
	local scale = Kit.new("UIScale", { Scale = 0.2, Parent = label }) :: UIScale
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(FishingConfig.biteWindow, function()
		board:Destroy()
	end)
end

-- Le joueur se tourne vers le bouchon au lancer.
local function faceBobber()
	task.delay(0.15, function()
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local bobber = workspace:FindFirstChild(`Bobber_{player.Name}`)
		if root and root:IsA("BasePart") and bobber and bobber:IsA("BasePart") then
			local target = Vector3.new(bobber.Position.X, root.Position.Y, bobber.Position.Z)
			TweenService:Create(root, TweenInfo.new(0.25), { CFrame = CFrame.lookAt(root.Position, target) }):Play()
		end
	end)
end

-- Gros bouton « Lancer », visible près d'un point de pêche libre.
local function buildCastButton(gui: ScreenGui)
	local button = Kit.button(gui, {
		Name = "CastButton",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(120, 120),
		ZIndex = 100,
		TextWrapped = false,
		BackgroundColor3 = Kit.colors.teal,
		Text = "LANCER",
		TextSize = 24,
		Visible = false,
	}, nil)
	local gloss = button:FindFirstChild("Gloss")
	if gloss then
		gloss:Destroy() -- le reflet rectangulaire dépasse d'un bouton rond
	end
	local corner = button:FindFirstChildOfClass("UICorner")
	if corner then
		corner.CornerRadius = UDim.new(0.5, 0)
	end
	local pulse = TweenService:Create(button, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromOffset(134, 134) })
	pulse:Play()

	local nearest: BasePart? = nil

	-- Jauge de lancer : maintenir le bouton la fait osciller, relâcher lance. Le serveur mesure le temps
	-- de maintien et calcule la zone (la jauge ici n'est qu'un affichage).
	local gaugeFrame = Kit.frame(gui, {
		Name = "CastGauge",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -150),
		Size = UDim2.fromOffset(280, 26),
		BackgroundColor3 = Kit.colors.night,
		ZIndex = 100,
		Visible = false,
	})
	Kit.corner(gaugeFrame, 13)
	Kit.stroke(gaugeFrame, Color3.new(1, 1, 1), 2, 0.2)
	local goodZone = Kit.frame(gaugeFrame, { BackgroundColor3 = Kit.colors.gold, ZIndex = 101, BorderSizePixel = 0 })
	local perfectZone = Kit.frame(gaugeFrame, { BackgroundColor3 = Kit.colors.good, ZIndex = 102, BorderSizePixel = 0 })
	local marker = Kit.frame(gaugeFrame, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(0, 6, 1, 8),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 103,
		BorderSizePixel = 0,
	})
	local gaugeHint = Kit.text(gaugeFrame, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -4),
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Relâche dans la zone verte !",
		TextSize = 16,
		Font = Kit.fonts.bold,
		TextColor3 = Kit.colors.sand,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.3,
		TextWrapped = false,
		ZIndex = 104,
	})
	gaugeHint.Name = "Hint"

	local charging: BasePart? = nil
	local function stopCharge(release: boolean)
		local spot = charging
		charging = nil
		gaugeFrame.Visible = false
		if spot and release and not active then
			Remotes.event("CastRequest"):FireServer(spot)
		end
	end
	local function startCharge()
		if not nearest or active or charging then
			return
		end
		local spot = nearest
		local data = DataController.get()
		local rod = Lookup.Rods[(data and data.equippedRodId) or "Starter"] or Lookup.Rods.Starter
		local cfg = FishingConfig.cast
		local half = rod.castWidth / 2
		perfectZone.Position = UDim2.fromScale(cfg.center - half, 0)
		perfectZone.Size = UDim2.fromScale(rod.castWidth, 1)
		goodZone.Position = UDim2.fromScale(cfg.center - half - cfg.goodExtra, 0)
		goodZone.Size = UDim2.fromScale(rod.castWidth + 2 * cfg.goodExtra, 1)
		charging = spot
		gaugeFrame.Visible = true
		Remotes.event("CastCharge"):FireServer(spot)
		local startedAt = os.clock()
		task.spawn(function()
			while charging == spot do
				local held = os.clock() - startedAt
				if held >= cfg.maxHold then
					stopCharge(true)
					break
				end
				marker.Position = UDim2.fromScale(CastGauge.position(held, rod), 0.5)
				task.wait()
			end
		end)
	end
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			startCharge()
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			stopCharge(true)
		end
	end)
	button.Text = "LANCER\n(maintiens)"
	button.TextSize = 18
	button.TextWrapped = true

	-- Réglage « Aide » : remontée automatique lente (jeunes joueurs, mobile).
	local assistButton = Kit.button(gui, {
		Name = "AssistToggle",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 110, 1, -16),
		Size = UDim2.fromOffset(90, 34),
		ZIndex = 100,
		TextWrapped = false,
		BackgroundColor3 = Kit.colors.sea,
		Text = "Aide : non",
		TextSize = 16,
		Visible = false,
	}, nil)
	assistButton.Activated:Connect(function()
		assistOn = not assistOn
		assistButton.Text = if assistOn then "Aide : oui" else "Aide : non"
		assistButton.BackgroundColor3 = if assistOn then Kit.colors.good else Kit.colors.sea
	end)

	task.spawn(function()
		while true do
			task.wait(0.2)
			nearest = nil
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and not active then
				local best = FishingConfig.castButtonDistance
				for _, spot in CollectionService:GetTagged("FishingSpot") do
					if spot:IsA("BasePart") then
						local occupant = spot:GetAttribute("Occupant")
						local distance = (spot.Position - root.Position).Magnitude
						if distance < best and (occupant == nil or occupant == player.UserId) then
							best = distance
							nearest = spot
						end
					end
				end
			end
			-- Caché sous un menu ou un dialogue : on lance alors avec le prompt (E).
			button.Visible = nearest ~= nil and not Dialog.isOpen() and Menus.current() == nil
		end
	end)
end

function FishingController.start()
	local gui = Hud.create()
	buildCastButton(gui)
	local streakBar = StreakBar.create(gui)
	Remotes.event("StreakChanged").OnClientEvent:Connect(streakBar.set)

	local function refresh()
		local data = DataController.get()
		if data then
			Hud.setStats(data)
			Hud.setInventory(data.inventory)
		end
	end
	DataController.changed:Connect(refresh)
	refresh()

	Remotes.event("Announce").OnClientEvent:Connect(function(text: string, color: Color3?)
		Hud.announce(text, color)
	end)

	local lastClick = 0
	local callbacks: ReelMinigame.Callbacks = {
		onHook = function()
			Sounds.play("Hook")
		end,
		onWarn = function()
			Sounds.play("PullWarn")
		end,
		onTension = function(tension: number, holding: boolean)
			RodPose.fight(tension)
			if holding and os.clock() - lastClick > 0.22 then
				lastClick = os.clock()
				Sounds.play("ReelClick")
			end
		end,
		onEnd = function(result: string)
			if result == "snap" then
				Sounds.play("Snap")
				Hud.setStatus("La ligne a cassé ! Relâche quand le poisson tire.", 3)
			elseif result == "lost" then
				Hud.setStatus("Le poisson s'est décroché...", 2.5)
			elseif result == "late" then
				Hud.setStatus("Trop lent : il est reparti. Appuie dès que ça mord !", 3)
			end
		end,
	}

	Remotes.event("FishingState").OnClientEvent:Connect(function(state: string, payload: any)
		if state == "Waiting" then
			active = true
			-- Un dialogue resté ouvert cacherait les indications de pêche.
			if Dialog.isOpen() then
				Dialog.close()
			end
			RodPose.cast()
			faceBobber()
			Hud.setStatus("Attends que ça morde...")
		elseif state == "Bite" then
			RodPose.bite()
			showBang()
			Hud.setStatus("", 0)
			-- Jauge verticale : habille la distance et la tension du combat. Elle apparaît à la première image du combat.
			local gauge: CombatGauge.Gauge? = nil
			callbacks.onFrame = function(distance: number, tension: number, phase: string)
				if not gauge then
					gauge = CombatGauge.create(gui, "Poisson mystère")
				end
				(gauge :: CombatGauge.Gauge).update(distance, tension, phase)
			end
			local success = ReelMinigame.run(gui, payload, callbacks)
			callbacks.onFrame = nil
			if gauge then
				(gauge :: CombatGauge.Gauge).destroy()
			end
			Remotes.event("ReelResult"):FireServer(success)
			if success then
				RodPose.retrieve()
				Sounds.play("Retrieve")
				Hud.setStatus("Attrapé !", 1.5)
			else
				RodPose.stop()
			end
		elseif state == "Result" then
			active = false
			Hud.setStatus("", 0)
			Hud.showCatch(payload)
		elseif state == "Escaped" then
			active = false
			RodPose.stop()
		elseif state == "Message" then
			Hud.setStatus(payload, 3)
			if active and (payload :: string):find("éloigné") then
				active = false
				RodPose.stop()
			end
		end
	end)
end

return FishingController
