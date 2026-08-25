local loadModule = VFS and VFS.Include or dofile
local ReplayContext = loadModule("LuaUI/Include/bar_replay_coach/replay_context.lua")
local ReplayObservation = loadModule("LuaUI/Include/bar_replay_coach/replay_observation.lua")

local context = ReplayContext.get()
local function rawEnergy()
	return {
		targetTeamID = 4,
		gameTime = 120,
		resources = { energy = {
			known = true,
			current = 100,
			storage = 1000,
			pull = 40,
			income = 50,
			expense = 35,
		} },
	}
end

describe("replay observation", function()
	it("normalizes energy on any named map", function()
		local observation = ReplayObservation.normalize(context, rawEnergy(), { mapName = "Any Map" })
		assert.are.equal("supported", observation.contextStatus)
		assert.are.equal("Any Map", observation.mapName)
		assert.are.equal(4, observation.teamID)
		assert.are.equal(100, observation.energy.current)
	end)

	it("keeps incomplete energy data unknown", function()
		local raw = rawEnergy()
		raw.resources.energy.income = nil
		local observation = ReplayObservation.normalize(context, raw, { mapName = "Any Map" })
		assert.is_nil(observation.energy)
	end)

	it("waits for replay metadata before confirming support", function()
		local observation = ReplayObservation.normalize(context, rawEnergy(), {})
		assert.are.equal("unknown", observation.contextStatus)
	end)
end)
