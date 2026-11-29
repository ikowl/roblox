--!strict
-- Jauge du talent de classe (touche R) : prêt, actif (temps ou usages restants) ou en recharge.
-- Le serveur décide de tout (AbilityService) ; ici on lit data.abilities et on affiche. Un clic fait comme la touche R.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lookup = require(Shared.Data.Lookup)
local Remotes = require(Shared.Net.Remotes)

local Kit = require(script.Parent.Kit)
local Hud = require(script.Parent.Hud)

local AbilityGauge = {}

local c = Kit.colors

local UNIT_LABELS = {
	Catches = { "prise", "prises" },
	Sale = { "vente", "ventes" },
	Cook = { "plat", "plats" },
}

local root: Frame
local nameLabel: TextLabel
local stateLabel: TextLabel
local fill: Frame
local fillStroke: UIStroke
local keyChip: Frame
local current: any
local lastState = ""
local pulse: Tween?

local function clock(seconds: number): string
	seconds = math.max(0, math.ceil(seconds))
	if seconds >= 60 then
		return string.format("%d:%02d", seconds // 60, seconds % 60)
	end
	return `{seconds} s`
end

local function setState(state: string, text: string, fraction: number, color: Color3)
	stateLabel.Text = text
	stateLabel.TextColor3 = color
	fill.Size = UDim2.new(math.clamp(fraction, 0, 1), 0, 1, 0)
	fill.BackgroundColor3 = color
	if state ~= lastState then
		lastState = state
		if pulse then
			pulse:Cancel()
			pulse = nil
		end
		keyChip.Size = UDim2.fromOffset(34, 34)
		if state == "ready" then
			Kit.sound("success")
			fillStroke.Transparency = 0
			local tween = TweenService:Create(fillStroke, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.7 })
			pulse = tween
			tween:Play()
		else
			fillStroke.Transparency = 0.6
		end
	end
end

local function update()
	if not root or not current then
		return
	end
	local class = Lookup.Classes[current.classId]
	if not class then
		root.Visible = false
		return
	end
	root.Visible = true
	local ability = class.activeAbility
	nameLabel.Text = ability.name
	local entry = current.abilities and current.abilities[ability.id]
	local now = Workspace:GetServerTimeNow()

	if entry then
		local timed = ability.unit == "Time"
		local active = if timed then entry.expiresAt > now else entry.charges > 0
		if active then
			if timed then
				setState("active", `Actif : {clock(entry.expiresAt - now)}`, (entry.expiresAt - now) / ability.amount, c.teal)
			else
				local labels = UNIT_LABELS[ability.unit] or { "usage", "usages" }
				local n: number = entry.charges
				setState("active", `Actif : {n} {if n > 1 then labels[2] else labels[1]}`, n / ability.amount, c.teal)
			end
			return
		end
		if entry.readyAt > now then
			local remaining = entry.readyAt - now
			setState("cooldown", `Recharge {clock(remaining)}`, 1 - remaining / ability.cooldownSeconds, c.foam)
			return
		end
	end
	setState("ready", "Prêt ! Touche R", 1, c.gold)
end

function AbilityGauge.refresh(data: any)
	current = data
	update()
end

function AbilityGauge.create(gui: ScreenGui)
	root = Kit.button(gui, {
		Name = "AbilityGauge",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.5, -290, 1, -14),
		Size = UDim2.fromOffset(190, 46),
		Text = "",
		BackgroundColor3 = c.night,
		Visible = false,
	}, function()
		local _, text = Remotes.func("UseAbility"):InvokeServer()
		if text and text ~= "" then
			Hud.setStatus(text, 3)
		end
	end) :: any
	Kit.corner(root, 12)
	fillStroke = Kit.stroke(root, c.gold, 2, 0.6)

	keyChip = Kit.frame(root, {
		Name = "Key",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0.5, 0),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = c.deep,
	})
	Kit.corner(keyChip, 8)
	Kit.stroke(keyChip, c.gold, 2, 0.2)
	Kit.text(keyChip, {
		Size = UDim2.fromScale(1, 1),
		Text = "R",
		Font = Kit.fonts.title,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = c.gold,
	})

	nameLabel = Kit.text(root, {
		Position = UDim2.new(0, 48, 0, 4),
		Size = UDim2.new(1, -54, 0, 18),
		Font = Kit.fonts.bold,
		TextSize = 14,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	stateLabel = Kit.text(root, {
		Position = UDim2.new(0, 48, 0, 21),
		Size = UDim2.new(1, -54, 0, 14),
		TextSize = 12,
		Font = Kit.fonts.bold,
		TextWrapped = false,
		TextColor3 = c.muted,
	})
	local track = Kit.frame(root, {
		Position = UDim2.new(0, 48, 1, -9),
		Size = UDim2.new(1, -56, 0, 5),
		BackgroundColor3 = c.sea,
	})
	Kit.corner(track, 3)
	fill = Kit.frame(track, { Name = "Fill", Size = UDim2.fromScale(1, 1), BackgroundColor3 = c.gold })
	Kit.corner(fill, 3)

	-- Le temps passe : la jauge se met à jour quelques fois par seconde, sans coût quand rien ne change.
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc >= 0.2 then
			acc = 0
			update()
		end
	end)
end

return AbilityGauge
