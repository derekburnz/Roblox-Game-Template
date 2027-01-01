--!strict
-- LiveFlags: live on/off switches, so a feature can be turned on or off in every running server within about
-- a minute, with no publish and no restart.
--
-- One switch is one file in the folder SWITCH_FOLDER beside this module (src/shared/LiveFlagSwitches/), named
-- after the switch, with what it does in a comment on top and one line of code:
--   return { default = "off" }   -- off unless the store says true (a new feature: copy exampleFeature.luau)
--   return { default = "on" }    -- on unless the store says false (a kill switch)
-- Why a file each: a list that every pull request appends to is a merge conflict every time two of them are open.
-- Nobody edits this module to add a switch.
--
-- - An "off" switch is OFF unless the store says an explicit true, so a missing entry or a broken store never
--   switches it on. New features ship this way: merged and published while off, turned on with the flags workflow,
--   with the off switch kept for instant rollback.
-- - An "on" switch is ON unless the store says an explicit false. A missing entry, a wrong type or a failed read
--   leaves it on, so a broken store can never switch the game off.
--
-- Every value is kept in one entry, ALL_ENTRY, of the DataStore named STORE (a table keyed by switch name), so one
-- read a minute covers them all. Why one entry: one read per switch per minute reached the DataStore read budget,
-- which the saves share, once a game had a few dozen switches. The flags workflow (tools/opencloud/flags.sh) writes
-- the entry; LiveFlagService reads it every CHECK_SECONDS and copies each switch to a ReplicatedStorage attribute
-- (ATTRIBUTE_PREFIX .. key), so client code can read it too.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LiveFlags = {}

LiveFlags.STORE = "GAME_PREFIX_Flags"
-- The entry that holds every switch. A switch name never has an underscore, so it can never be a switch's name.
LiveFlags.ALL_ENTRY = "_switches"
LiveFlags.ATTRIBUTE_PREFIX = "LiveFlag_"
LiveFlags.CHECK_SECONDS = 60
-- Set true on ReplicatedStorage once a server has read the switches for the first time, or gave up after
-- READY_WAIT_SECONDS. Until then every switch reads as its default.
LiveFlags.READY_ATTRIBUTE = "LiveFlagsReady"
LiveFlags.READY_WAIT_SECONDS = 8
-- Set true beside READY_ATTRIBUTE when that first read failed: every switch is still at its default. Gone once a
-- later read has answered.
LiveFlags.MISSED_ATTRIBUTE = "LiveFlagsMissed"
LiveFlags.SWITCH_FOLDER = "LiveFlagSwitches"

-- Both tables are filled below from the files in SWITCH_FOLDER, in name order. Never add a line to either.
LiveFlags.KEYS = {} :: { string }
LiveFlags.OFF_BY_DEFAULT = {} :: { [string]: boolean }

-- The folder's switches as (key, default) pairs, in name order. On a client this waits for the game to load first:
-- a switch whose file had not arrived yet would be unknown, and an unknown key reads ON. A file that does not return
-- { default = "off" | "on" } is skipped with a warning (the LiveFlags spec fails on it, so it never merges).
local function folderSwitches(): { { key: string, off: boolean } }
	local out: { { key: string, off: boolean } } = {}
	local ok, loaded = pcall(function()
		return game:IsLoaded()
	end)
	if ok and loaded == false and RunService:IsClient() then
		game.Loaded:Wait()
	end
	local parent = script.Parent
	local folder = parent and parent:FindFirstChild(LiveFlags.SWITCH_FOLDER)
	if not folder then
		return out
	end
	local entries = folder:GetChildren()
	table.sort(entries, function(a: Instance, b: Instance): boolean
		return a.Name < b.Name
	end)
	for _, entry in entries do
		if entry:IsA("ModuleScript") then
			local spec: any = (require :: any)(entry)
			local default = type(spec) == "table" and spec.default or nil
			if default == "off" or default == "on" then
				table.insert(out, { key = entry.Name, off = default == "off" })
			else
				warn(
					"LiveFlags: "
						.. entry.Name
						.. ' does not return { default = "off" } or { default = "on" }; skipped'
				)
			end
		end
	end
	return out
end

for _, switch in folderSwitches() do
	table.insert(LiveFlags.KEYS, switch.key)
	if switch.off then
		LiveFlags.OFF_BY_DEFAULT[switch.key] = true
	end
end

-- What a stored value means for a key. `stored` is whatever the store holds for it (nil when missing).
function LiveFlags.resolve(key: string, stored: unknown): boolean
	if LiveFlags.OFF_BY_DEFAULT[key] then
		return stored == true
	end
	return stored ~= false
end

-- What the ALL_ENTRY entry `all` stores for `key`: nil when `all` is not a table or has no such key.
function LiveFlags.storedIn(all: unknown, key: string): unknown
	if type(all) ~= "table" then
		return nil
	end
	return (all :: { [any]: unknown })[key]
end

-- Is the switch on right now? Works on the server and the client. Before LiveFlagService's first read the
-- attribute is missing, which gives each switch its default.
function LiveFlags.isOn(key: string): boolean
	return LiveFlags.resolve(key, ReplicatedStorage:GetAttribute(LiveFlags.ATTRIBUTE_PREFIX .. key))
end

-- Has the first store read finished? Until then isOn answers from the defaults.
--
-- The trap this guards (a live bug in the first game): the first player of a new server joins before the store has
-- answered, so code that decides something once (building a map piece at server start, whether the opening plays
-- for this join) reads the default and never undoes it. Anything that runs once calls waitReady first:
--
--	if LiveFlags.waitReady() and LiveFlags.isOn("winterProps") then
--		WinterProps.build()
--	end
--
-- Code that reads a switch every time it acts (a button press, a round start) needs no wait.
function LiveFlags.isReady(): boolean
	return ReplicatedStorage:GetAttribute(LiveFlags.READY_ATTRIBUTE) == true
end

-- Waits up to `seconds` (default READY_WAIT_SECONDS) for the first store read. Returns whether it finished; on
-- false the switches are still at their defaults, so the caller decides whether a default is safe.
function LiveFlags.waitReady(seconds: number?): boolean
	local deadline = os.clock() + (seconds or LiveFlags.READY_WAIT_SECONDS)
	while not LiveFlags.isReady() and os.clock() < deadline do
		task.wait(0.1)
	end
	return LiveFlags.isReady()
end

-- Did this server give up on its first read, with none answered since?
function LiveFlags.missed(): boolean
	return ReplicatedStorage:GetAttribute(LiveFlags.MISSED_ATTRIBUTE) == true
end

-- As waitReady, but a first read that failed does not count: waits until the store has really answered, at most
-- `seconds`. For what is worked out once per join and lost if every switch still reads off (a save's first load).
function LiveFlags.waitForAnswer(seconds: number): boolean
	local deadline = os.clock() + seconds
	while (not LiveFlags.isReady() or LiveFlags.missed()) and os.clock() < deadline do
		task.wait(0.1)
	end
	return LiveFlags.isReady() and not LiveFlags.missed()
end

return LiveFlags
