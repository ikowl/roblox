--!strict
-- Jauge de combat verticale (affichage seulement : la mécanique reste dans ReelMinigame).
-- Colonne de gauche : l'eau monte avec la distance, le poisson nage à la surface.
-- Colonne de droite : la tension. Zone verte = sûr, zone rouge = la ligne va casser ; le bouchon monte avec la tension.
--
--   CombatGauge.create(gui, fishName) -> Gauge
--   gauge.update(distance: number, tension: number, phase: string)   distance et tension de 0 à 1, phase "calm" | "warn" | "pull"
--   gauge.destroy()
-- Branchement prévu : callbacks.onFrame de ReelMinigame.run.

local TweenService = game:GetService("TweenService")

local Kit = require(script.Parent.Kit)
local Icons = require(script.Parent.Icons)

local c = Kit.colors

local CombatGauge = {}

export type Gauge = {
	update: (distance: number, tension: number, phase: string) -> (),
	destroy: () -> (),
}

local SAFE_LIMIT = 0.7 -- au-dessus, la zone devient rouge

function CombatGauge.create(gui: Instance, fishName: string): Gauge
	local root = Kit.frame(gui, {
		Name = "CombatGauge",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 20, 0.5, 110),
		Size = UDim2.fromOffset(112, 300),
		BackgroundTransparency = 1,
		ZIndex = 10, -- sous les fenêtres de menu (ZIndex 20 et plus)
	})
	local rootScale = Kit.new("UIScale", { Scale = 0.6, Parent = root }) :: UIScale
	TweenService:Create(rootScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()

	-- Tube en verre marin cerclé d'or.
	local tube = Kit.frame(root, { Size = UDim2.new(1, 0, 1, -26), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 30 })
	Kit.corner(tube, 26)
	Kit.gradient(tube, c.lagoon, c.night)
	Kit.stroke(tube, c.gold, 4, 0)

	local function column(x: number, width: number): Frame
		local col = Kit.frame(tube, {
			Position = UDim2.new(0, x, 0, 14),
			Size = UDim2.new(0, width, 1, -28),
			BackgroundColor3 = Color3.fromRGB(4, 22, 38),
			ZIndex = 31,
		})
		col.ClipsDescendants = true
		Kit.corner(col, 18)
		Kit.stroke(col, c.ink, 3, 0)
		return col
	end
	local distanceCol = column(12, 38)
	local tensionCol = column(62, 38)

	-- Distance : l'eau monte.
	local water = Kit.frame(distanceCol, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = c.teal,
		ZIndex = 32,
	})
	Kit.gradient(water, Color3.fromRGB(143, 245, 230), Color3.fromRGB(18, 138, 138))
	local fish = Kit.frame(distanceCol, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromOffset(34, 34),
		BackgroundTransparency = 1,
		Rotation = -90,
		ZIndex = 34,
	})
	Icons.create(fish, "fish", 34)

	-- Tension : zone verte en bas, zone rouge en haut, bouchon qui monte.
	local safe = Kit.frame(tensionCol, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, SAFE_LIMIT),
		BackgroundColor3 = c.good,
		ZIndex = 32,
	})
	Kit.gradient(safe, Color3.fromRGB(183, 255, 138), Color3.fromRGB(63, 154, 40))
	local danger = Kit.frame(tensionCol, { Size = UDim2.fromScale(1, 1 - SAFE_LIMIT), BackgroundColor3 = c.bad, ZIndex = 32 })
	Kit.gradient(danger, Color3.fromRGB(255, 120, 100), Color3.fromRGB(170, 40, 40))
	local bobber = Kit.frame(tensionCol, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = c.coral,
		ZIndex = 35,
	})
	Kit.corner(bobber, 99)
	Kit.stroke(bobber, c.ink, 3, 0)
	Kit.gradient(bobber, Color3.new(1, 1, 1), Color3.fromRGB(216, 79, 51))
	local bobberStroke = bobber:FindFirstChildOfClass("UIStroke") :: UIStroke

	-- Socle avec le nom de la prise.
	local plate = Kit.frame(root, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.new(1, -6, 0, 32),
		BackgroundColor3 = c.teal,
		ZIndex = 36,
	})
	Kit.corner(plate, 12)
	Kit.stroke(plate, c.ink, 3, 0)
	Kit.gradient(plate, Color3.fromRGB(122, 238, 221), Color3.fromRGB(15, 127, 128))
	Kit.text(plate, {
		Size = UDim2.fromScale(1, 1),
		Text = fishName,
		TextSize = 15,
		Font = Kit.fonts.title,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
		TextStrokeColor3 = c.ink,
		TextStrokeTransparency = 0,
		ZIndex = 37,
	})

	local alive = true
	local gauge = {} :: Gauge
	gauge.update = function(distance: number, tension: number, phase: string)
		if not alive then
			return
		end
		local d = math.clamp(distance, 0, 1)
		local t = math.clamp(tension, 0, 1)
		water.Size = UDim2.fromScale(1, d)
		-- Le poisson nage à la surface de l'eau ; il se débat quand il tire.
		local wobble = if phase == "pull" then math.sin(os.clock() * 28) * 5 else math.sin(os.clock() * 4) * 2
		fish.Position = UDim2.new(0.5, wobble, 1 - d, 0)
		bobber.Position = UDim2.fromScale(0.5, 1 - t)
		-- Le bouchon rougit puis tremble quand la tension approche de la rupture.
		local danger01 = math.clamp((t - SAFE_LIMIT) / (1 - SAFE_LIMIT), 0, 1)
		bobberStroke.Color = c.ink:Lerp(c.bad, danger01)
		if t > SAFE_LIMIT then
			bobber.Rotation = math.sin(os.clock() * 40) * 8 * danger01
		else
			bobber.Rotation = 0
		end
	end
	gauge.destroy = function()
		alive = false
		local out = TweenService:Create(rootScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.6 })
		out:Play()
		out.Completed:Once(function()
			root:Destroy()
		end)
	end
	return gauge
end

return CombatGauge
