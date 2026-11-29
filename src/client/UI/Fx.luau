--!strict
-- Effets « juteux » de l'interface : pluie de pièces vers le compteur, confettis, flash d'écran,
-- rayons de lumière derrière les prises rares. Tout est visuel : aucun enjeu de gameplay,
-- donc un hasard local suffit.
--
--   Fx.init(gui)
--   Fx.coinBurst(from: Vector2, to: Vector2, count: number, onArrive: (() -> ())?)   positions en pixels d'écran
--   Fx.confetti(origin: Vector2, colors: { Color3 }, count: number)
--   Fx.flash(color: Color3, strength: number?)
--   Fx.rays(parent, color, size) -> Frame   rayons qui tournent tant que `parent` existe
--   Fx.centerOf(guiObject) -> Vector2

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Kit = require(script.Parent.Kit)
local Icons = require(script.Parent.Icons)

local Fx = {}

local rng = Random.new()
local layer: Frame

function Fx.init(gui: ScreenGui)
	layer = Kit.frame(gui, { Name = "FxLayer", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 60 })
	layer.Active = false
end

-- Pixels d'écran -> position dans la couche d'effets.
local function toLayer(pixel: Vector2): UDim2
	local origin = layer.AbsolutePosition
	local size = layer.AbsoluteSize
	return UDim2.fromScale((pixel.X - origin.X) / size.X, (pixel.Y - origin.Y) / size.Y)
end

function Fx.centerOf(object: GuiObject): Vector2
	return object.AbsolutePosition + object.AbsoluteSize / 2
end

function Fx.coinBurst(from: Vector2, to: Vector2, count: number, onArrive: (() -> ())?)
	local n = math.clamp(count, 1, 14)
	for i = 1, n do
		task.delay((i - 1) * 0.045, function()
			local coin = Icons.create(layer, "coin", 26)
			coin.AnchorPoint = Vector2.new(0.5, 0.5)
			coin.Position = toLayer(from)
			-- Petit éclatement vers le haut, puis envol vers le compteur.
			local burst = toLayer(from + Vector2.new(rng:NextNumber(-70, 70), rng:NextNumber(-90, -20)))
			local goal = toLayer(to)
			TweenService:Create(coin, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = burst }):Play()
			task.wait(0.26)
			local fly = TweenService:Create(coin, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = goal })
			fly:Play()
			fly.Completed:Wait()
			coin:Destroy()
			Kit.sound("click")
			if onArrive then
				onArrive()
			end
		end)
	end
end

function Fx.confetti(origin: Vector2, colors: { Color3 }, count: number)
	for _ = 1, count do
		local piece = Kit.frame(layer, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(rng:NextInteger(6, 11), rng:NextInteger(10, 16)),
			Position = toLayer(origin),
			Rotation = rng:NextInteger(0, 360),
			BackgroundColor3 = colors[rng:NextInteger(1, #colors)],
		})
		Kit.corner(piece, 2)
		local angle = rng:NextNumber(-math.pi * 0.95, -math.pi * 0.05)
		local power = rng:NextNumber(120, 340)
		local up = origin + Vector2.new(math.cos(angle) * power, math.sin(angle) * power)
		local down = up + Vector2.new(rng:NextNumber(-40, 40), rng:NextNumber(160, 280))
		local rise = TweenService:Create(piece, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = toLayer(up), Rotation = piece.Rotation + rng:NextInteger(-200, 200) })
		rise:Play()
		task.delay(0.45, function()
			TweenService:Create(piece, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = toLayer(down), BackgroundTransparency = 1 }):Play()
		end)
		task.delay(1.7, function()
			piece:Destroy()
		end)
	end
end

function Fx.flash(color: Color3, strength: number?)
	local f = Kit.frame(layer, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BackgroundTransparency = 1 - (strength or 0.5) })
	TweenService:Create(f, TweenInfo.new(0.7, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
	task.delay(0.8, function()
		f:Destroy()
	end)
end

function Fx.rays(parent: Instance, color: Color3, size: number): Frame
	local holder = Kit.frame(parent, {
		Name = "Rays",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	})
	for i = 0, 5 do
		local ray = Kit.frame(holder, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 0, size * 0.16),
			Rotation = i * 30,
			BackgroundColor3 = color,
			BackgroundTransparency = 0.8,
		})
		Kit.new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = ray,
		})
	end
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function(dt)
		if not holder.Parent then
			connection:Disconnect()
			return
		end
		holder.Rotation += dt * 25
	end)
	return holder
end

return Fx
