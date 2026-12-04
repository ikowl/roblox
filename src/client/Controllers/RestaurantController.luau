--!strict
-- Service du soir, côté client : affiche les clients envoyés par le serveur (visibles par ce joueur
-- seulement), leur fait traverser la terrasse jusqu'à leur chaise, et envoie « servir ce client ».
-- Le serveur décide de tout (commande, patience, prix) ; ici on ne fait que dessiner et animer.
--
-- Événements reçus (ServiceEvent) : Started, Arrive, Leave, Ended.
-- Repères du décor (Worlds/Restaurant.luau) : RestaurantSpawn, RestaurantDoor, RestaurantSeat (Index).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Data.RestaurantConfig)
local Customers = require(Shared.Data.Customers)
local Lookup = require(Shared.Data.Lookup)
local Reputation = require(Shared.Util.Reputation)
local Remotes = require(Shared.Net.Remotes)
local Sounds = require(Shared.Art.Sounds)
local CustomerArt = require(Shared.Art.CustomerArt)

local Client = script.Parent.Parent
local Hud = require(Client.UI.Hud)
local ServiceHud = require(Client.UI.ServiceHud)
local DataController = require(script.Parent.DataController)

local RestaurantController = {}

type Npc = {
	id: number,
	model: Model,
	bubble: ServiceHud.Bubble,
	prompt: ProximityPrompt,
	head: BasePart,
	recipeId: string,
	state: "Arriving" | "Seated" | "Leaving",
	path: { Vector3 },
	lengths: { number },
	total: number,
	startClock: number,
	duration: number,
	readyAt: number, -- temps serveur où le client commence à attendre
	patience: number,
	serving: boolean,
	feetOffset: number, -- hauteur du pivot au-dessus des pieds
}

local WALK_SPEED_BOB = 9
local npcs: { [number]: Npc } = {}
local leaving: { Npc } = {}
local folder: Folder
local service: { endsAt: number, duration: number, served: number, earned: number }? = nil

local function tagged(tag: string): BasePart?
	return CollectionService:GetTagged(tag)[1] :: BasePart?
end

local function seatPart(index: number): BasePart?
	for _, part in CollectionService:GetTagged("RestaurantSeat") do
		if part:GetAttribute("Index") == index then
			return part :: BasePart
		end
	end
	return nil
end

local function makePath(points: { Vector3 }): ({ number }, number)
	local lengths, total = {}, 0
	for i = 2, #points do
		local length = (points[i] - points[i - 1]).Magnitude
		table.insert(lengths, length)
		total += length
	end
	return lengths, total
end

