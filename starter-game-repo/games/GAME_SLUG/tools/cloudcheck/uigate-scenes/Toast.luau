--!nocheck
-- Toast: the longest notice the game shows, so the gate sees it at every screen size.
local h = ...

return {
	scenes = {
		{
			"Toast",
			function()
				h.UI.toast("This server updates in 10 minutes. Your progress is saved.", "info")
			end,
		},
	},
}
