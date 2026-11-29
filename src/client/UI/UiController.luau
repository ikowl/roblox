--!strict
-- Démarre toute l'interface : HUD, boutons de menu et raccourcis, fenêtres, tutoriel.
-- Appelé par init.client.luau après FishingController (qui crée le HUD).

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Aquarium = require(ReplicatedStorage:WaitForChild("Shared").Util.Aquarium)

local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Menus = require(script.Parent.Menus)
local KitchenPanel = require(script.Parent.KitchenPanel)
local Remotes = require(ReplicatedStorage:WaitForChild("Shared").Net.Remotes)
local TutorialController = require(script.Parent.TutorialController)

local DataController = require(script.Parent.Parent.Controllers.DataController)

local InventoryMenu = require(script.Parent.Menus.InventoryMenu)
local ShopMenu = require(script.Parent.Menus.ShopMenu)
local CratesMenu = require(script.Parent.Menus.CratesMenu)
local CodexMenu = require(script.Parent.Menus.CodexMenu)
local ClassesMenu = require(script.Parent.Menus.ClassesMenu)

local UiController = {}

local c = Kit.colors

-- id, menu, touche, libellé court du bouton
local LAYOUT: { { id: string, menu: any, key: Enum.KeyCode, label: string } } = {
	{ id = "Inventory", menu = InventoryMenu.menu, key = Enum.KeyCode.Q, label = "Aquarium" },
	{ id = "Shop", menu = ShopMenu.menu, key = Enum.KeyCode.B, label = "Boutique" },
	{ id = "Crates", menu = CratesMenu.menu, key = Enum.KeyCode.V, label = "Crates" },
	{ id = "Codex", menu = CodexMenu.menu, key = Enum.KeyCode.C, label = "Codex" },
	{ id = "Classes", menu = ClassesMenu.menu, key = Enum.KeyCode.K, label = "Classes" },
}

local function updateBadges(data: any)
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

	for _, entry in LAYOUT do
		Menus.register(entry.menu)
		Hud.addMenuButton(entry.id, entry.menu.icon, entry.label, string.sub(entry.key.Name, 1, 1), entry.menu.accent, function()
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
end

return UiController
