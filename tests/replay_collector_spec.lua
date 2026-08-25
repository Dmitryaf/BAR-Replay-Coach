local loadModule = VFS and VFS.Include or dofile
local ReplayCollector = loadModule("LuaUI/Include/bar_replay_coach/replay_collector.lua")

describe("replay collector", function()
	it("reads energy for the configured team only", function()
		local requestedTeamID, requestedResource
		local spring = {
			GetTeamResources = function(teamID, resourceName)
				requestedTeamID, requestedResource = teamID, resourceName
				return 200, 1000, 80, 50, 40, 0.99, 0, 0, 0
			end,
		}
		local snapshot = ReplayCollector.new(spring, 4):collect(120, 3600)
		assert.are.equal(4, requestedTeamID)
		assert.are.equal("energy", requestedResource)
		assert.are.equal(200, snapshot.resources.energy.current)
		assert.are.equal(true, snapshot.resources.energy.known)
	end)

	it("does not fall back when the selected team is missing", function()
		local called = false
		local snapshot = ReplayCollector.new({
			GetTeamResources = function() called = true end,
		}, nil):collect(5, 150)
		assert.are.equal("target team id unavailable", snapshot.reason)
		assert.are.equal(false, called)
	end)

	it("keeps energy unknown when the BAR API fails", function()
		local snapshot = ReplayCollector.new({
			GetTeamResources = function() error("not visible") end,
		}, 4):collect(5, 150)
		assert.are.equal(false, snapshot.resources.energy.known)
	end)
end)
