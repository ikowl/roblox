--!strict
-- Classements du serveur (prises, plus gros poisson, temps de jeu) et niveau au-dessus des joueurs.
-- Les chiffres viennent de la session en cours (rien n'est sauvegardé) ; les panneaux sont construits dans Worlds/Island.
--   LeaderboardService.recordCatch(player, weightKg)   appelé par FishingService après une prise
--   LeaderboardService.start()

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Leaderboards = require(script.Parent.Parent.Worlds.Leaderboards)
local DataService = require(script.Parent.DataService)

local LeaderboardService = {}

local REFRESH_SECONDS = 5

type Stats = { catches: number, heaviest: number, joinedAt: number }
local stats: { [Player]: Stats } = {}

local function statsOf(player: Player): Stats
	local s = stats[player]
	if not s then
		s = { catches = 0, heaviest = 0, joinedAt = os.clock() }
		stats[player] = s
	end
	return s
end

function LeaderboardService.recordCatch(player: Player, weightKg: number)
	local s = statsOf(player)
	s.catches += 1
	s.heaviest = math.max(s.heaviest, weightKg)
end

local function duration(seconds: number): string
	local minutes = math.floor(seconds / 60)
	return string.format("%d h %02d", minutes // 60, minutes % 60)
end

local function entries(id: string): { { name: string, sort: number, text: string } }
	local list = {}
	for _, player in Players:GetPlayers() do
		local s = statsOf(player)
		if id == "Catches" then
			table.insert(list, { name = player.DisplayName, sort = s.catches, text = tostring(s.catches) })
		elseif id == "Heaviest" then
			table.insert(list, { name = player.DisplayName, sort = s.heaviest, text = if s.heaviest > 0 then string.format("%.1f kg", s.heaviest) else "-" })
		else
			local seconds = os.clock() - s.joinedAt
			table.insert(list, { name = player.DisplayName, sort = seconds, text = duration(seconds) })
		end
	end
	table.sort(list, function(a, b)
		return a.sort > b.sort
	end)
	return list
end

local function refreshBoards()
	for _, board in CollectionService:GetTagged("LeaderboardBoard") do
		local id = board:GetAttribute("BoardId")
		local panel = board:FindFirstChild("Panel")
		local gui: any = panel and panel:FindFirstChild("Gui")
		if type(id) ~= "string" or not gui then
			continue
		end
		local list = entries(id)
		for i = 1, Leaderboards.ROWS do
			local row = gui.Frame:FindFirstChild(`Row{i}`)
			local entry = list[i]
			-- Attention : row.Name est le nom de l'objet ; les enfants se cherchent avec FindFirstChild.
			local nameLabel: any = row and row:FindFirstChild("Name")
			local valueLabel: any = row and row:FindFirstChild("Value")
			if nameLabel and valueLabel then
				nameLabel.Text = if entry then entry.name else ""
				valueLabel.Text = if entry then entry.text else ""
			end
		end
	end
end

-- Niveau au-dessus de la tête : pastille dorée « Niv. N ».
local function attachLevel(character: Model, player: Player)
	local head = character:FindFirstChild("Head") :: BasePart?
	if not head or head:FindFirstChild("LevelTag") then
		return
	end
	local tag = Instance.new("BillboardGui")
	tag.Adornee = head
	tag.Name = "LevelTag"
	tag.Size = UDim2.fromOffset(96, 30)
	tag.StudsOffset = Vector3.new(0, 4.2, 0)
	tag.AlwaysOnTop = false
	tag.MaxDistance = 80
	tag.Parent = head
	local pill = Instance.new("TextLabel")
	pill.Name = "Pill"
	pill.Size = UDim2.fromScale(1, 1)
	pill.BackgroundColor3 = Color3.fromRGB(255, 197, 61)
	pill.Font = Enum.Font.FredokaOne
	pill.TextScaled = true
	pill.TextColor3 = Color3.fromRGB(6, 28, 51)
	pill.Text = "Niv. 1"
	pill.Parent = tag
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = pill
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(6, 28, 51)
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = pill
	local data = DataService.get(player)
	if data then
		pill.Text = `Niv. {data.level}`
	end
end

local function refreshLevels()
	for _, player in Players:GetPlayers() do
		-- Recrée la pastille si l'avatar a changé de tête après son chargement.
		if player.Character then
			attachLevel(player.Character, player)
		end
		local head = player.Character and player.Character:FindFirstChild("Head")
		local tag = head and head:FindFirstChild("LevelTag")
		local pill: any = tag and tag:FindFirstChild("Pill")
		local data = DataService.get(player)
		if pill and data then
			pill.Text = `Niv. {data.level}`
		end
	end
end

function LeaderboardService.start()
	local function track(player: Player)
		statsOf(player)
		player.CharacterAdded:Connect(function(character)
			attachLevel(character, player)
		end)
		if player.Character then
			task.spawn(attachLevel, player.Character, player)
		end
	end
	for _, player in Players:GetPlayers() do
		track(player)
	end
	Players.PlayerAdded:Connect(track)
	Players.PlayerRemoving:Connect(function(player)
		stats[player] = nil
	end)
	task.spawn(function()
		while true do
			-- Une erreur ne doit jamais arrêter l'actualisation.
			local ok, err = pcall(function()
				refreshBoards()
				refreshLevels()
			end)
			if not ok then
				warn("[Leaderboard] " .. tostring(err))
			end
			task.wait(REFRESH_SECONDS)
		end
	end)
end

return LeaderboardService
