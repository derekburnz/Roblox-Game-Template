--!strict
return function()
	local LiveFlags = require(game:GetService("ReplicatedStorage").Shared.LiveFlags)
	-- WaitForChild and not a dotted path: the type checker's tree does not know the switch folder
	local switchFolder =
		game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("LiveFlagSwitches")

	describe("LiveFlags.resolve", function()
		it("keeps an unknown or on-by-default switch on unless the store says false", function()
			expect(LiveFlags.resolve("someKillSwitch", nil)).to.equal(true)
			expect(LiveFlags.resolve("someKillSwitch", "junk")).to.equal(true)
			expect(LiveFlags.resolve("someKillSwitch", false)).to.equal(false)
		end)

		it("keeps an off-by-default switch off unless the store says true", function()
			expect(LiveFlags.resolve("exampleFeature", nil)).to.equal(false)
			expect(LiveFlags.resolve("exampleFeature", 1)).to.equal(false)
			expect(LiveFlags.resolve("exampleFeature", true)).to.equal(true)
		end)
	end)

	describe("LiveFlags.storedIn", function()
		it("reads a switch from the one entry, and nil from anything else", function()
			expect(LiveFlags.storedIn({ exampleFeature = true }, "exampleFeature")).to.equal(true)
			expect(LiveFlags.storedIn({ other = true }, "exampleFeature")).to.equal(nil)
			expect(LiveFlags.storedIn(nil, "exampleFeature")).to.equal(nil)
			expect(LiveFlags.storedIn("junk", "exampleFeature")).to.equal(nil)
		end)
	end)

	describe("the switch files", function()
		it("gives every file in LiveFlagSwitches a key, in name order", function()
			local files = {}
			for _, entry in switchFolder:GetChildren() do
				table.insert(files, entry.Name)
			end
			table.sort(files)
			expect(#files > 0).to.equal(true)
			expect(#LiveFlags.KEYS).to.equal(#files)
			for index, name in files do
				expect(LiveFlags.KEYS[index]).to.equal(name)
			end
		end)

		it(
			"names every switch in letters and digits only, so none can be the one entry's name",
			function()
				for _, key in LiveFlags.KEYS do
					expect(string.match(key, "^[A-Za-z0-9]+$") ~= nil).to.equal(true)
					expect(key ~= LiveFlags.ALL_ENTRY).to.equal(true)
				end
			end
		)

		it("lists every off-by-default key in KEYS", function()
			for key in LiveFlags.OFF_BY_DEFAULT do
				expect(table.find(LiveFlags.KEYS, key) ~= nil).to.equal(true)
			end
			expect(LiveFlags.OFF_BY_DEFAULT.exampleFeature).to.equal(true)
		end)

		it("names the ready and missed attributes apart from the switch attributes", function()
			for _, name in { LiveFlags.READY_ATTRIBUTE, LiveFlags.MISSED_ATTRIBUTE } do
				expect(
					string.sub(name, 1, #LiveFlags.ATTRIBUTE_PREFIX) ~= LiveFlags.ATTRIBUTE_PREFIX
				).to.equal(true)
			end
		end)
	end)
end
