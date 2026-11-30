--!strict
-- Panneaux de classement en bois sur la place de l'île. Les textes sont mis à jour par LeaderboardService.
--   Leaderboards.build(parent, placements) : placements = { { id, cframe } }, cframe = centre du panneau (la face avant regarde -Z).
-- Chaque panneau a le tag « LeaderboardBoard », l'attribut BoardId, et 8 lignes `Row1`..`Row8` (enfants `Rank`, `Name`, `Value`).

local CollectionService = game:GetService("CollectionService")

local Leaderboards = {}

Leaderboards.ROWS = 8

local TITLES: { [string]: string } = {
	Catches = "Prises du jour",
	Heaviest = "Plus gros poisson",
	Playtime = "Temps de jeu",
}

local GOLD = Color3.fromRGB(255, 197, 61)
local INK = Color3.fromRGB(6, 28, 51)
local RANK_COLORS = { Color3.fromRGB(255, 216, 102), Color3.fromRGB(207, 216, 220), Color3.fromRGB(217, 149, 90) }

local function label(parent: Instance, name: string, props: { [string]: any }): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextScaled = true
	for key, value in props do
		(l :: any)[key] = value
	end
	l.Parent = parent
	return l
end

local function buildBoard(parent: Instance, id: string, cframe: CFrame)
	local model = Instance.new("Model")
	model.Name = `Board_{id}`
	model.Parent = parent

	-- Cadre en bois et panneau.
	local frame = Instance.new("Part")
	frame.Name = "Frame"
	frame.Anchored = true
	frame.Size = Vector3.new(15, 17, 1)
	frame.CFrame = cframe
	frame.Color = Color3.fromRGB(176, 112, 47)
	frame.Material = Enum.Material.Wood
	frame.Parent = model
	local panel = Instance.new("Part")
	panel.Name = "Panel"
	panel.Anchored = true
	panel.Size = Vector3.new(13.4, 15.4, 0.4)
	panel.CFrame = cframe * CFrame.new(0, 0, -0.6)
	panel.Color = Color3.fromRGB(9, 43, 77)
	panel.Material = Enum.Material.SmoothPlastic
	panel.Parent = model
	-- Deux poteaux.
	for _, x in { -6, 6 } do
		local post = Instance.new("Part")
		post.Name = "Post"
		post.Anchored = true
		post.Size = Vector3.new(1.2, 9, 1.2)
		post.CFrame = cframe * CFrame.new(x, -12.5, 0.2)
		post.Color = Color3.fromRGB(125, 74, 36)
		post.Material = Enum.Material.Wood
		post.Parent = model
	end

	local gui = Instance.new("SurfaceGui")
	gui.Name = "Gui"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.4
	gui.Parent = panel

	local background = Instance.new("Frame")
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = Color3.new(1, 1, 1)
	background.BorderSizePixel = 0
	background.Parent = gui
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.fromRGB(31, 147, 168), Color3.fromRGB(9, 43, 77))
	gradient.Rotation = 90
	gradient.Parent = background

	label(background, "Title", {
		Position = UDim2.fromOffset(20, 14),
		Size = UDim2.new(1, -40, 0, 74),
		Text = TITLES[id] or id,
		TextColor3 = Color3.fromRGB(255, 240, 166),
		TextStrokeColor3 = INK,
		TextStrokeTransparency = 0,
	})
	local line = Instance.new("Frame")
	line.Position = UDim2.fromOffset(20, 92)
	line.Size = UDim2.new(1, -40, 0, 4)
	line.BackgroundColor3 = GOLD
	line.BorderSizePixel = 0
	line.Parent = background

	local rowHeight = 56
	for i = 1, Leaderboards.ROWS do
		local row = Instance.new("Frame")
		row.Name = `Row{i}`
		row.Position = UDim2.fromOffset(20, 108 + (i - 1) * (rowHeight + 4))
		row.Size = UDim2.new(1, -40, 0, rowHeight)
		row.BackgroundColor3 = Color3.new(1, 1, 1)
		row.BackgroundTransparency = if i % 2 == 1 then 0.9 else 1
		row.BorderSizePixel = 0
		row.Parent = background
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = row
		local rank = label(row, "Rank", {
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.fromOffset(40, 40),
			BackgroundTransparency = 0,
			BackgroundColor3 = RANK_COLORS[i] or Color3.fromRGB(68, 85, 102),
			Text = tostring(i),
			TextColor3 = INK,
		})
		local rankCorner = Instance.new("UICorner")
		rankCorner.CornerRadius = UDim.new(1, 0)
		rankCorner.Parent = rank
		label(row, "Name", {
			Position = UDim2.fromOffset(60, 8),
			Size = UDim2.new(0.5, -60, 0, 40),
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		label(row, "Value", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 8),
			Size = UDim2.new(0.4, 0, 0, 40),
			Text = "",
			TextColor3 = GOLD,
			TextXAlignment = Enum.TextXAlignment.Right,
		})
	end

	model:SetAttribute("BoardId", id)
	CollectionService:AddTag(model, "LeaderboardBoard")
end

function Leaderboards.build(parent: Instance, placements: { { id: string, cframe: CFrame } })
	local folder = Instance.new("Folder")
	folder.Name = "Leaderboards"
	folder.Parent = parent
	for _, placement in placements do
		buildBoard(folder, placement.id, placement.cframe)
	end
end

return Leaderboards
