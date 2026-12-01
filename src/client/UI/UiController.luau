--!strict
-- Démarre toute l'interface : HUD, boutons de menu et raccourcis, fenêtres, tutoriel.
-- Appelé par init.client.luau après FishingController (qui crée le HUD).

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Workspace = game:GetService("Workspace")
local Daily = require(ReplicatedStorage:WaitForChild("Shared").Util.Daily)
local Aquarium = require(ReplicatedStorage:WaitForChild("Shared").Util.Aquarium)

local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Menus = require(script.Parent.Menus)
local KitchenPanel = require(script.Parent.KitchenPanel)
local AbilityGauge = require(script.Parent.AbilityGauge)
local Remotes = require(ReplicatedStorage:WaitForChild("Shared").Net.Remotes)
local TutorialController = require(script.Parent.TutorialController)

local DataController = require(script.Parent.Parent.Controllers.DataController)

local InventoryMenu = require(script.Parent.Menus.InventoryMenu)
local ShopMenu = require(script.Parent.Menus.ShopMenu)
local CratesMenu = require(script.Parent.Menus.CratesMenu)
local CodexMenu = require(script.Parent.Menus.CodexMenu)
local ClassesMenu = require(script.Parent.Menus.ClassesMenu)
local DailyMenu = require(script.Parent.Menus.DailyMenu)
local PremiumMenu = require(script.Parent.Menus.PremiumMenu)
local CompanionsMenu = require(script.Parent.Menus.CompanionsMenu)

local UiController = {}

local c = Kit.colors

-- id, menu, touche, libellé court, icône et couleur du bouton (maquette d'Arthur)
local LAYOUT: { { id: string, menu: any, key: Enum.KeyCode, label: string, icon: string, color: Color3 } } = {
	{ id = "Inventory", menu = InventoryMenu.menu, key = Enum.KeyCode.Q, label = "Aquarium", icon = "fish", color = Color3.fromRGB(240, 140, 40) },
	{ id = "Shop", menu = ShopMenu.menu, key = Enum.KeyCode.B, label = "Boutique", icon = "shop", color = Color3.fromRGB(70, 170, 60) },
	{ id = "Codex", menu = CodexMenu.menu, key = Enum.KeyCode.C, label = "Livre de pêche", icon = "book", color = Color3.fromRGB(50, 110, 210) },
	{ id = "Classes", menu = ClassesMenu.menu, key = Enum.KeyCode.K, label = "Personnage", icon = "captain", color = Color3.fromRGB(130, 70, 190) },
	{ id = "Crates", menu = CratesMenu.menu, key = Enum.KeyCode.V, label = "Crates", icon = "crate", color = Color3.fromRGB(215, 120, 50) },
	{ id = "Companions", menu = CompanionsMenu.menu, key = Enum.KeyCode.N, label = "Compagnons", icon = CompanionsMenu.menu.icon, color = Color3.fromRGB(40, 170, 170) },
	{ id = "Daily", menu = DailyMenu.menu, key = Enum.KeyCode.G, label = "Cadeau", icon = "gift", color = Color3.fromRGB(225, 85, 65) },
	{ id = "Premium", menu = PremiumMenu.menu, key = Enum.KeyCode.P, label = "Premium", icon = "crown", color = Color3.fromRGB(200, 55, 70) },
}

local function updateBadges(data: any)
	if data.dailyStreak ~= nil then
		local status = Daily.status(data, Workspace:GetServerTimeNow())
		Hud.setBadge("Daily", if status.canClaim then "!" else nil, c.good)
	end
	local count = #data.inventory
	local max = Aquarium.capacity(data.aquariumLevel or 1)
	if count >= max then
		Hud.setBadge("Inventory", "PLEIN", c.bad)
	elseif count > 0 then
		Hud.setBadge("Inventory", tostring(count), c.foam)
	else
		Hud.setBadge("Inventory", nil)
	end
end

function UiController.start()
	local gui = Hud.getGui()
	Menus.init(gui, DataController.get)
	AbilityGauge.create(gui)

	for _, entry in LAYOUT do
		Menus.register(entry.menu)
		Hud.addMenuButton(entry.id, entry.icon, entry.label, string.sub(entry.key.Name, 1, 1), entry.color, function()
			Menus.toggle(entry.id)
		end)
	end

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or UserInputService:GetFocusedTextBox() then
			return
		end
		for _, entry in LAYOUT do
			if input.KeyCode == entry.key then
				Menus.toggle(entry.id)
				return
			end
		end
	end)

	local function refresh()
		local data = DataController.get()
		if data then
			Hud.setStats(data)
			updateBadges(data)
			AbilityGauge.refresh(data)
			Menus.refresh(data)
		end
	end
	DataController.changed:Connect(refresh)
	refresh()

	-- Une seule fenêtre à la fois : ouvrir un menu ferme le plan de travail, et inversement.
	Menus.opened:Connect(function()
		if KitchenPanel.isOpen() then
			KitchenPanel.hide()
		end
	end)
	Remotes.event("OpenKitchen").OnClientEvent:Connect(function()
		Menus.close()
	end)

	TutorialController.start(gui, DataController.get, DataController.changed)

	-- Nouveau jour passé pendant que le jeu est ouvert : la pastille « ! » se remet toute seule.
	task.spawn(function()
		while true do
			task.wait(30)
			local data = DataController.get()
			if data then
				updateBadges(data)
			end
		end
	end)

	-- Au lancement, la récompense du jour s'ouvre toute seule (une fois, après le tutoriel).
	-- On attend la fin du tutoriel et qu'aucune fenêtre ne soit ouverte ; on abandonne si le cadeau est déjà pris.
	task.spawn(function()
		task.wait(3)
		while true do
			local data = DataController.get()
			if data and data.dailyStreak ~= nil then
				if not Daily.status(data, Workspace:GetServerTimeNow()).canClaim then
					return
				end
				if data.tutorialStep == "Done" and not Menus.current() and not KitchenPanel.isOpen() then
					Menus.open("Daily")
					return
				end
			end
			task.wait(2)
		end
	end)
end

return UiController
