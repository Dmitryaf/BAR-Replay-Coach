local ReplaySession = {}
ReplaySession.__index = ReplaySession

local function finiteNumber(value)
	return type(value) == "number"
		and value == value
		and value > -math.huge
		and value < math.huge
end

function ReplaySession.new(context, dependencies)
	assert(type(context) == "table", "replay context is required")
	assert(type(dependencies) == "table", "replay dependencies are required")
	local self = setmetatable({ context = context, dependencies = dependencies }, ReplaySession)
	self:reset("initialized")
	return self
end

function ReplaySession:reset(reason)
	self.history = self.dependencies.HistoryBuffer.new(240)
	self.energyDetector = self.dependencies.EnergyStall.new(self.context.energy)
	self.intervalTracker = self.dependencies.EnergyIntervalTracker.new(
		self.context.thresholds.shortageIntervalDuration
	)
	self.teamID = nil
	self.lastGameTime = nil
	self.sampleCount = 0
	self.supportedSamples = 0
	self.unknownSamples = 0
	self.contextStatus = "unknown"
	self.contextReason = "no observations"
	self.contextConfirmed = false
	self.mapName = nil
	self.finished = false
	self.lastResetReason = reason
end

function ReplaySession:updateEnergy(observation)
	if type(observation.energy) ~= "table" then
		self.unknownSamples = self.unknownSamples + 1
		self.intervalTracker:update(nil, observation.gameTime)
		return
	end
	local sample = { gameTime = observation.gameTime, energy = observation.energy }
	self.history:push(sample)
	local diagnostic = self.energyDetector:evaluate(sample, self.history)
	if diagnostic.state == "active" or diagnostic.state == "resolving" then
		self.intervalTracker:update(true, observation.gameTime, {
			startedAt = observation.gameTime - diagnostic.shortageDuration,
			evidence = {
				storageRatio = diagnostic.storageRatio,
				deficit = diagnostic.deficit,
			},
		})
	elseif diagnostic.state == "resolved" then
		self.intervalTracker:update(false, observation.gameTime, {
			endedAt = observation.gameTime - self.context.energy.resolveDuration,
		})
	elseif diagnostic.state == "unknown" then
		self.unknownSamples = self.unknownSamples + 1
		self.intervalTracker:update(nil, observation.gameTime)
	else
		self.intervalTracker:update(false, observation.gameTime)
	end
end

function ReplaySession:record(observation)
	if self.finished then
		return nil, "analysis session finished"
	end
	if type(observation) ~= "table"
		or not finiteNumber(observation.teamID)
		or not finiteNumber(observation.gameTime)
	then
		return nil, "observation identity or time missing"
	end

	local resetReason = nil
	if self.teamID ~= nil and self.teamID ~= observation.teamID then
		self:reset("team_changed")
		resetReason = "team_changed"
	elseif self.lastGameTime ~= nil and observation.gameTime < self.lastGameTime then
		self:reset("rewind")
		resetReason = "rewind"
	end

	self.teamID = observation.teamID
	self.lastGameTime = observation.gameTime
	self.mapName = observation.mapName or self.mapName
	self.sampleCount = self.sampleCount + 1
	local observedStatus = observation.contextStatus or "unknown"
	if observedStatus == "supported" then
		self.contextConfirmed = true
		self.contextStatus = "supported"
		self.contextReason = observation.contextReason
	elseif observedStatus == "unknown" and self.contextConfirmed then
		self.contextStatus = "supported"
		self.contextReason = "energy analysis confirmed earlier in this timeline"
	else
		self.contextStatus = observedStatus
		self.contextReason = observation.contextReason
	end
	if self.contextStatus == "supported" then
		self.supportedSamples = self.supportedSamples + 1
		self:updateEnergy(observation)
	end
	return self:state(resetReason), nil
end

function ReplaySession:state(resetReason)
	return {
		teamID = self.teamID,
		lastGameTime = self.lastGameTime,
		sampleCount = self.sampleCount,
		supportedSamples = self.supportedSamples,
		unknownSamples = self.unknownSamples,
		contextStatus = self.contextStatus,
		contextReason = self.contextReason,
		mapName = self.mapName,
		confirmedIntervalCount = self.intervalTracker:confirmedCount(self.lastGameTime),
		lastResetReason = resetReason or self.lastResetReason,
		finished = self.finished,
	}
end

function ReplaySession:finish(playerName)
	if not self.finished then
		self.intervalTracker:finish(self.lastGameTime or 0)
		self.finished = true
	end
	local energySummary = self.dependencies.EnergyShortageSummary.build(self.intervalTracker:getIntervals())
	local practiceGoal = self.dependencies.EnergyPracticeGoal.select(energySummary.shortage, self.context)
	return self.dependencies.ReplayReport.build(
		self.context,
		self:state(),
		energySummary,
		practiceGoal,
		playerName
	)
end

return ReplaySession
