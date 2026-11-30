--!strict
-- Récompenses journalières : 7 jours, une carte par jour, série, compte à rebours et bouton « Réclamer ».
-- Le serveur (DailyService) décide ; ici on affiche l'état calculé par Util/Daily à partir des données.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DailyRewards = require(Shared.Data.DailyRewards)
local Lookup = require(Shared.Data.Lookup)
local Daily = require(Shared.Util.Daily)
local Remotes = require(Shared.Net.Remotes)

local Hud = require(script.Parent.Parent.Hud)
local Kit = require(script.Parent.Parent.Kit)
local Icons = require(script.Parent.Parent.Icons)
local ItemIcon = require(script.Parent.Parent.ItemIcon)
local Fx = require(script.Parent.Parent.Fx)
local Menus = require(script.Parent)

local c = Kit.colors

local DailyMenu = {}

local grid: Frame
local streakLabel: TextLabel
local timerLabel: TextLabel
local claimButton: TextButton
local lastData: any
local busy = false
local ticking = false
local shownCanClaim: boolean? = nil

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

local function clock(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
end

-- Icône et texte principal d'une récompense.
local function describe(reward: DailyRewards.DailyReward, bonus: number): (string, string)
	if reward.crates then
		for crateId, n in reward.crates do
			local crate = Lookup.Crates[crateId]
			return `crate:{crateId}`, `{n} x {if crate then crate.name else crateId}`
		end
	end
	if reward.baits then
		for baitId, n in reward.baits do
			local bait = Lookup.Baits[baitId]
			return if baitId == "Shrimp" then "shrimp" else "worm", `{n} x {if bait then bait.name else baitId}`
		end
	end
	return "coin", `{Kit.number(math.floor((reward.coins or 0) * bonus + 0.5))} pièces`
end

local function render(data: any)
	lastData = data
	local status = Daily.status(data, serverNow())
	shownCanClaim = status.canClaim
	for _, child in grid:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	streakLabel.Text = if status.streak > 0 then `Série : {status.streak} jour{if status.streak > 1 then "s" else ""}` else "Commence ta série aujourd'hui !"
	timerLabel.Text = if status.canClaim then "Ta récompense t'attend !" else `Prochaine récompense dans {clock(status.secondsLeft)}`

	local cards: { GuiObject } = {}
	for day, reward in DailyRewards.days do
		-- Jours déjà pris dans le cycle (un cycle fini repart de zéro : day vaut alors 1).
		local claimed = status.streak > 0 and day < status.day
		local isToday = day == status.day and status.canClaim
		local isNext = day == status.day and not status.canClaim
		local accent = if reward.big then c.gold elseif isToday then c.good else c.sea

		local card = Kit.frame(grid, { LayoutOrder = day, BackgroundColor3 = accent:Lerp(c.deep, if isToday or reward.big then 0.6 else 0.8) })
		Kit.corner(card, 16)
		Kit.gradient(card, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
		Kit.stroke(card, if isToday then c.good elseif reward.big then c.gold else c.sea, if isToday then 5 else 3, if claimed then 0.5 else 0.1)
		table.insert(cards, card)
		if reward.big then
			Kit.shine(card, Color3.new(1, 1, 1), 2.5)
		end

		Kit.text(card, { Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 20), Text = `Jour {day}`, TextSize = 16, Font = Kit.fonts.title, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = if reward.big then c.gold else c.text, TextWrapped = false })
		local icon, label = describe(reward, status.bonus)
		local ico: GuiObject = if string.sub(icon, 1, 6) == "crate:" then ItemIcon.create(card, "Crate", string.sub(icon, 7), 52) else Icons.create(card, icon, 52)
		ico.Position = UDim2.new(0.5, -26, 0, 36)
		Kit.text(card, { Position = UDim2.fromOffset(4, 96), Size = UDim2.new(1, -8, 0, 38), Text = label, TextSize = 14, Font = Kit.fonts.bold, TextXAlignment = Enum.TextXAlignment.Center })
		if reward.crates and reward.coins then
			Kit.text(card, { Position = UDim2.fromOffset(4, 128), Size = UDim2.new(1, -8, 0, 16), Text = `+ {Kit.number(math.floor(reward.coins * status.bonus + 0.5))} pièces`, TextSize = 12, Font = Kit.fonts.bold, TextColor3 = c.gold, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
		end

		if claimed then
			local veil = Kit.frame(card, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = c.night, BackgroundTransparency = 0.35, ZIndex = 5 })
			Kit.corner(veil, 16)
			local ok = Icons.create(veil, "check", 54)
			ok.Position = UDim2.new(0.5, -27, 0.5, -27)
			local disc = Kit.frame(veil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(64, 64), BackgroundColor3 = c.good, ZIndex = 0 })
			Kit.corner(disc, 32)
			Kit.stroke(disc, Color3.new(1, 1, 1), 3, 0.1)
		elseif isToday then
			Kit.text(card, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -12, 0, 18), Text = "AUJOURD'HUI", TextSize = 13, Font = Kit.fonts.title, TextColor3 = c.good, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
		elseif isNext then
			Kit.text(card, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -12, 0, 18), Text = "DEMAIN", TextSize = 13, Font = Kit.fonts.title, TextColor3 = c.teal, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
		end
	end
	Kit.appear(cards)

	claimButton.Text = if status.canClaim then "Réclamer !" else "Reviens demain"
	Kit.setEnabled(claimButton, status.canClaim and not busy, c.good)
end

local function claim()
	if busy then
		return
	end
	busy = true
	Kit.setEnabled(claimButton, false)
	task.spawn(function()
		local ok, success, message, reward = pcall(function()
			return Remotes.func("ClaimDaily"):InvokeServer()
		end)
		busy = false
		if ok and success then
			Kit.sound("success")
			local from = Fx.centerOf(claimButton)
			local pill = Hud.getCoinPosition()
			Fx.coinBurst(from, pill, 10)
			Fx.confetti(from, { c.gold, c.good, c.foam, c.coral }, 36)
			local parts = {}
			if reward and reward.coins and reward.coins > 0 then
				table.insert(parts, `+{Kit.number(reward.coins)} pièces`)
			end
			for crateId, n in (reward and reward.crates or {}) do
				local crate = Lookup.Crates[crateId]
				table.insert(parts, `+{n} {if crate then crate.name else crateId}`)
			end
			for baitId, n in (reward and reward.baits or {}) do
				local bait = Lookup.Baits[baitId]
				table.insert(parts, `+{n} {if bait then bait.name else baitId}`)
			end
			Hud.toast(table.concat(parts, "   "), "good")
		else
			Hud.toast(if ok then message else "Récompense indisponible, réessaie.", "bad")
		end
		if lastData then
			render(lastData)
		end
	end)
end

local function build(body: Frame)
	local flame = Icons.create(body, "flame", 40)
	flame.Position = UDim2.fromOffset(0, 0)
	streakLabel = Kit.text(body, { Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -48, 0, 24), TextSize = 22, Font = Kit.fonts.title, TextColor3 = c.gold, TextWrapped = false })
	timerLabel = Kit.text(body, { Position = UDim2.fromOffset(48, 24), Size = UDim2.new(1, -48, 0, 18), TextSize = 15, Font = Kit.fonts.bold, TextColor3 = c.muted, TextWrapped = false })

	grid = Kit.frame(body, { Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 0, 176), BackgroundTransparency = 1 })
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(106, 170),
		CellPadding = UDim2.fromOffset(8, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Parent = grid,
	})
	Kit.text(body, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 238), Size = UDim2.new(1, 0, 0, 36), Text = `Chaque cycle de 7 jours terminé augmente tes pièces de {math.floor(DailyRewards.cycleBonus * 100)} % (jusqu'à {DailyRewards.maxCycleBonus} cycles). Rate un jour et la série repart du début.`, TextSize = 13, TextColor3 = c.muted, TextXAlignment = Enum.TextXAlignment.Center })
	claimButton = Kit.button(body, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -4),
		Size = UDim2.fromOffset(300, 56),
		Text = "Réclamer !",
		BackgroundColor3 = c.good,
	}, claim)
end

DailyMenu.menu = {
	id = "Daily",
	title = "Récompenses du jour",
	icon = "gift",
	accent = c.good,
	build = build,
	onOpen = function()
		-- Compte à rebours qui avance tant que la fenêtre est ouverte.
		if ticking then
			return
		end
		ticking = true
		task.spawn(function()
			while Menus.current() == "Daily" do
				if lastData and not busy then
					local status = Daily.status(lastData, serverNow())
					if status.canClaim ~= shownCanClaim then
						render(lastData) -- minuit passé : nouveau jour
					else
						timerLabel.Text = if status.canClaim then "Ta récompense t'attend !" else `Prochaine récompense dans {clock(status.secondsLeft)}`
					end
				end
				task.wait(1)
			end
			ticking = false
		end)
	end,
	refresh = function(data: any)
		if data then
			render(data)
		end
	end,
}

return DailyMenu
