--!strict
-- Vignette d'une prise : modèle 3D si l'art du jeu est disponible (Shared/Art/FishArt), sinon un pictogramme.
-- Thumb.create(parent, catchId, discovered) -> Frame (à dimensionner par l'appelant)
-- Non découverte : silhouette sombre.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lookup = require(Shared.Data.Lookup)
local Rarities = require(Shared.Data.Rarities)
local Kit = require(script.Parent.Kit)
local Icons = require(script.Parent.Icons)

local Thumb = {}

local RunService = game:GetService("RunService")

-- Caméra de chaque vignette : sert à faire tourner la prise quand on survole la carte.
local rigs: { [Frame]: { camera: Camera, center: Vector3, offset: Vector3 } } = setmetatable({}, { __mode = "k" }) :: any

local ICONS: { [string]: string } = { Fish = "fish", Junk = "bag", Treasure = "crate", Creature = "shrimp", Event = "star" }

-- L'art peut ne pas être là (autre branche) : on l'utilise seulement s'il existe.
local function loadFishArt(): any?
	local art = Shared:FindFirstChild("Art")
	local module = art and art:FindFirstChild("FishArt")
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok then
			return result
		end
	end
	return nil
end

local fishArt: any? = loadFishArt()

local function fillViewport(viewport: ViewportFrame, catchId: string, discovered: boolean): (boolean, Camera?, Vector3?, Vector3?)
	if not fishArt then
		return false, nil, nil, nil
	end
	local ok, model = pcall(function()
		return fishArt.build(catchId, 4)
	end)
	if not ok or not model then
		return false, nil, nil, nil
	end
	if not discovered then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.Color = Color3.fromRGB(10, 16, 28)
				d.Material = Enum.Material.SmoothPlastic
				if d:IsA("MeshPart") then
					d.TextureID = ""
				end
			elseif d:IsA("Decal") or d:IsA("Texture") then
				d:Destroy()
			end
		end
	end
	model.Parent = viewport
	local box, size = model:GetBoundingBox()
	local extent = math.max(size.X, size.Y, size.Z)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 35
	-- Les prises plates (raie) vues de profil ne sont qu'un trait : on monte la caméra pour les voir de dessus.
	local flat = size.Y < 0.25 * math.max(size.X, size.Z)
	local offset = Vector3.new(extent * 0.8, extent * (if flat then 1.1 else 0.35), extent * 0.9)
	camera.CFrame = CFrame.lookAt(box.Position + offset, box.Position)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	return true, camera, box.Position, offset
end

function Thumb.create(parent: Instance, catchId: string, discovered: boolean): Frame
	local catch = Lookup.Catches[catchId]
	local rarity = catch and Rarities[catch.rarity]
	local tint = if rarity and discovered then rarity.color else Kit.colors.sea
	local frame = Kit.frame(parent, { Name = "Thumb", BackgroundColor3 = Kit.colors.night, Size = UDim2.fromOffset(80, 80) })
	Kit.corner(frame, 10)
	local glow = Kit.frame(frame, { BackgroundColor3 = tint, BackgroundTransparency = 0.7, Size = UDim2.fromScale(1, 1) })
	Kit.corner(glow, 10)
	Kit.gradient(glow, tint, Kit.colors.night)

	local viewport = Kit.new("ViewportFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		LightColor = Color3.new(1, 1, 1),
		Ambient = Color3.fromRGB(190, 190, 200),
		Parent = frame,
	}) :: ViewportFrame
	local filled, camera, center, offset = fillViewport(viewport, catchId, discovered)
	if filled and camera and center and offset then
		rigs[frame] = { camera = camera, center = center, offset = offset }
	else
		viewport:Destroy()
		if discovered then
			local holder = Kit.frame(frame, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.62, 0.62), BackgroundTransparency = 1 })
			Kit.new("UIAspectRatioConstraint", { Parent = holder })
			local icon = Icons.create(holder, ICONS[if catch then catch.kind else "Fish"] or "fish", 48)
			icon.Size = UDim2.fromScale(1, 1)
		else
			Kit.text(frame, {
				Size = UDim2.fromScale(1, 1),
				Text = "?",
				TextXAlignment = Enum.TextXAlignment.Center,
				TextScaled = true,
				Font = Kit.fonts.title,
				TextColor3 = Kit.colors.muted,
			})
			Kit.new("UITextSizeConstraint", { MaxTextSize = 44, Parent = frame:FindFirstChildWhichIsA("TextLabel") })
		end
	end
	return frame
end

-- Fait tourner la prise de la vignette tant que la souris survole `target` (en général la carte).
function Thumb.spinOnHover(thumb: Frame, target: GuiObject)
	local rig = rigs[thumb]
	if not rig then
		return
	end
	local connection: RBXScriptConnection? = nil
	local angle = 0
	target.MouseEnter:Connect(function()
		if connection then
			return
		end
		connection = RunService.Heartbeat:Connect(function(dt)
			angle += dt * 1.8
			local rotated = CFrame.Angles(0, angle, 0):VectorToWorldSpace(rig.offset)
			rig.camera.CFrame = CFrame.lookAt(rig.center + rotated, rig.center)
		end)
	end)
	target.MouseLeave:Connect(function()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		angle = 0
		rig.camera.CFrame = CFrame.lookAt(rig.center + rig.offset, rig.center)
	end)
end

return Thumb
