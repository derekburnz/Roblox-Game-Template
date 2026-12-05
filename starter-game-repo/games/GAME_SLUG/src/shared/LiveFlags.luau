--!strict
-- LiveFlags: live on/off switches, so a feature can be turned on or off in every running server within about
-- a minute, with no publish and no restart. Each switch is one boolean entry in the DataStore named STORE.
-- The flags workflow (tools/opencloud/flags.sh) writes them; LiveFlagService reads them every CHECK_SECONDS
-- and copies each to a ReplicatedStorage attribute (ATTRIBUTE_PREFIX .. key) so client code can read it too.
--
-- Two kinds of switch:
-- - A plain key in KEYS is ON unless the store says an explicit false. A missing entry, a wrong type or a
--   failed read leaves it on, so a broken store can never switch the game off. Use it as a kill switch.
-- - A key also listed in OFF_BY_DEFAULT is OFF unless the store says an explicit true, so a missing entry or
--   a broken store never switches it on. New features ship this way: merged and published while off, then
--   turned on with the flags workflow, with the off switch kept for instant rollback.
--
-- Keep one key per line in the shape below: flags.sh reads the names straight from this file.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LiveFlags = {}

LiveFlags.STORE = "GAME_PREFIX_Flags"
LiveFlags.ATTRIBUTE_PREFIX = "LiveFlag_"
-- Set to true by LiveFlagService once its first store read has finished (or failed for good).
LiveFlags.READY_ATTRIBUTE = "LiveFlagsReady"
LiveFlags.CHECK_SECONDS = 60

LiveFlags.KEYS = {
	"exampleFeature", -- an example to copy: say what the switch does and which module reads it; off by default
}

LiveFlags.OFF_BY_DEFAULT = {
	exampleFeature = true,
} :: { [string]: boolean }

-- What a stored value means for a key. `stored` is whatever the DataStore returned (nil when missing).
function LiveFlags.resolve(key: string, stored: unknown): boolean
	if LiveFlags.OFF_BY_DEFAULT[key] then
		return stored == true
	end
	return stored ~= false
end

-- Is the switch on right now? Works on the server and the client. Before LiveFlagService's first read the
-- attribute is missing, which gives each switch its default.
function LiveFlags.isOn(key: string): boolean
	return LiveFlags.resolve(key, ReplicatedStorage:GetAttribute(LiveFlags.ATTRIBUTE_PREFIX .. key))
end

-- Has the first store read finished? Until then isOn answers from the defaults.
--
-- The trap this guards (first game, a live bug): a plain switch is ON by default. If it is OFF in the store, isOn
-- still says true for the first second or two of every new server, so code that runs once at server start (building
-- a map piece, spawning an event prop) does the wrong thing and never undoes it. Anything that runs once at start
-- and reads a plain switch calls waitReady first:
--
--	if LiveFlags.waitReady(10) and LiveFlags.isOn("winterProps") then
--		WinterProps.build()
--	end
--
-- Code that reads a switch every time it acts (a button press, a round start) needs no wait.
function LiveFlags.isReady(): boolean
	return ReplicatedStorage:GetAttribute(LiveFlags.READY_ATTRIBUTE) == true
end

-- Waits up to timeoutSeconds for the first store read. Returns whether it finished; on false the switches are
-- still at their defaults, so the caller decides whether a default is safe for what it is about to do.
function LiveFlags.waitReady(timeoutSeconds: number): boolean
	local deadline = os.clock() + timeoutSeconds
	while not LiveFlags.isReady() and os.clock() < deadline do
		task.wait(0.1)
	end
	return LiveFlags.isReady()
end

return LiveFlags
