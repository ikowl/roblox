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
	-- Grand jour chaud et coloré : ciel bleu franc, lumière dorée, mer bleu profond (turquoise sur les hauts-fonds).
	StarterBay = {
		clockTime = 14.8,
		brightness = 3,
		ambient = Color3.fromRGB(118, 118, 140),
		outdoorAmbient = Color3.fromRGB(165, 160, 160),
		atmosphere = { density = 0.22, offset = 0.1, color = Color3.fromRGB(188, 214, 240), decay = Color3.fromRGB(110, 150, 210), glare = 0.3, haze = 0.9 },
		bloom = { intensity = 0.45, size = 24, threshold = 1.6 },
		sunRays = { intensity = 0.05, spread = 0.8 },
		grade = { brightness = 0.02, contrast = 0.08, saturation = 0.3, tint = Color3.fromRGB(255, 248, 238) },
		clouds = { cover = 0.45, density = 0.6, color = Color3.fromRGB(255, 248, 240) },
		water = { color = Color3.fromRGB(14, 104, 196), transparency = 0.55, reflectance = 0.35, waveSize = 0.1, waveSpeed = 8 },
	},
	-- Grande île : belle journée lumineuse, ciel bleu franc et couleurs très saturées (herbe vive, lac bleu, arbres roses et orange).
	-- Appliquée par Worlds/Island seulement quand l'île est le point d'arrivée (Plots.spawnOnNewIsland), pour ne pas changer la Baie.
	Island = {
		clockTime = 13.6,
		brightness = 3.1,
		ambient = Color3.fromRGB(128, 132, 152),
		outdoorAmbient = Color3.fromRGB(176, 174, 172),
		atmosphere = { density = 0.2, offset = 0.12, color = Color3.fromRGB(184, 214, 244), decay = Color3.fromRGB(104, 150, 214), glare = 0.25, haze = 0.7 },
		bloom = { intensity = 0.4, size = 24, threshold = 1.6 },
		sunRays = { intensity = 0.06, spread = 0.8 },
		grade = { brightness = 0.02, contrast = 0.1, saturation = 0.4, tint = Color3.fromRGB(255, 250, 240) },
		clouds = { cover = 0.4, density = 0.55, color = Color3.fromRGB(255, 252, 248) },
		water = { color = Color3.fromRGB(20, 128, 210), transparency = 0.55, reflectance = 0.35, waveSize = 0.1, waveSpeed = 8 },
	},
	-- Coucher de soleil rose et orangé, eau turquoise (disponible, plus utilisé par la grande île).
	Sunset = {
		clockTime = 17.5,
		brightness = 2.9,
		ambient = Color3.fromRGB(150, 135, 155),
		outdoorAmbient = Color3.fromRGB(230, 195, 175),
		atmosphere = { density = 0.28, offset = 0.2, color = Color3.fromRGB(255, 185, 140), decay = Color3.fromRGB(140, 110, 170), glare = 0.5, haze = 1.1 },
		bloom = { intensity = 0.6, size = 28, threshold = 1.4 },
		sunRays = { intensity = 0.1, spread = 0.9 },
		grade = { brightness = 0.04, contrast = 0.1, saturation = 0.38, tint = Color3.fromRGB(255, 238, 228) },
		clouds = { cover = 0.55, density = 0.7, color = Color3.fromRGB(255, 205, 190) },
		water = { color = Color3.fromRGB(75, 170, 190), transparency = 0.7, reflectance = 0.5, waveSize = 0.12, waveSpeed = 9 },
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
