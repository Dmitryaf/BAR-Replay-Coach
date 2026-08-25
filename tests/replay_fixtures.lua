local Fixtures = {}

local GOOD_ENERGY = { current = 500, storage = 1000, pull = 40, income = 60, expense = 35 }
local BAD_ENERGY = { current = 50, storage = 1000, pull = 100, income = 20, expense = 20 }

local function copy(value)
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = copy(item) end
	return result
end

function Fixtures.observation(gameTime, overrides)
	overrides = type(overrides) == "table" and overrides or {}
	local energy = copy(overrides.energy or GOOD_ENERGY)
	if overrides.energy == false then energy = nil end
	return {
		contextId = "energy_replay_v1",
		contextStatus = overrides.contextStatus or "supported",
		contextReason = overrides.contextReason or "energy analysis available",
		mapName = overrides.mapName or "Any Map",
		gameTime = gameTime,
		teamID = overrides.teamID or 1,
		energy = energy,
	}
end

function Fixtures.goodEnergy() return copy(GOOD_ENERGY) end
function Fixtures.badEnergy() return copy(BAD_ENERGY) end

return Fixtures
