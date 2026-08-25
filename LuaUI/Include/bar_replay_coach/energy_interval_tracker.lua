local EnergyIntervalTracker = {}
EnergyIntervalTracker.__index = EnergyIntervalTracker

local function finiteNumber(value)
	return type(value) == "number"
		and value == value
		and value > -math.huge
		and value < math.huge
end

local function copy(value)
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = copy(item) end
	return result
end

function EnergyIntervalTracker.new(minimumDuration)
	return setmetatable({
		minimumDuration = finiteNumber(minimumDuration) and minimumDuration or 0,
		active = nil,
		intervals = {},
	}, EnergyIntervalTracker)
end

function EnergyIntervalTracker:close(endedAt)
	local current = self.active
	if current == nil then return end
	self.active = nil
	endedAt = finiteNumber(endedAt) and endedAt or current.lastConfirmedAt
	if not finiteNumber(endedAt) or endedAt < current.startedAt then return end
	local duration = endedAt - current.startedAt
	if duration < self.minimumDuration then return end
	self.intervals[#self.intervals + 1] = {
		startedAt = current.startedAt,
		endedAt = endedAt,
		duration = duration,
		confidence = "confirmed",
		evidence = copy(current.evidence),
	}
end

function EnergyIntervalTracker:update(active, gameTime, options)
	if not finiteNumber(gameTime) then return end
	options = type(options) == "table" and options or {}
	if active == true then
		if self.active == nil then
			self.active = {
				startedAt = math.min(
					finiteNumber(options.startedAt) and options.startedAt or gameTime,
					gameTime
				),
				lastConfirmedAt = gameTime,
				evidence = copy(options.evidence or {}),
			}
		else
			self.active.lastConfirmedAt = gameTime
			if type(options.evidence) == "table" then
				self.active.evidence = copy(options.evidence)
			end
		end
	elseif active == false then
		self:close(options.endedAt or gameTime)
	else
		self:close(self.active and self.active.lastConfirmedAt or gameTime)
	end
end

function EnergyIntervalTracker:finish(gameTime)
	self:close(gameTime)
end

function EnergyIntervalTracker:getIntervals()
	return copy(self.intervals)
end

function EnergyIntervalTracker:confirmedCount(gameTime)
	local count = #self.intervals
	if self.active ~= nil
		and finiteNumber(gameTime)
		and gameTime - self.active.startedAt >= self.minimumDuration
	then
		count = count + 1
	end
	return count
end

return EnergyIntervalTracker
