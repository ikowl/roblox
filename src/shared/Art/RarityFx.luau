--!strict
-- Rend la rareté et la mutation d'une prise visibles sur son modèle 3D (client uniquement).
--
--   local stop = RarityFx.apply(model, rarityId, mutationId?)  -- ajoute les effets
--   stop()                                                     -- les retire (et arrête les animations)
--   RarityFx.sizeMultiplier(rarityId, mutationId?) -> number   -- à multiplier par la longueur
--
-- Réglages artistiques par palier : chaque palier garde les effets du précédent et en ajoute.

local RunService = game:GetService("RunService")

local Rarities = require(script.Parent.Parent.Data.Rarities)

local RarityFx = {}

type Tier = {
	size: number, -- multiplicateur de taille
	reflect: number?, -- reflet des écailles
	outline: boolean?, -- contour lumineux couleur de rareté
	aura: number?, -- particules autour (par seconde)
	pulse: boolean?, -- le contour respire
	glowEyes: boolean?, -- yeux et motifs lumineux
	light: number?, -- lumière autour (luminosité)
	rainbow: boolean?, -- couleurs qui tournent
}

local TIERS: { [string]: Tier } = {
	Common = { size = 1 },
	Uncommon = { size = 1, reflect = 0.12 },
	Rare = { size = 1.1, reflect = 0.15, outline = true },
	Epic = { size = 1.25, reflect = 0.2, outline = true, aura = 12, pulse = true },
	Legendary = { size = 1.45, reflect = 0.2, outline = true, aura = 24, pulse = true, glowEyes = true, light = 2 },
	Mythic = { size = 1.7, reflect = 0.25, outline = true, aura = 40, pulse = true, glowEyes = true, light = 3, rainbow = true },
	Divine = { size = 1.9, reflect = 0.3, outline = true, aura = 60, pulse = true, glowEyes = true, light = 4, rainbow = true },
	Cosmic = { size = 2.1, reflect = 0.3, outline = true, aura = 80, pulse = true, glowEyes = true, light = 5, rainbow = true },
	Secret = { size = 2.3, reflect = 0.35, outline = true, aura = 100, pulse = true, glowEyes = true, light = 6, rainbow = true },
	Abyssal = { size = 2.6, reflect = 0.4, outline = true, aura = 140, pulse = true, glowEyes = true, light = 8, rainbow = true },
}

type MutationLook = { color: Color3?, material: Enum.Material?, transparency: number?, whiten: number?, size: number? }

local MUTATIONS: { [string]: MutationLook } = {
	Golden = { color = Color3.fromRGB(255, 200, 60), material = Enum.Material.Metal },
	Albino = { whiten = 0.8 },
	Giant = { size = 1.6 },
	Spectral = { color = Color3.fromRGB(120, 230, 255), material = Enum.Material.ForceField, transparency = 0.15 },
}

function RarityFx.sizeMultiplier(rarityId: string, mutationId: string?): number
	local tier = TIERS[rarityId] or TIERS.Common
	local mutation = mutationId and MUTATIONS[mutationId]
	return tier.size * (if mutation and mutation.size then mutation.size else 1)
end

local function isEyeLike(part: BasePart): boolean
	return part.Name == "Eye" or part.Name == "Spot" or part.Name == "Stripe" or part.Name == "Line" or part.Name == "Pearl"
end

function RarityFx.apply(model: Model, rarityId: string, mutationId: string?): () -> ()
	local rarity = Rarities[rarityId]
	local tier = TIERS[rarityId] or TIERS.Common
	local color = if rarity then rarity.color else Color3.new(1, 1, 1)
	local mutation = mutationId and MUTATIONS[mutationId]
	local created: { Instance } = {}
	local connection: RBXScriptConnection? = nil

	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			if mutation then
				if mutation.color and d.Name ~= "Pupil" then
					d.Color = mutation.color
				end
				if mutation.whiten and d.Name ~= "Pupil" then
					d.Color = d.Color:Lerp(Color3.new(1, 1, 1), mutation.whiten)
				end
				if mutation.material then
					d.Material = mutation.material
				end
				if mutation.transparency then
					d.Transparency = math.max(d.Transparency, mutation.transparency)
				end
			end
			if tier.reflect then
				d.Reflectance = tier.reflect
			end
			if tier.glowEyes and isEyeLike(d) then
				d.Material = Enum.Material.Neon
			end
		end
	end
	if mutationId == "Albino" then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and d.Name == "Pupil" then
				d.Color = Color3.fromRGB(220, 40, 60)
			end
		end
	end

	local primary = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	local highlight: Highlight? = nil
	if tier.outline then
		local h = Instance.new("Highlight")
		h.Adornee = model
		h.OutlineColor = color
		h.OutlineTransparency = 0.1
		h.FillColor = color
		h.FillTransparency = 1
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = model
		highlight = h
		table.insert(created, h)
	end
	local light: PointLight? = nil
	if primary and tier.light then
		local l = Instance.new("PointLight")
		l.Color = color
		-- Plafonné : plusieurs prises extrêmes dans l'aquarium ne doivent pas teinter tout le décor.
		l.Brightness = math.min(tier.light, 1.5)
		l.Range = math.min(8 + model:GetExtentsSize().Magnitude * 0.5, 10)
		l.Parent = primary
		light = l
		table.insert(created, l)
	end
	if primary and tier.aura then
		local a = Instance.new("Attachment")
		a.Parent = primary
		local e = Instance.new("ParticleEmitter")
		e.Color = ColorSequence.new(color)
		e.LightEmission = 1
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
		e.Lifetime = NumberRange.new(0.6, 1.2)
		e.Speed = NumberRange.new(1, 3)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Rate = tier.aura
		e.Parent = a
		table.insert(created, a)
	end

	if tier.pulse or tier.rainbow then
		local start = os.clock()
		connection = RunService.Heartbeat:Connect(function()
			local t = os.clock() - start
			if highlight and tier.pulse then
				highlight.FillTransparency = 0.75 + 0.2 * math.sin(t * 3)
			end
			if tier.rainbow then
				local c = Color3.fromHSV((t * 0.25) % 1, 0.7, 1)
				if highlight then
					highlight.OutlineColor = c
					highlight.FillColor = c
				end
				if light then
					light.Color = c
				end
			end
		end)
	end

	return function()
		if connection then
			connection:Disconnect()
		end
		for _, inst in created do
			inst:Destroy()
		end
	end
end

return RarityFx
