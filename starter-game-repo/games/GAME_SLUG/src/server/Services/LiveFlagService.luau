--!strict
-- LiveFlagService: reads the live switches from their DataStore every LiveFlags.CHECK_SECONDS and copies each
-- to a ReplicatedStorage attribute. A failed read keeps what the server had; while the first one has not worked yet
-- it is tried again every MISSED_RETRY_SECONDS (LiveFlags.missed). Studio uses its own store name, so a test in
-- Studio can never flip a switch for live players.
-- Budget: one DataStore read a minute per server for every switch, from the entry LiveFlags.ALL_ENTRY.
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveFlags = require(Shared:WaitForChild("LiveFlags"))

local LiveFlagService = {}

local FIRST_RETRY_SECONDS = 1 -- between tries of a failed first read, inside LiveFlags.READY_WAIT_SECONDS
local MISSED_RETRY_SECONDS = 3 -- between tries after that, until the store has answered once

local function publish(key: string, stored: unknown)
	ReplicatedStorage:SetAttribute(
		LiveFlags.ATTRIBUTE_PREFIX .. key,
		LiveFlags.resolve(key, stored)
	)
end

-- Reads the entry that holds every switch and publishes them all. Returns whether the store answered. A store with
-- no such entry yet has answered: every switch is at its default.
local function readAll(store: DataStore): boolean
	local ok, value = pcall(function()
		return store:GetAsync(LiveFlags.ALL_ENTRY)
	end)
	if not ok then
		return false
	end
	for _, key in LiveFlags.KEYS do
		publish(key, LiveFlags.storedIn(value, key))
	end
	return true
end

-- The first read is marked done when the answer is in, or after READY_WAIT_SECONDS. One failed read would leave
-- every switch at its default for a minute, so a blip is tried again while there is time.
local function firstRead(store: DataStore)
	local deadline = os.clock() + LiveFlags.READY_WAIT_SECONDS
	local answered = readAll(store)
	while not answered and os.clock() + FIRST_RETRY_SECONDS < deadline do
		task.wait(FIRST_RETRY_SECONDS)
		answered = readAll(store)
	end
	if not answered and not RunService:IsStudio() then
		-- not in Studio, where a place without API access never gets an answer
		ReplicatedStorage:SetAttribute(LiveFlags.MISSED_ATTRIBUTE, true)
	end
	ReplicatedStorage:SetAttribute(LiveFlags.READY_ATTRIBUTE, true)
end

function LiveFlagService.Init(_services: { [string]: any })
	-- Every switch starts at its default, so code can read the attributes before the first store read.
	for _, key in LiveFlags.KEYS do
		publish(key, nil)
	end
end

function LiveFlagService.Start()
	local name = LiveFlags.STORE
	if RunService:IsStudio() then
		name ..= "_dev"
	end
	local ok, store = pcall(function()
		return DataStoreService:GetDataStore(name)
	end)
	if not ok then
		warn(`LiveFlagService: no DataStore ({store}); every switch stays at its default`)
		ReplicatedStorage:SetAttribute(LiveFlags.READY_ATTRIBUTE, true) -- the defaults are final
		return
	end
	firstRead(store)
	while true do
		local missed = LiveFlags.missed()
		task.wait(if missed then MISSED_RETRY_SECONDS else LiveFlags.CHECK_SECONDS)
		if readAll(store) and missed then
			ReplicatedStorage:SetAttribute(LiveFlags.MISSED_ATTRIBUTE, nil)
		end
	end
end

return LiveFlagService
