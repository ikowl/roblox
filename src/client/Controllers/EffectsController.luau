--!strict
-- Effets visuels et sonores de la pêche, côté client uniquement (rien n'a de valeur ici).
--   - sons de lancer, de touche, de prise et ambiance de la baie (Art/Sounds)
--   - la prise jaillit de l'eau, tourne devant le joueur, puis replonge
--   - l'ombre du Vieux Brochet qui rôde autour de l'île
-- Écoute FishingState comme FishingController, sans rien renvoyer au serveur.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)
local Lookup = require(Shared.Data.Lookup)
local Rarities = require(Shared.Data.Rarities)
local FishArt = require(Shared.Art.FishArt)
local VoxelModel = require(Shared.Art.VoxelModel)
<<<<<<< HEAD
local RarityFx = require(Shared.Art.RarityFx)
=======
>>>>>>> 163945398ccdaa94dc51128aa89ee2dbf77792bf
local Sounds = require(Shared.Art.Sounds)

local player = Players.LocalPlayer

local EffectsController = {}

-- Réglages de mise en scène (art, pas gameplay).
local LEAP_TIME = 1.1
local HOVER_TIME = 1.9
local DIVE_TIME = 0.6
local WATER_Y = -1

local lastBobber: Vector3? = nil

local function findBobber(): Vector3?
	local bobber = Workspace:FindFirstChild(`Bobber_{player.Name}`)
	if bobber and bobber:IsA("BasePart") then
		return bobber.Position
	end
	return nil
end

-- Pièce invisible posée dans le monde, pour y accrocher un son ou des particules.
local function anchorAt(position: Vector3, lifetime: number): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Transparency = 1
	p.Size = Vector3.one
	p.Position = position
	p.Parent = Workspace
	task.delay(lifetime, function()
		p:Destroy()
	end)
	return p
end

local function splash(position: Vector3, amount: number, big: boolean)
	local p = anchorAt(Vector3.new(position.X, WATER_Y + 0.2, position.Z), 4)
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(Color3.fromRGB(230, 250, 255))
	e.LightEmission = 0.4
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, if big then 1.6 else 0.8), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(0.6, 1.2)
	e.Speed = NumberRange.new(if big then 14 else 8, if big then 26 else 14)
	e.SpreadAngle = Vector2.new(35, 35)
	e.EmissionDirection = Enum.NormalId.Top
	e.Acceleration = Vector3.new(0, -40, 0)
	e.Rate = 0
	e.Parent = p
	e:Emit(amount)
	Sounds.play(if big then "BigSplash" else "Splash", p)
end

<<<<<<< HEAD
local function catchLength(weightKg: number): number
	return math.clamp(1.5 + math.sqrt(weightKg) * 1.2, 2, 10)
end

-- Petit tremblement de caméra (prises mythiques).
local function shakeCamera(duration: number, strength: number)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local start = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		local t = os.clock() - start
		if t > duration then
			connection:Disconnect()
			return
		end
		local k = strength * (1 - t / duration)
		camera.CFrame *= CFrame.Angles(math.rad(math.random(-10, 10) / 10 * k), math.rad(math.random(-10, 10) / 10 * k), 0)
	end)
=======
local function catchLength(catchId: string, weightKg: number): number
	local catch = Lookup.Catches[catchId]
	local rarity = catch and Rarities[catch.rarity]
	local boss = rarity ~= nil and rarity.order >= 5
	local length = (1.5 + math.sqrt(weightKg) * 1.2) * (if boss then 1.5 else 1)
	return math.clamp(length, 2, 14)
>>>>>>> 163945398ccdaa94dc51128aa89ee2dbf77792bf
end

-- La prise jaillit de l'eau au bouchon, monte devant le joueur, tourne, puis replonge.
local function showcase(result: any)
	local item = result.item
	local catch = Lookup.Catches[item.catchId]
	if not catch then
		return
	end
	local rarity = Rarities[catch.rarity]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end

<<<<<<< HEAD
	local length = catchLength(item.weightKg) * RarityFx.sizeMultiplier(catch.rarity, item.mutation)
=======
	local length = catchLength(catch.id, item.weightKg)
>>>>>>> 163945398ccdaa94dc51128aa89ee2dbf77792bf
	local big = rarity.order >= 4
	local origin = lastBobber or (root.Position + root.CFrame.LookVector * 12)
	origin = Vector3.new(origin.X, WATER_Y - 1, origin.Z)
	local towardPlayer = (Vector3.new(root.Position.X, origin.Y, root.Position.Z) - origin)
	local peak = origin + towardPlayer * 0.45 + Vector3.new(0, 5 + length * 0.5, 0)
	local faceDir = if towardPlayer.Magnitude > 0.1 then towardPlayer.Unit else Vector3.zAxis

	local model = FishArt.build(catch.id, length)
	model.Parent = Workspace
