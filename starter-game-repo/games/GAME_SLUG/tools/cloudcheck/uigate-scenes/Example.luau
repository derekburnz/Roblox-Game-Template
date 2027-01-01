--!nocheck
-- Example: the starter's one window, opened through the call the game uses. Copy this file for a new window, card
-- or full screen: name the file after the scene, say in this comment which switch it shows and what it fails on,
-- and name the file in the feature's code-map file as the proof of its switch (library/_shared/code-map/).
--
-- Useful in a scene:
--   h.UI                                   the real UI module, started by setup()
--   h.flag("myFeature", true)              turn a switch on for this scene; it is put back when the scene closes
--   h.UIShim.fire(h.UIShim.eventOf(button, "Activated"))   press a button (the stand-in signals have no :Fire())
--   error("Example: the list is empty")    a script error fails the gate, so a scene can check what it opened
local h = ...

return {
	scenes = {
		{
			"Example",
			function()
				h.UI.open("Example")
			end,
		},
	},
}
