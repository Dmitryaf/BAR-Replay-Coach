local ReplayCollector = {}
ReplayCollector.__index = ReplayCollector

local function finiteNumber(value)
	return type(value) == "number"
		and value == value
		and value > -math.huge
		and value < math.huge
end

local function safeCall(fn, ...)
	if type(fn) ~= "function" then
		return false
	end

	return pcall(fn, ...)
end

local function readResource(springApi, teamID, resourceName)
	local resource = {
		known = false,
	}
	local ok, current, storage, pull, income, expense, share, sent, received, excess =
		safeCall(springApi.GetTeamResources, teamID, resourceName)
	if not ok then
		return resource
	end

	resource.known = true
	resource.current = finiteNumber(current) and current or nil
	resource.storage = finiteNumber(storage) and storage or nil
	resource.pull = finiteNumber(pull) and pull or nil
	resource.income = finiteNumber(income) and income or nil
	resource.expense = finiteNumber(expense) and expense or nil
	resource.share = finiteNumber(share) and share or nil
	resource.sent = finiteNumber(sent) and sent or nil
	resource.received = finiteNumber(received) and received or nil
	resource.excess = finiteNumber(excess) and excess or nil
	return resource
end

function ReplayCollector.new(springApi, targetTeamID)
	return setmetatable({
		spring = springApi or {},
		targetTeamID = finiteNumber(targetTeamID) and targetTeamID or nil,
	}, ReplayCollector)
end

function ReplayCollector:collect(gameTime, gameFrame)
	local snapshot = {
		targetTeamID = self.targetTeamID,
		gameTime = finiteNumber(gameTime) and gameTime or nil,
		gameFrame = finiteNumber(gameFrame) and gameFrame or nil,
		api = {
			getTeamResources = type(self.spring.GetTeamResources) == "function",
		},
	}

	if self.targetTeamID == nil then
		snapshot.reason = "target team id unavailable"
		return snapshot
	end

	snapshot.resources = {
		energy = readResource(self.spring, self.targetTeamID, "energy"),
	}
	return snapshot
end

return ReplayCollector