-- Position et direction à la fraction p (0 à 1) du chemin.
local function along(points: { Vector3 }, lengths: { number }, total: number, p: number): (Vector3, Vector3)
	local d = math.clamp(p, 0, 1) * total
	for i, length in lengths do
		if d <= length or i == #lengths then
			local a, b = points[i], points[i + 1]
			local t = if length > 0 then math.clamp(d / length, 0, 1) else 1
			local dir = b - a
			return a:Lerp(b, t), if dir.Magnitude > 0.01 then Vector3.new(dir.X, 0, dir.Z).Unit else Vector3.zAxis
		end
		d -= length
	end
	return points[#points], Vector3.zAxis
end

local function destroyNpc(npc: Npc)
	npc.bubble.destroy()
	npc.model:Destroy()
end

local function dishCount(recipeId: string): number
	local data = DataController.get()
	local n = 0
	if data then
		for _, dish in data.dishes do
			if dish.recipeId == recipeId then
				n += 1
			end
		end
	end
	return n
end

local function serve(npc: Npc)
	if npc.serving or npc.state ~= "Seated" then
		return
	end
	npc.serving = true
	local ok, text, result = Remotes.func("ServeCustomer"):InvokeServer(npc.id)
	npc.serving = false
	Hud.setStatus(text, 3.5)
	if ok then
		Sounds.play("Catch")
		if service and result then
			service.served += 1
			service.earned += result.pay + result.tip
		end
	end
end

local function onArrive(info: any)
	local spawn, door, seat = tagged("RestaurantSpawn"), tagged("RestaurantDoor"), seatPart(info.seat)
	if not spawn or not door or not seat then
		warn("[RestaurantController] repères du restaurant introuvables (spawn, porte ou chaise)")
		return
	end
	local customerType
	for _, c in Customers do
		if c.id == info.typeId then
			customerType = c
		end
	end
	local recipe = Lookup.Recipes[info.recipeId]
	if not customerType or not recipe then
		return
	end

	local model = CustomerArt.build(info.typeId)
	model.Parent = folder
	local head = model:FindFirstChild("Head") :: BasePart
	local torso = model:FindFirstChild("Torso") :: BasePart
	local bubble = ServiceHud.makeBubble(head, customerType.name, recipe.name)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Servir"
	prompt.ObjectText = recipe.name
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = torso

	-- Chemin : apparition -> porte -> devant la chaise -> chaise (assis : pieds sous le plancher).
	local look = seat.CFrame.LookVector
	-- Hauteur du plancher : dessus de la pièce « Floor » du restaurant (suit le sol de l'île) ; sinon la porte.
	local restaurant = Workspace:FindFirstChild("Restaurant")
	local floorPart = restaurant and restaurant:FindFirstChild("Floor", true)
	local floorY = if floorPart and floorPart:IsA("BasePart") then floorPart.Position.Y + floorPart.Size.Y / 2 else door.Position.Y - 0.1
	local seatPos = Vector3.new(seat.Position.X, floorY - 1, seat.Position.Z)
	local approach = Vector3.new(seat.Position.X, floorY, seat.Position.Z) - look * 1.6
	local points = {
		Vector3.new(spawn.Position.X, floorY - 1, spawn.Position.Z),
		Vector3.new(door.Position.X, floorY, door.Position.Z),
		approach,
		seatPos,
	}
	local lengths, total = makePath(points)

	-- Le pivot du modèle n'est pas à ses pieds : on mesure l'écart pour poser les pieds sur le chemin.
	local boxCf, boxSize = model:GetBoundingBox()
	local feetOffset = model:GetPivot().Position.Y - (boxCf.Position.Y - boxSize.Y / 2)

	local npc: Npc = {
		id = info.id,
		feetOffset = feetOffset,
		model = model,
		bubble = bubble,
		prompt = prompt,
		head = head,
		recipeId = info.recipeId,
		state = "Arriving",
		path = points,
		lengths = lengths,
		total = total,
		startClock = os.clock(),
		duration = math.max(0.5, info.readyAt - Workspace:GetServerTimeNow()),
		readyAt = info.readyAt,
		patience = info.patience,
		serving = false,
	}
	npcs[info.id] = npc
	prompt.Triggered:Connect(function()
		serve(npc)
	end)
end

local function onLeave(info: any)
	local npc = npcs[info.id]
	if not npc then
		return
	end
	npcs[info.id] = nil
	npc.prompt.Enabled = false
	npc.bubble.destroy()
	if info.reason == "angry" then
		npc.head.Color = Color3.fromRGB(230, 90, 70)
		Sounds.play("Escape")
	end
	-- Il repart par le chemin inverse, plus vite s'il est fâché.
	local reversed = {}
	for i = #npc.path, 1, -1 do
		table.insert(reversed, npc.path[i])
	end
	npc.path = reversed
	npc.lengths, npc.total = makePath(reversed)
	npc.state = "Leaving"
	npc.startClock = os.clock()
	npc.duration = if info.reason == "angry" then Config.walkSeconds * 0.6 else Config.walkSeconds
	table.insert(leaving, npc)
end

local function moveNpc(npc: Npc, now: number): boolean
	local p = (now - npc.startClock) / npc.duration
	local pos, dir = along(npc.path, npc.lengths, npc.total, p)
	local walking = p < 1
	local bob = if walking then math.abs(math.sin(now * WALK_SPEED_BOB)) * 0.25 else 0
	local at = pos + Vector3.new(0, bob + npc.feetOffset, 0)
	npc.model:PivotTo(CFrame.lookAt(at, at + dir))
	return p >= 1
end

local function onStep()
	local now = os.clock()
	local serverNow = Workspace:GetServerTimeNow()

	for _, npc in npcs do
		if npc.state == "Arriving" then
			if moveNpc(npc, now) then
				npc.state = "Seated"
				npc.prompt.Enabled = true
				npc.bubble.setReady(true)
			end
		elseif npc.state == "Seated" then
			local left = 1 - (serverNow - npc.readyAt) / npc.patience
			npc.bubble.update(left, dishCount(npc.recipeId) > 0)
		end
	end

	for i = #leaving, 1, -1 do
		local npc = leaving[i]
		if moveNpc(npc, now) then
			destroyNpc(npc)
			table.remove(leaving, i)
		end
	end

	local s = service
	if s then
		local data = DataController.get()
		local text = ""
		if data then
			local level, _, to = Reputation.levelOf(data.reputation)
			text = if to then `Réputation niv. {level} ({data.reputation}/{to})` else `Réputation niv. {level} (max)`
		end
		ServiceHud.updateBar(s.endsAt - serverNow, s.served, s.earned, text)
	end
end

function RestaurantController.start()
	folder = Instance.new("Folder")
	folder.Name = "LocalCustomers"
	folder.Parent = Workspace

	local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("AbyssesHud") :: ScreenGui
	ServiceHud.create(gui)

	Remotes.event("ServiceEvent").OnClientEvent:Connect(function(kind: string, payload: any)
		if kind == "Started" then
			service = { endsAt = payload.endsAt, duration = payload.duration, served = 0, earned = 0 }
			ServiceHud.showBar(payload.duration)
		elseif kind == "Arrive" then
			onArrive(payload)
		elseif kind == "Leave" then
			onLeave(payload)
		elseif kind == "Ended" then
			service = nil
			ServiceHud.hideBar()
			ServiceHud.showSummary(payload)
		end
	end)

	RunService.RenderStepped:Connect(onStep)
end

return RestaurantController
