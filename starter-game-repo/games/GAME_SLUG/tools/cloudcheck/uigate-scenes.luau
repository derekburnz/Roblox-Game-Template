--!nocheck
--[[
	uigate-scenes: what the UI gate (uigate.mjs) opens on each screen size. Called with (UIShim) from ui-shim.luau.

	setup() starts the real UI the way Controllers/UIController does. Give it a player chosen to stress the
	layout once the game has state (the longest numbers and names, full lists).

	A scene is a file of its own in uigate-scenes/ (next to this file), never a line in a list here: two pull
	requests that each add a scene then never edit the same file. uigate.mjs loads each file in name order once
	this file has run and calls Scenes.add with what it returns. A file is called with the helpers table `h` and
	returns
	  { scenes = { { "Name", function() ... end }, ... }, close = function() ... end }
	`close` is optional: it puts back what its scenes changed, after the Scenes.close below. Switches need none:
	every switch a scene set with h.flag is put back when the scene closes. Read the UI as h.UI inside a scene (it
	exists once setup has run). Copy uigate-scenes/Example.luau.
]]

local UIShim = ...

local Scenes = {}

local UI

-- Turn a switch on or off for the scene that is open (LiveFlags reads this attribute). Put back by Scenes.close.
local flagged = {}
local function flag(name, on)
	flagged[name] = true
	game:GetService("ReplicatedStorage"):SetAttribute("LiveFlag_" .. name, on)
end

function Scenes.setup()
	UI = UIShim.require("StarterPlayer.StarterPlayerScripts.Client.UI")
	UI.init()
end

local SCENES = {}
Scenes.names = {}

local addedCloses = {}

function Scenes.helpers()
	return setmetatable({
		UIShim = UIShim,
		flag = flag,
	}, {
		__index = function(_, key)
			if key == "UI" then
				return UI
			end
			error("uigate scene file: no helper " .. tostring(key))
		end,
	})
end

function Scenes.add(file, entry)
	if type(entry) ~= "table" or type(entry.scenes) ~= "table" then
		error("uigate: " .. tostring(file) .. " must return { scenes = { { name, open }, ... } }")
	end
	for _, scene in entry.scenes do
		for _, other in SCENES do
			if other[1] == scene[1] then
				error("uigate: " .. tostring(file) .. " names scene " .. tostring(scene[1]) .. " a second time")
			end
		end
		table.insert(SCENES, scene)
		table.insert(Scenes.names, scene[1])
	end
	if entry.close then
		table.insert(addedCloses, entry.close)
	end
end

function Scenes.open(name)
	for _, scene in SCENES do
		if scene[1] == name then
			scene[2]()
			return
		end
	end
	error("uigate: no scene " .. tostring(name))
end

function Scenes.close()
	UI.closeAll()
	for _, close in addedCloses do
		close()
	end
	local storage = game:GetService("ReplicatedStorage")
	for name in flagged do
		storage:SetAttribute("LiveFlag_" .. name, nil)
	end
	table.clear(flagged)
end

return Scenes