<<<<<<< HEAD
	local stopFx = RarityFx.apply(model, catch.rarity, item.mutation)

	splash(origin, if big then 60 else 25, big)
	Sounds.play(if rarity.order >= 5 then "Legendary" else "Catch")
	if rarity.order >= 6 then
		shakeCamera(0.8, 0.6)
	end
=======
	local primary = model.PrimaryPart :: BasePart
	local attachment = Instance.new("Attachment")
	attachment.Parent = primary
	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Color = ColorSequence.new(rarity.color)
	sparkle.LightEmission = 1
	sparkle.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	sparkle.Lifetime = NumberRange.new(0.5, 1)
	sparkle.Speed = NumberRange.new(2, 5)
	sparkle.SpreadAngle = Vector2.new(180, 180)
	sparkle.Rate = 10 + rarity.order * 8
	sparkle.Parent = attachment
	local glow = Instance.new("PointLight")
	glow.Color = rarity.color
	glow.Range = 6 + length
	glow.Brightness = if big then 3 else 1.5
	glow.Parent = primary

	splash(origin, if big then 60 else 25, big)
	Sounds.play(if rarity.order >= 5 then "Legendary" else "Catch")
>>>>>>> 163945398ccdaa94dc51128aa89ee2dbf77792bf

	-- Orientation : le poisson regarde de côté pour le joueur (profil), le nez suit la trajectoire.
	local side = faceDir:Cross(Vector3.yAxis)
	local startTime = os.clock()
	local total = LEAP_TIME + HOVER_TIME + DIVE_TIME
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function()
		local t = os.clock() - startTime
		local position: Vector3
		local pitch = 0
		local spin = 0
		if t < LEAP_TIME then
			local a = t / LEAP_TIME
			local eased = 1 - (1 - a) ^ 3
			position = origin:Lerp(peak, eased)
			pitch = math.rad(70 * (1 - eased))
		elseif t < LEAP_TIME + HOVER_TIME then
			local a = (t - LEAP_TIME) / HOVER_TIME
			position = peak + Vector3.new(0, math.sin(a * math.pi * 2) * 0.4, 0)
			spin = math.sin(a * math.pi) * math.rad(25)
		elseif t < total then
			local a = (t - LEAP_TIME - HOVER_TIME) / DIVE_TIME
			position = peak:Lerp(origin, a * a)
			pitch = math.rad(-80 * a)
			VoxelModel.fade(model, a * 0.6)
		else
			connection:Disconnect()
			splash(origin, 15, false)
<<<<<<< HEAD
			stopFx()
=======
>>>>>>> 163945398ccdaa94dc51128aa89ee2dbf77792bf
			model:Destroy()
			return
		end
		local look = if side.Magnitude > 0.1 then side.Unit else Vector3.xAxis
		local cf = CFrame.lookAt(position, position + look) * CFrame.Angles(pitch, spin, 0)
		model:PivotTo(cf)
	end)
end

-- Ombre géante du Vieux Brochet qui tourne lentement autour de l'île, sous l'eau.
local function startLurker()
	local bay = Workspace:WaitForChild("StarterBay", 30)
	if not bay then
		return
	end
	local shadow = FishArt.build("OldPike", 22)
	VoxelModel.silhouette(shadow, Color3.fromRGB(8, 28, 34), 0.45)
	shadow.Name = "OldPikeShadow"
	shadow.Parent = Workspace
	local RADIUS, DEPTH, PERIOD = 60, WATER_Y - 7, 75
	RunService.Heartbeat:Connect(function()
		local angle = (os.clock() / PERIOD) * math.pi * 2
		local pos = Vector3.new(math.cos(angle) * RADIUS, DEPTH + math.sin(angle * 5) * 0.8, math.sin(angle) * RADIUS)
		-- Tangente au cercle = direction de nage.
		local ahead = Vector3.new(-math.sin(angle), 0, math.cos(angle))
		local wiggle = math.sin(os.clock() * 2.2) * math.rad(8)
		shadow:PivotTo(CFrame.lookAt(pos, pos + ahead) * CFrame.Angles(0, wiggle, 0))
	end)
end

function EffectsController.start()
	Sounds.loop("Waves")
	Sounds.loop("Seagulls")
	Sounds.loop("Wind")
	Sounds.loop("Music")
	task.spawn(startLurker)

	Remotes.event("FishingState").OnClientEvent:Connect(function(state: string, payload: any)
		if state == "Waiting" then
			task.defer(function()
				lastBobber = findBobber()
				if lastBobber then
					splash(lastBobber, 8, false)
				end
			end)
			Sounds.play("Cast")
		elseif state == "Bite" then
			lastBobber = findBobber() or lastBobber
			if lastBobber then
				splash(lastBobber, 14, false)
			end
			Sounds.play("Bite")
		elseif state == "Result" then
			showcase(payload)
		elseif state == "Escaped" then
			Sounds.play("Escape")
		end
	end)
end

return EffectsController
