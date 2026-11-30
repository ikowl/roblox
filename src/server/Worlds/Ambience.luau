--!strict
-- Lumière, ciel, nuages et couleur de l'eau de chaque monde.
-- Réglages artistiques (pas de gameplay) : on peut les retoucher librement.
--
-- Conseil Studio (à faire une fois, ne se règle pas par script) :
-- Lighting > Technology = Future, pour les ombres des lanternes et du feu de camp.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

export type Preset = {
	clockTime: number,
	brightness: number,
	ambient: Color3,
	outdoorAmbient: Color3,
	atmosphere: { density: number, offset: number, color: Color3, decay: Color3, glare: number, haze: number },
	bloom: { intensity: number, size: number, threshold: number },
	sunRays: { intensity: number, spread: number },
	grade: { brightness: number, contrast: number, saturation: number, tint: Color3 },
	clouds: { cover: number, density: number, color: Color3 },
	water: { color: Color3, transparency: number, reflectance: number, waveSize: number, waveSpeed: number },
}

local PRESETS: { [string]: Preset } = {
	-- Fin d'après-midi dorée, eau turquoise et claire.
	StarterBay = {
		clockTime = 16.6,
		brightness = 2.6,
		ambient = Color3.fromRGB(85, 85, 100),
		outdoorAmbient = Color3.fromRGB(150, 135, 125),
		atmosphere = { density = 0.28, offset = 0.12, color = Color3.fromRGB(205, 175, 145), decay = Color3.fromRGB(105, 115, 155), glare = 0.45, haze = 1.4 },
		bloom = { intensity = 0.55, size = 26, threshold = 1.5 },
		sunRays = { intensity = 0.07, spread = 0.8 },
		grade = { brightness = 0.02, contrast = 0.1, saturation = 0.18, tint = Color3.fromRGB(255, 247, 238) },
		clouds = { cover = 0.55, density = 0.65, color = Color3.fromRGB(255, 245, 235) },
		water = { color = Color3.fromRGB(28, 145, 160), transparency = 0.8, reflectance = 0.45, waveSize = 0.12, waveSpeed = 9 },
	},
	-- Coucher de soleil rose et orangé sur la grande île, eau turquoise.
	Sunset = {
		clockTime = 17.85,
		brightness = 2.6,
		ambient = Color3.fromRGB(125, 105, 135),
		outdoorAmbient = Color3.fromRGB(215, 170, 160),
		atmosphere = { density = 0.4, offset = 0.25, color = Color3.fromRGB(255, 160, 120), decay = Color3.fromRGB(120, 90, 150), glare = 0.6, haze = 1.8 },
		bloom = { intensity = 0.7, size = 28, threshold = 1.3 },
		sunRays = { intensity = 0.12, spread = 0.9 },
		grade = { brightness = 0.02, contrast = 0.12, saturation = 0.25, tint = Color3.fromRGB(255, 235, 225) },
		clouds = { cover = 0.6, density = 0.7, color = Color3.fromRGB(255, 200, 180) },
		water = { color = Color3.fromRGB(30, 170, 190), transparency = 0.75, reflectance = 0.5, waveSize = 0.12, waveSpeed = 9 },
	},
}

local Ambience = {}

local function ensure(parent: Instance, className: string): any
	local existing = parent:FindFirstChildOfClass(className :: any)
	if existing then
		return existing
	end
	local created = Instance.new(className :: any)
	created.Parent = parent
	return created
end

function Ambience.apply(worldId: string)
	local p = PRESETS[worldId]
	if not p then
		warn(`[Ambience] pas de réglage pour {worldId}`)
		return
	end

	Lighting.ClockTime = p.clockTime
	Lighting.Brightness = p.brightness
	Lighting.Ambient = p.ambient
	Lighting.OutdoorAmbient = p.outdoorAmbient
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.GlobalShadows = true

	local atmosphere = ensure(Lighting, "Atmosphere") :: Atmosphere
	atmosphere.Density = p.atmosphere.density
	atmosphere.Offset = p.atmosphere.offset
	atmosphere.Color = p.atmosphere.color
	atmosphere.Decay = p.atmosphere.decay
	atmosphere.Glare = p.atmosphere.glare
	atmosphere.Haze = p.atmosphere.haze

	local bloom = ensure(Lighting, "BloomEffect") :: BloomEffect
	bloom.Intensity = p.bloom.intensity
	bloom.Size = p.bloom.size
	bloom.Threshold = p.bloom.threshold

	local rays = ensure(Lighting, "SunRaysEffect") :: SunRaysEffect
	rays.Intensity = p.sunRays.intensity
	rays.Spread = p.sunRays.spread

	local grade = ensure(Lighting, "ColorCorrectionEffect") :: ColorCorrectionEffect
	grade.Brightness = p.grade.brightness
	grade.Contrast = p.grade.contrast
	grade.Saturation = p.grade.saturation
	grade.TintColor = p.grade.tint

	local terrain = Workspace.Terrain
	local clouds = ensure(terrain, "Clouds") :: Clouds
	clouds.Cover = p.clouds.cover
	clouds.Density = p.clouds.density
	clouds.Color = p.clouds.color

	terrain.WaterColor = p.water.color
	terrain.WaterTransparency = p.water.transparency
	terrain.WaterReflectance = p.water.reflectance
	terrain.WaterWaveSize = p.water.waveSize
	terrain.WaterWaveSpeed = p.water.waveSpeed
end

return Ambience
