--!strict
-- Indicateur des bénédictions de la sirène actives : nom et temps (ou usages) restants, mis à jour chaque seconde.
--   BlessingHud.create(gui)
-- Lit les données du joueur (clé blessings) ; le serveur reste la source de vérité.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lookup = require(Shared.Data.Lookup)

local DataController = require(script.Parent.Parent.Controllers.DataController)

local BlessingHud = {}

local UNITS = { Catches = "prise(s)", Service = "service(s)" }

local function remaining(blessing: any, entry: any): string?
	if blessing.unit == "Time" then
		local left = entry.expiresAt - os.time()
		if left <= 0 then
			return nil
		end
		return string.format("%d:%02d", left // 60, left % 60)
	end
	if entry.charges <= 0 then
		return nil
	end
	return `{entry.charges} {UNITS[blessing.unit] or ""}`
end

function BlessingHud.create(gui: ScreenGui)
	local holder = Instance.new("Frame")
	holder.Name = "Blessings"
	holder.BackgroundTransparency = 1
	holder.Position = UDim2.new(0, 12, 0.35, 0)
	holder.Size = UDim2.new(0, 230, 0, 120)
	holder.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.Name
	layout.Parent = holder

	local labels: { [string]: TextLabel } = {}
	local accumulator = 0
	RunService.Heartbeat:Connect(function(dt: number)
		accumulator += dt
		if accumulator < 0.5 then
			return
		end
		accumulator = 0
		local data = DataController.get()
		local seen: { [string]: boolean } = {}
		if data and data.blessings then
			for id, entry in data.blessings do
				local blessing = Lookup.Blessings[id]
				local text = blessing and remaining(blessing, entry)
				if blessing and text then
					seen[id] = true
					local label = labels[id]
					if not label then
						label = Instance.new("TextLabel")
						label.Name = id
						label.Size = UDim2.new(1, 0, 0, 26)
						label.BackgroundColor3 = Color3.fromRGB(14, 40, 58)
						label.BackgroundTransparency = 0.25
						label.Font = Enum.Font.GothamBold
						label.TextSize = 14
						label.TextColor3 = Color3.fromRGB(150, 255, 250)
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.Parent = holder
						local pad = Instance.new("UIPadding")
						pad.PaddingLeft = UDim.new(0, 8)
						pad.Parent = label
						local corner = Instance.new("UICorner")
						corner.CornerRadius = UDim.new(0, 8)
						corner.Parent = label
						labels[id] = label
					end
					label.Text = `{blessing.name} · {text}`
				end
			end
		end
		for id, label in labels do
			if not seen[id] then
				label:Destroy()
				labels[id] = nil
			end
		end
	end)
end

return BlessingHud
