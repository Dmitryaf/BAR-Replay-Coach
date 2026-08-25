local ReplayObservation = {}

local function finiteNumber(value)
	return type(value) == "number"
		and value == value
		and value > -math.huge
		and value < math.huge
end

local function knownEnergy(resource)
	if type(resource) ~= "table" or resource.known ~= true then
		return nil
	end
	local required = { "current", "storage", "income", "expense", "pull" }
	for i = 1, #required do
		if not finiteNumber(resource[required[i]]) then
			return nil
		end
	end
	return {
		current = resource.current,
		storage = resource.storage,
		income = resource.income,
		expense = resource.expense,
		pull = resource.pull,
	}
end

function ReplayObservation.normalize(context, raw, environment)
	if type(context) ~= "table" or type(raw) ~= "table" then
		return nil, "context or raw snapshot missing"
	end
	environment = type(environment) == "table" and environment or {}
	local mapName = type(environment.mapName) == "string" and environment.mapName or nil
	return {
		contextId = context.id,
		contextStatus = mapName and "supported" or "unknown",
		contextReason = mapName and "energy analysis available" or "map name unavailable",
		mapName = mapName,
		gameTime = finiteNumber(raw.gameTime) and raw.gameTime or nil,
		teamID = finiteNumber(raw.targetTeamID) and raw.targetTeamID or nil,
		energy = knownEnergy(raw.resources and raw.resources.energy),
	}, nil
end

return ReplayObservation
