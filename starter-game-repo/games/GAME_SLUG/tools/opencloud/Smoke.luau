-- Engine smoke test for the game, run by tools/opencloud/run-luau.sh against a Saved version of the place
-- (.github/workflows/publish.yml). A Luau Execution task runs in a real Roblox server, but the place's own
-- scripts do not run and physics is off. So this does by hand what Main.server.luau does first: require every
-- shared and server ModuleScript, Services are not started, so no
-- DataStore session opens and no player is needed. Any error fails the task.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local started = os.clock()
local loaded = 0
local failures = {}

local function requireAll(root)
	for _, item in root:GetDescendants() do
		if item:IsA("ModuleScript") then
			local ok, err = pcall(require, item)
			if ok then
				loaded += 1
			else
				table.insert(failures, string.format("%s: %s", item:GetFullName(), tostring(err)))
			end
		end
	end
end

local Shared = ReplicatedStorage:FindFirstChild("Shared")
local Server = ServerScriptService:FindFirstChild("Server")
assert(
	Shared ~= nil and Server ~= nil,
	"the place has no ReplicatedStorage.Shared or ServerScriptService.Server"
)

requireAll(Shared)
requireAll(Server)
if #failures > 0 then
	error(
		string.format(
			"%d of %d modules failed to load:\n%s",
			#failures,
			loaded + #failures,
			table.concat(failures, "\n")
		)
	)
end

-- Add a check of your own here once the world exists, for example: build the map the way Main.server.luau does and
-- assert it has at least one spawn. Keep it read-only: DataStore calls in a task are real.

local summary = string.format(
	"[GAME_PREFIX] engine smoke ok in %.2fs: %d modules",
	os.clock() - started,
	loaded
)
print(summary)
return summary
