--!strict
-- Barre de série de prises : bulle dorée avec le multiplicateur de vente (« x1,12 ») et barre de progression
-- vers le plafond. Elle monte à chaque prise réussie et se brise quand la ligne casse.
--   StreakBar.create(gui) -> Bar
--   bar.set(count, multiplier, broke)   (appelé avec l'événement serveur StreakChanged)

local TweenService = game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Streak = require(ReplicatedStorage:WaitForChild("Shared").Util.Streak)

local Kit = require(script.Parent.Kit)
local Icons = require(script.Parent.Icons)

local c = Kit.colors

local StreakBar = {}

export type Bar = { set: (count: number, multiplier: number, broke: boolean) -> () }

local function format(multiplier: number): string
	return "x" .. (string.gsub(string.format("%.2f", multiplier), "%.", ","))
end

function StreakBar.create(gui: Instance): Bar
	local root = Kit.frame(gui, {
		Name = "StreakBar",
		Position = UDim2.new(0, 14, 0, 176),
		Size = UDim2.fromOffset(190, 74),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local rootScale = Kit.new("UIScale", { Parent = root }) :: UIScale

	-- Barre sous la bulle.
	local track = Kit.frame(root, {
		Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundColor3 = Color3.fromRGB(4, 22, 38),
	})
	Kit.corner(track, 8)
	local trackStroke = Kit.stroke(track, c.ink, 3, 0)
	local fill = Kit.frame(track, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = c.teal })
	Kit.corner(fill, 8)
	local fillGradient = Kit.gradient(fill, Color3.fromRGB(143, 245, 230), Color3.fromRGB(18, 138, 138))

	-- Bulle dorée avec le multiplicateur.
	local bubble = Kit.frame(root, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(96, 36),
		BackgroundColor3 = c.gold,
		ZIndex = 3,
	})
	Kit.corner(bubble, 16)
	Kit.stroke(bubble, c.ink, 3, 0)
	Kit.gradient(bubble, Color3.fromRGB(255, 240, 166), Color3.fromRGB(217, 148, 16))
	local bubbleScale = Kit.new("UIScale", { Parent = bubble }) :: UIScale
	local label = Kit.text(bubble, {
		Size = UDim2.fromScale(1, 1),
		Text = "x1,00",
		TextSize = 24,
		Font = Kit.fonts.title,
		TextColor3 = c.ink,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
		ZIndex = 4,
	})

	local caption = Kit.text(root, {
		Position = UDim2.fromOffset(0, 54),
		Size = UDim2.new(1, 0, 0, 18),
		Text = "",
		TextSize = 13,
		Font = Kit.fonts.title,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
		TextStrokeColor3 = c.ink,
		TextStrokeTransparency = 0,
	})
	local flame = Kit.frame(root, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(0, 17), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, Visible = false, ZIndex = 4 })
	Icons.create(flame, "flame", 30)

	local hideToken = 0
	local bar = {} :: Bar
	bar.set = function(count: number, multiplier: number, broke: boolean)
		hideToken += 1
		local token = hideToken
		if broke then
			-- Série brisée : la barre rougit, tremble, se vide puis disparaît.
			label.Text = "Série perdue"
			label.TextSize = 15
			TweenService:Create(fill, TweenInfo.new(0.35), { Size = UDim2.fromScale(0, 1) }):Play()
			trackStroke.Color = c.bad
			for i = 1, 6 do
				task.delay(i * 0.04, function()
					rootScale.Scale = 1
					root.Rotation = if i % 2 == 0 then 3 else -3
				end)
			end
			task.delay(0.3, function()
				root.Rotation = 0
			end)
			task.delay(1.4, function()
				if hideToken == token then
					root.Visible = false
					trackStroke.Color = c.ink
					label.TextSize = 24
				end
			end)
			return
		end
		root.Visible = count > 0
		trackStroke.Color = c.ink
		label.TextSize = 24
		label.Text = format(multiplier)
		local maxCount = Streak.maxCount()
		local atMax = count >= maxCount
		flame.Visible = atMax
		fillGradient.Color = if atMax then ColorSequence.new(Color3.fromRGB(255, 225, 120), Color3.fromRGB(235, 120, 30)) else ColorSequence.new(Color3.fromRGB(143, 245, 230), Color3.fromRGB(18, 138, 138))
		TweenService:Create(fill, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(math.clamp(count / maxCount, 0, 1), 1) }):Play()
		caption.Text = if atMax then "Série au maximum !" else `Série : {count} prise{if count > 1 then "s" else ""}`
		caption.TextColor3 = if atMax then c.gold else c.text
		-- La bulle rebondit à chaque prise.
		bubbleScale.Scale = 1.3
		TweenService:Create(bubbleScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		if count == 1 then
			rootScale.Scale = 0.6
			TweenService:Create(rootScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
	end
	return bar
end

return StreakBar
