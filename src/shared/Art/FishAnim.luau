--!strict
-- Animations des modèles de prises, faites par le code (rien à animer dans Blender pour commencer).
--
--   local anim = FishAnim.new(model, speed?)      -- à créer une fois par modèle
--   anim:pivotTo(cf, t, mode?)                     -- à appeler à chaque image : place le modèle ET anime ses pièces
--
-- Modes : "swim" (nage normale), "struggle" (se débat, gueule qui s'ouvre), "idle" (attente, mouvements doux).
-- Les pièces sont reconnues par leur nom (celui que donne Archetypes / VoxelModel) :
--   Tail*  : la queue ondule, de plus en plus loin du corps
--   Pectoral, Pelvic, Wing*, Fin, Fringe : battent comme des ailes
--   Dorsal, Anal : ondulent un peu
--   Tentacle, Arm, Leg, Claw : se tordent
--   LowerJaw, Chin, Jaw : la mâchoire s'ouvre en mode struggle et idle
-- Un modèle sans ces noms (mesh Blender d'une seule pièce) reçoit seulement l'ondulation du corps ;
-- pour un vrai squelette plus tard, remplacer cette classe par une AnimationTrack.

local FishAnim = {}
FishAnim.__index = FishAnim

type Part = {
	part: BasePart,
	rel: CFrame, -- position de repos, relative au pivot du modèle
	kind: string,
	root: Vector3, -- point autour duquel la pièce tourne (espace du modèle)
	reach: number, -- 0 à 1 : plus la pièce est loin du corps, plus elle bouge
	phase: number,
	side: number,
}

export type Animator = typeof(setmetatable({} :: { model: Model, parts: { Part }, speed: number, length: number }, FishAnim))

local MODES = {
	swim = { amp = 1, rate = 1, jaw = 0 },
	struggle = { amp = 2.4, rate = 2.6, jaw = 1 },
	idle = { amp = 0.35, rate = 0.6, jaw = 0.5 },
}

local function kindOf(name: string): string?
	if name:sub(1, 4) == "Tail" or name == "Stalk" then
		return "tail"
	elseif name == "Pectoral" or name == "Pelvic" or name:sub(1, 4) == "Wing" or name == "Fin" or name == "Fringe" then
		return "flap"
	elseif name == "Dorsal" or name == "Anal" then
		return "sway"
	elseif name == "Tentacle" or name == "Arm" or name == "Leg" or name == "Claw" then
		return "twist"
	elseif name == "LowerJaw" or name == "Chin" or name == "Jaw" then
		return "jaw"
	end
	return nil
end

function FishAnim.new(model: Model, speed: number?): Animator
	local primary = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	local pivot = model:GetPivot()
	local inverse = pivot:Inverse()
	local parts: { Part } = {}
	local minZ, maxZ = math.huge, -math.huge
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			local z = (inverse * d.CFrame).Position.Z
			minZ, maxZ = math.min(minZ, z), math.max(maxZ, z)
		end
	end
	local length = math.max(maxZ - minZ, 1)
	local tailRoot = minZ + length * 0.55 -- le corps finit à peu près ici, la queue plie après
	local index = 0
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d ~= primary then
			local kind = kindOf(d.Name)
			if kind then
				index += 1
				local rel = inverse * d.CFrame
				local pos = rel.Position
				local root = Vector3.new(0, pos.Y, pos.Z)
				local reach = 1
				if kind == "tail" then
					root = Vector3.new(0, 0, tailRoot)
					reach = math.clamp((pos.Z - tailRoot) / math.max(maxZ - tailRoot, 0.1), 0, 1)
				elseif kind == "jaw" then
					root = Vector3.new(0, pos.Y + d.Size.Y / 2, pos.Z + d.Size.Z / 2)
				elseif kind == "twist" then
					root = pos
				elseif kind == "sway" then
					root = Vector3.new(0, pos.Y, tailRoot)
					reach = 0.4
				end
				table.insert(parts, { part = d, rel = rel, kind = kind, root = root, reach = reach, phase = index * 0.7, side = if pos.X >= 0 then 1 else -1 })
			end
		end
	end
	return setmetatable({ model = model, parts = parts, speed = speed or 1, length = length }, FishAnim)
end

local function aboutPoint(root: Vector3, rotation: CFrame): CFrame
	return CFrame.new(root) * rotation * CFrame.new(-root)
end

function FishAnim.pivotTo(self: Animator, cf: CFrame, t: number, mode: string?)
	local m = MODES[mode or "swim"] or MODES.swim
	local w = t * self.speed * m.rate * 5
	-- Corps : le poisson ondule d'un côté à l'autre et se penche en se débattant.
	local yaw = math.sin(w) * math.rad(4) * m.amp
	local roll = if mode == "struggle" then math.sin(w * 0.8) * math.rad(14) else 0
	local body = cf * CFrame.Angles(0, yaw, roll)
	self.model:PivotTo(body)
	for _, p in self.parts do
		local delta = CFrame.identity
		if p.kind == "tail" then
			delta = aboutPoint(p.root, CFrame.Angles(0, math.sin(w - p.reach * 1.4) * math.rad(26) * p.reach * m.amp, 0))
		elseif p.kind == "sway" then
			delta = aboutPoint(p.root, CFrame.Angles(0, math.sin(w - 1) * math.rad(10) * m.amp, 0))
		elseif p.kind == "flap" then
			delta = aboutPoint(p.root, CFrame.Angles(0, 0, math.sin(w * 1.2 + p.phase) * math.rad(18) * p.side * m.amp))
		elseif p.kind == "twist" then
			delta = aboutPoint(p.root, CFrame.Angles(0, math.sin(w + p.phase) * math.rad(22) * m.amp, math.sin(w * 0.7 + p.phase) * math.rad(8) * m.amp))
		elseif p.kind == "jaw" then
			local open = (math.sin(w * 0.9) + 1) / 2
			delta = aboutPoint(p.root, CFrame.Angles(math.rad(-16) * open * m.jaw, 0, 0))
		end
		p.part.CFrame = body * delta * p.rel
	end
end

return FishAnim
